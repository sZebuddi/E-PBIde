#![allow(non_snake_case)]
// [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
// Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
// see LICENSE in the project root. Not made or supported by Fantaisie Software.
// [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
// ZCSearch.dll - fast project search for the PureBasic IDE           [ZC-RustSearch]
// Zeb & Claude, 30 Oct 2026. [ZC-RustGrep] Find in Files added the same day (1.10). Released under the GPL v3 like the IDE changes.
//
// Does what FindWindow.pb's iFindInProjectText() / bFindCachedText() do, but on every
// CPU core at once and with compiled search code:
//   - files are read from disk (cached until their date or size changes) or handed in
//     as the editor's text when they are open in the IDE
//   - plain text or regular expression, Case Sensitive, Whole Words Only,
//     Don't search in Comments / Strings - same rules as the PureBasic code
//   - lines and columns are given in UTF-16 characters, like PureBasic strings
//   - a count can be stopped from PureBasic (the IDE's count generation number)
//
// All strings to and from PureBasic are UTF-16 (PureBasic's own string format).

use std::collections::HashMap;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Arc, Mutex, OnceLock};
use std::time::SystemTime;

// ---- flags (the same values are in FindWindow.pb, #ZCS_...) ---------------------------------

pub const F_REGEX: u32 = 1;
pub const F_CASE: u32 = 2;
pub const F_WHOLE: u32 = 4;
pub const F_NO_COMMENTS: u32 = 8;
pub const F_NO_STRINGS: u32 = 16;
pub const F_MULTILINE: u32 = 32;
pub const F_ANYNEWLINE: u32 = 64; // the text has LF line ends only, so nothing to do
pub const F_DOTALL: u32 = 128;
pub const F_EXTENDED: u32 = 256;
pub const F_COUNT_ONLY: u32 = 512; // don't keep the matches (the count while typing)
pub const F_NO_CACHE: u32 = 1024; // [ZC-RustGrep] read from disk without keeping the text (Find in Files: any folder)

// ---- results returned by ZCS_Run ------------------------------------------------------------

pub const R_NOTHING: i64 = -1; // empty search text
pub const R_BAD_PATTERN: i64 = -2; // the expression can't be used here: the IDE searches itself
pub const R_STOPPED: i64 = -3; // a newer count was started

// ---- one file of a job ----------------------------------------------------------------------

#[derive(Clone, Copy)]
pub struct Hit {
	pub line: i32, // 0 based
	pub col: i32,  // 0 based, UTF-16 characters
	pub len: i32,  // UTF-16 characters
}

struct FileItem {
	path: String,
	given: Option<Arc<String>>, // the editor's text (file open in the IDE)
	text: Option<Arc<String>>,  // the text that was searched (None = binary / unreadable)
	line_starts: Vec<usize>,    // byte offset of each line in text
	hits: Vec<Hit>,
	count: i64,
}

pub struct Job {
	files: Vec<FileItem>,
	searched: i64,
	files_hit: i64,
	skipped: i64,
	out: Vec<u16>, // the last line handed to PureBasic (kept until the next call)
}

// ---- the disk cache (shared by all jobs, like FindProjectCache() in the IDE) -----------------

struct CacheEntry {
	date: Option<SystemTime>,
	size: u64,
	text: Option<Arc<String>>,
}

fn cache() -> &'static Mutex<HashMap<String, CacheEntry>> {
	static CACHE: OnceLock<Mutex<HashMap<String, CacheEntry>>> = OnceLock::new();
	CACHE.get_or_init(|| Mutex::new(HashMap::new()))
}

/// CRLF and CR made LF, as the IDE does
fn lf_only(s: String) -> String {
	if !s.contains('\r') {
		return s;
	}
	s.replace("\r\n", "\n").replace('\r', "\n")
}

/// read a text file like bFindReadDiskText(): UTF-8 / no BOM (binary if a 0 byte is in the
/// first 8192 bytes) or UTF-16 LE with BOM; anything else is not a PureBasic source
pub fn read_disk_text(bytes: &[u8]) -> Option<String> {
	if bytes.starts_with(&[0xEF, 0xBB, 0xBF]) {
		return Some(String::from_utf8_lossy(&bytes[3..]).into_owned());
	}

	if bytes.starts_with(&[0xFF, 0xFE]) {
		if bytes.starts_with(&[0xFF, 0xFE, 0, 0]) {
			return None; // UTF-32 LE
		}

		let units: Vec<u16> = bytes[2..].chunks_exact(2).map(|c| u16::from_le_bytes([c[0], c[1]])).collect();
		return Some(String::from_utf16_lossy(&units));
	}

	if bytes.starts_with(&[0xFE, 0xFF]) || bytes.starts_with(&[0, 0, 0xFE, 0xFF]) {
		return None; // UTF-16 BE / UTF-32 BE
	}

	let check = bytes.len().min(8192);

	if bytes[..check].contains(&0) {
		return None; // an image etc.
	}

	match std::str::from_utf8(bytes) {
		Ok(t) => Some(t.to_string()),
		Err(_) => Some(ansi_text(bytes)), // [ZC-RustGrep] not UTF-8: an old ANSI file (Windows-1252)
	}
}

/// [ZC-RustGrep] Windows-1252 bytes as text (0x80-0x9F have their own characters, the rest is Latin-1)
pub fn ansi_text(bytes: &[u8]) -> String {
	const HIGH: [u16; 32] = [
		0x20AC, 0x81, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, 0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x8D, 0x017D, 0x8F,
		0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, 0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x9D, 0x017E, 0x0178,
	];

	bytes
		.iter()
		.map(|&b| if (0x80..0xA0).contains(&b) { char::from_u32(HIGH[(b - 0x80) as usize] as u32).unwrap_or('?') } else { b as char })
		.collect()
}

fn cached_text(path: &str) -> Option<Arc<String>> {
	let meta = std::fs::metadata(path).ok();
	let date = meta.as_ref().and_then(|m| m.modified().ok());
	let size = meta.as_ref().map(|m| m.len()).unwrap_or(u64::MAX);

	if let Ok(map) = cache().lock() {
		if let Some(e) = map.get(path) {
			if e.date == date && e.size == size {
				return e.text.clone();
			}
		}
	}

	// read outside the lock
	let text = std::fs::read(path).ok().and_then(|b| read_disk_text(&b)).map(|s| Arc::new(lf_only(s)));

	if let Ok(mut map) = cache().lock() {
		map.insert(path.to_string(), CacheEntry { date, size, text: text.clone() });
	}

	text
}

// ---- the search rules (same as iFindInProjectText) ------------------------------------------

/// word character for Whole Words Only: 0-9 A-Z a-z _ (the IDE's ValidCharacters() table)
fn word_char(u: u16) -> bool {
	u < 128 && ((u as u8).is_ascii_alphanumeric() || u == b'_' as u16)
}

/// FindMarkLine(): 0 = code, 1 = string, 2 = comment, for each UTF-16 character (+ 1 spare)
pub fn mark_line(line: &[u16]) -> Vec<u8> {
	let n = line.len();
	let mut mark = vec![0u8; n + 1];
	let mut pos = 0;
	let mut quote: u16 = 0;
	let mut escape = false;

	while pos < n {
		let c = line[pos];

		if quote != 0 {
			mark[pos] = 1;

			if escape && c == 92 {
				pos += 1;

				if pos < n {
					mark[pos] = 1;
				}
			} else if c == quote {
				quote = 0;
			}
		} else if c == 59 {
			for m in mark.iter_mut().take(n).skip(pos) {
				*m = 2;
			}
			break;
		} else if c == 34 {
			quote = 34;
			escape = pos > 0 && line[pos - 1] == 126;
			mark[pos] = 1;

			if escape {
				mark[pos - 1] = 1;
			}
		} else if c == 39 {
			quote = 39;
			escape = false;
			mark[pos] = 1;
		}

		pos += 1;
	}

	mark
}

pub enum Finder {
	Plain(regex::Regex),
	Fancy(fancy_regex::Regex),
}

/// build the search: plain text is an escaped expression (leftmost, non-overlapping, like
/// the FindString() loop); a regular expression gets PureBasic's flags as inline options
pub fn make_finder(find: &str, flags: u32) -> Option<Finder> {
	let case = flags & F_CASE != 0;

	if flags & F_REGEX == 0 {
		return regex::RegexBuilder::new(&regex::escape(find)).case_insensitive(!case).build().ok().map(Finder::Plain);
	}

	let mut opts = String::new();

	if !case {
		opts.push('i');
	}
	if flags & F_MULTILINE != 0 {
		opts.push('m');
	}
	if flags & F_DOTALL != 0 {
		opts.push('s');
	}
	if flags & F_EXTENDED != 0 {
		opts.push('x');
	}

	let pattern = if opts.is_empty() { find.to_string() } else { format!("(?{}){}", opts, find) };

	fancy_regex::RegexBuilder::new(&pattern).backtrack_limit(10_000_000).build().ok().map(Finder::Fancy)
}

fn utf16_len(s: &str) -> usize {
	s.chars().map(|c| c.len_utf16()).sum()
}

/// search one text; returns (matches, skipped); hits are kept unless count_only
pub fn search_text(text: &str, line_starts: &[usize], finder: &Finder, flags: u32, hits: &mut Vec<Hit>) -> Result<(i64, i64), ()> {
	let whole = flags & F_WHOLE != 0;
	let no_comments = flags & F_NO_COMMENTS != 0;
	let no_strings = flags & F_NO_STRINGS != 0;
	let keep = flags & F_COUNT_ONLY == 0;

	let mut count = 0i64;
	let mut skipped = 0i64;

	// the line being looked at, as UTF-16 (only made when a check needs it)
	let mut cur_line: usize = usize::MAX;
	let mut units: Vec<u16> = Vec::new();
	let mut mark: Vec<u8> = Vec::new();
	let mut mark_done = false;

	// column cache: walking along one line instead of counting from its start each time
	let mut col_byte = 0usize;
	let mut col16 = 0usize;

	let mut handle = |start: usize, end: usize| {
		if end <= start {
			return; // empty matches are left out, as in the IDE
		}

		let line = match line_starts.binary_search(&start) {
			Ok(i) => i,
			Err(i) => i - 1,
		};
		let ls = line_starts[line];

		if line != cur_line {
			cur_line = line;
			units.clear();
			mark_done = false;
			col_byte = ls;
			col16 = 0;
		}

		if start < col_byte {
			col_byte = ls;
			col16 = 0;
		}

		col16 += utf16_len(&text[col_byte..start]);
		col_byte = start;

		let col = col16;
		let len = utf16_len(&text[start..end]);
		let mut ok = true;

		if whole || no_comments || no_strings {
			if units.is_empty() {
				let le = line_starts.get(line + 1).map(|x| x - 1).unwrap_or(text.len());
				units = text[ls..le].encode_utf16().collect();
				units.push(0); // so an empty line is still "made"
			}

			let line_len = units.len() - 1;
			let at = |i: usize| if i < line_len { units[i] } else { 0 };

			if whole {
				let e = col + len; // 1 based position of the match's last character

				if col > 0 && word_char(at(col)) && word_char(at(col - 1)) {
					ok = false;
				} else if e < line_len && word_char(at(e - 1)) && word_char(at(e)) {
					ok = false;
				}
			}

			if ok && (no_comments || no_strings) {
				if !mark_done {
					mark = mark_line(&units[..line_len]);
					mark_done = true;
				}

				let m = mark.get(col).copied().unwrap_or(0);

				if (no_strings && m == 1) || (no_comments && m == 2) {
					skipped += 1;
					ok = false;
				}
			}
		}

		if ok {
			count += 1;

			if keep {
				hits.push(Hit { line: line as i32, col: col as i32, len: len as i32 });
			}
		}
	};

	match finder {
		Finder::Plain(re) => {
			for m in re.find_iter(text) {
				handle(m.start(), m.end());
			}
		}
		Finder::Fancy(re) => {
			for m in re.find_iter(text) {
				match m {
					Ok(m) => handle(m.start(), m.end()),
					Err(_) => return Err(()), // too much backtracking: let the IDE do it
				}
			}
		}
	}

	Ok((count, skipped))
}

pub fn line_starts_of(text: &str) -> Vec<usize> {
	let mut v = Vec::with_capacity(text.len() / 32 + 1);
	v.push(0);

	for (i, b) in text.bytes().enumerate() {
		if b == b'\n' {
			v.push(i + 1);
		}
	}

	v
}

// ---- running a job --------------------------------------------------------------------------

impl Job {
	pub fn new() -> Self {
		Job { files: Vec::new(), searched: 0, files_hit: 0, skipped: 0, out: Vec::new() }
	}

	pub fn add(&mut self, path: String, given: Option<String>) {
		self.files.push(FileItem {
			path,
			given: given.map(|s| Arc::new(lf_only(s))),
			text: None,
			line_starts: Vec::new(),
			hits: Vec::new(),
			count: 0,
		});
	}

	/// stop: called between files and returns true when the count is no longer wanted
	pub fn run(&mut self, find: &str, flags: u32, stop: &(dyn Fn() -> bool + Sync)) -> i64 {
		self.searched = 0;
		self.files_hit = 0;
		self.skipped = 0;

		if find.is_empty() {
			return R_NOTHING;
		}

		let finder = match make_finder(find, flags) {
			Some(f) => f,
			None => return R_BAD_PATTERN,
		};

		let next = AtomicUsize::new(0);
		let failed = std::sync::atomic::AtomicBool::new(false);
		let stopped = std::sync::atomic::AtomicBool::new(false);
		let threads = std::thread::available_parallelism().map(|n| n.get()).unwrap_or(4).min(self.files.len().max(1)).min(32);

		// each thread takes the next file until none are left
		let slots: Vec<Mutex<Option<(bool, Option<Arc<String>>, Vec<usize>, Vec<Hit>, i64, i64)>>> = (0..self.files.len()).map(|_| Mutex::new(None)).collect();
		let files = &self.files;

		std::thread::scope(|scope| {
			for _ in 0..threads {
				scope.spawn(|| loop {
					if failed.load(Ordering::Relaxed) || stopped.load(Ordering::Relaxed) {
						break;
					}

					if stop() {
						stopped.store(true, Ordering::Relaxed);
						break;
					}

					let i = next.fetch_add(1, Ordering::Relaxed);

					if i >= files.len() {
						break;
					}

					let f = &files[i];
					let text = match &f.given {
						Some(t) => Some(t.clone()),
						None if flags & F_NO_CACHE != 0 => std::fs::read(&f.path).ok().and_then(|b| read_disk_text(&b)).map(|s| Arc::new(lf_only(s))),
						None => cached_text(&f.path),
					};

					let mut result = (false, None, Vec::new(), Vec::new(), 0i64, 0i64);

					if let Some(t) = text {
						let starts = line_starts_of(&t);
						let mut hits = Vec::new();

						match search_text(&t, &starts, &finder, flags, &mut hits) {
							Ok((c, s)) => {
								let keep = flags & F_COUNT_ONLY == 0;
								// [ZC-RustGrep] the text is only kept for files with matches (their lines go into the log)
								let keep = keep && c > 0;
								result = (true, if keep { Some(t) } else { None }, if keep { starts } else { Vec::new() }, hits, c, s);
							}
							Err(()) => {
								failed.store(true, Ordering::Relaxed);
								break;
							}
						}
					}

					if let Ok(mut s) = slots[i].lock() {
						*s = Some(result);
					}
				});
			}
		});

		if failed.load(Ordering::Relaxed) {
			return R_BAD_PATTERN;
		}

		if stopped.load(Ordering::Relaxed) {
			return R_STOPPED;
		}

		let mut total = 0i64;

		for (f, slot) in self.files.iter_mut().zip(slots) {
			let (searched, text, starts, hits, count, skipped) = slot.into_inner().ok().flatten().unwrap_or((false, None, Vec::new(), Vec::new(), 0, 0));

			if searched {
				self.searched += 1;
			}
			if count > 0 {
				self.files_hit += 1;
			}

			total += count;
			self.skipped += skipped;
			f.text = text;
			f.line_starts = starts;
			f.hits = hits;
			f.count = count;
		}

		total
	}

	/// [ZC-RustGrep] add the files of a folder like the Find in Files window (Grep() in GrepWindow.pb):
	/// with bRecurse the sub folders first (depth first), then the files of this folder for each
	/// pattern in turn, each file once. Patterns are comma separated wildcards ("*.pb, *.pbi");
	/// empty, "*" or "*.*" = every file. Returns the number of files, or None when stopped.
	pub fn add_folder(&mut self, dir: &str, patterns: &str, recurse: bool, stop: &dyn Fn() -> bool) -> Option<i64> {
		let mut pats: Vec<Vec<char>> = Vec::new();

		for p in patterns.split(',') {
			let p = p.trim();

			if p.is_empty() {
				continue;
			}

			if p == "*" || p == "*.*" {
				pats.push(vec!['*']);
				break; // the IDE stops at these too: every file is taken anyway
			}

			pats.push(p.to_lowercase().chars().collect());
		}

		if pats.is_empty() {
			pats.push(vec!['*']);
		}

		let mut dir = dir.to_string();

		if !dir.ends_with(['\\', '/']) {
			dir.push(std::path::MAIN_SEPARATOR);
		}

		let before = self.files.len();
		self.walk(&dir, &pats, recurse, stop)?;
		Some((self.files.len() - before) as i64)
	}

	fn walk(&mut self, dir: &str, pats: &[Vec<char>], recurse: bool, stop: &dyn Fn() -> bool) -> Option<()> {
		if stop() {
			return None;
		}

		let mut subdirs = Vec::new();
		let mut names = Vec::new();

		if let Ok(rd) = std::fs::read_dir(dir) {
			for e in rd.flatten() {
				let ft = match e.file_type() {
					Ok(t) => t,
					Err(_) => continue,
				};

				let name = e.file_name().to_string_lossy().into_owned();

				if ft.is_dir() {
					subdirs.push(name); // links / junctions are not followed (no endless loops)
				} else if ft.is_file() {
					names.push(name);
				}
			}
		}

		if recurse {
			for sd in subdirs {
				let sub = format!("{}{}{}", dir, sd, std::path::MAIN_SEPARATOR);
				self.walk(&sub, pats, recurse, stop)?;
			}
		}

		let mut taken = vec![false; names.len()];

		for p in pats {
			for (i, n) in names.iter().enumerate() {
				if !taken[i] && wild_match(p, &n.to_lowercase().chars().collect::<Vec<_>>()) {
					taken[i] = true;
					self.add(format!("{}{}", dir, n), None);
				}
			}
		}

		Some(())
	}

	pub fn file_name(&self, file: usize) -> Option<&str> {
		self.files.get(file).map(|f| f.path.as_str())
	}

	pub fn line_text(&self, file: usize, line: usize) -> Option<&str> {
		let f = self.files.get(file)?;
		let t = f.text.as_ref()?;
		let s = *f.line_starts.get(line)?;
		let e = f.line_starts.get(line + 1).map(|x| x - 1).unwrap_or(t.len());
		Some(&t[s..e])
	}
}

impl Default for Job {
	fn default() -> Self {
		Self::new()
	}
}

/// [ZC-RustGrep] Windows wildcards: * any run of characters, ? one character (lower case already)
pub fn wild_match(p: &[char], s: &[char]) -> bool {
	let (mut pi, mut si) = (0usize, 0usize);
	let (mut star, mut mark) = (usize::MAX, 0usize);

	while si < s.len() {
		if pi < p.len() && (p[pi] == '?' || p[pi] == s[si]) {
			pi += 1;
			si += 1;
		} else if pi < p.len() && p[pi] == '*' {
			star = pi;
			mark = si;
			pi += 1;
		} else if star != usize::MAX {
			pi = star + 1;
			mark += 1;
			si = mark;
		} else {
			return false;
		}
	}

	while pi < p.len() && p[pi] == '*' {
		pi += 1;
	}

	pi == p.len()
}

// ---- the DLL functions (called from FindWindow.pb and GrepWindow.pb) ------------------------

unsafe fn from_pb(p: *const u16, len: i64) -> Option<String> {
	if p.is_null() {
		return None;
	}

	let n = if len >= 0 {
		len as usize
	} else {
		let mut n = 0;
		while *p.add(n) != 0 {
			n += 1;
		}
		n
	};

	Some(String::from_utf16_lossy(std::slice::from_raw_parts(p, n)))
}

/// version of the DLL (100 = 1.00)
#[no_mangle]
pub extern "C" fn ZCS_Version() -> i32 {
	110 // [ZC-RustGrep] 1.10: Find in Files
}

/// a new, empty job
#[no_mangle]
pub extern "C" fn ZCS_New() -> *mut Job {
	Box::into_raw(Box::new(Job::new()))
}

/// add a file: sText = 0 reads it from disk, else it is the editor's text (iLength characters)
#[no_mangle]
pub unsafe extern "C" fn ZCS_AddFile(job: *mut Job, file: *const u16, text: *const u16, length: i64) {
	if let (Some(job), Some(path)) = (job.as_mut(), from_pb(file, -1)) {
		job.add(path, from_pb(text, length));
	}
}

/// search every file of the job. *Gen / iGen: stops as soon as PeekI(*Gen) <> iGen
/// (0 = never stops). Returns the number of matches or R_NOTHING / R_BAD_PATTERN / R_STOPPED.
#[no_mangle]
pub unsafe extern "C" fn ZCS_Run(job: *mut Job, find: *const u16, flags: u32, gen: *const i64, gen_value: i64) -> i64 {
	let job = match job.as_mut() {
		Some(j) => j,
		None => return R_NOTHING,
	};
	let find = from_pb(find, -1).unwrap_or_default();
	let gen_addr = gen as usize;

	let stop = move || gen_addr != 0 && std::ptr::read_volatile(gen_addr as *const i64) != gen_value;

	job.run(&find, flags, &stop)
}

/// [ZC-RustGrep] add the files of folder sDir (patterns like "*.pb, *.pbi", bRecurse = sub folders too).
/// Stops when PeekI(*Gen) <> iGen (0 = never). Returns the number of files added, or R_STOPPED.
#[no_mangle]
pub unsafe extern "C" fn ZCS_AddFolder(job: *mut Job, dir: *const u16, patterns: *const u16, recurse: i32, gen: *const i64, gen_value: i64) -> i64 {
	let (job, dir) = match (job.as_mut(), from_pb(dir, -1)) {
		(Some(j), Some(d)) => (j, d),
		_ => return 0,
	};
	let patterns = from_pb(patterns, -1).unwrap_or_default();
	let gen_addr = gen as usize;
	let stop = move || gen_addr != 0 && std::ptr::read_volatile(gen_addr as *const i64) != gen_value;

	job.add_folder(&dir, &patterns, recurse != 0, &stop).unwrap_or(R_STOPPED)
}

/// [ZC-RustGrep] the full name of file iFile; PeekS() it straight away (kept until the next call)
#[no_mangle]
pub unsafe extern "C" fn ZCS_FileName(job: *mut Job, file: i64) -> *const u16 {
	let job = match job.as_mut() {
		Some(j) => j,
		None => return std::ptr::null(),
	};

	let s: Vec<u16> = match job.file_name(file as usize) {
		Some(t) => t.encode_utf16().collect(),
		None => return std::ptr::null(),
	};

	job.out = s;
	job.out.push(0);
	job.out.as_ptr()
}

/// what = 0: files searched, 1: files with matches, 2: matches left out (Comments / Strings),
/// 3: files in the job
#[no_mangle]
pub unsafe extern "C" fn ZCS_Info(job: *const Job, what: i32) -> i64 {
	match job.as_ref() {
		Some(j) => match what {
			0 => j.searched,
			1 => j.files_hit,
			2 => j.skipped,
			3 => j.files.len() as i64,
			_ => 0,
		},
		None => 0,
	}
}

/// number of matches in file iFile (0 based, in the order they were added)
#[no_mangle]
pub unsafe extern "C" fn ZCS_FileCount(job: *const Job, file: i64) -> i64 {
	job.as_ref().and_then(|j| j.files.get(file as usize)).map(|f| f.count).unwrap_or(0)
}

/// match iHit of file iFile: *Line, *Col, *Len (0 based, UTF-16 characters). #False if none.
#[no_mangle]
pub unsafe extern "C" fn ZCS_Hit(job: *const Job, file: i64, hit: i64, line: *mut i64, col: *mut i64, len: *mut i64) -> i32 {
	let h = match job.as_ref().and_then(|j| j.files.get(file as usize)).and_then(|f| f.hits.get(hit as usize)) {
		Some(h) => *h,
		None => return 0,
	};

	if !line.is_null() {
		*line = h.line as i64;
	}
	if !col.is_null() {
		*col = h.col as i64;
	}
	if !len.is_null() {
		*len = h.len as i64;
	}

	1
}

/// the text of a line of file iFile (for the log); PeekS() it straight away, it is only
/// kept until the next call. 0 if there is no such line.
#[no_mangle]
pub unsafe extern "C" fn ZCS_Line(job: *mut Job, file: i64, line: i64) -> *const u16 {
	let job = match job.as_mut() {
		Some(j) => j,
		None => return std::ptr::null(),
	};

	let s: Vec<u16> = match job.line_text(file as usize, line as usize) {
		Some(t) => t.encode_utf16().collect(),
		None => return std::ptr::null(),
	};

	job.out = s;
	job.out.push(0);
	job.out.as_ptr()
}

/// free the job
#[no_mangle]
pub unsafe extern "C" fn ZCS_Free(job: *mut Job) {
	if !job.is_null() {
		drop(Box::from_raw(job));
	}
}

/// empty the disk cache (not needed normally: a file is read again when it changes)
#[no_mangle]
pub extern "C" fn ZCS_ClearCache() {
	if let Ok(mut m) = cache().lock() {
		m.clear();
	}
}
