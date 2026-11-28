use ZCSearch::*;

fn run(text: &str, find: &str, flags: u32) -> (i64, i64, Vec<(i32, i32, i32)>) {
	let starts = line_starts_of(text);
	let f = make_finder(find, flags).expect("pattern");
	let mut hits = Vec::new();
	let (c, s) = search_text(text, &starts, &f, flags, &mut hits).unwrap();
	(c, s, hits.iter().map(|h| (h.line, h.col, h.len)).collect())
}

#[test]
fn plain_and_case() {
	let t = "Find FIND find\nrefind";
	assert_eq!(run(t, "find", 0).0, 4);
	assert_eq!(run(t, "find", F_CASE).0, 2);
	assert_eq!(run(t, "find", F_CASE).2, vec![(0, 10, 4), (1, 2, 4)]);
}

#[test]
fn whole_words() {
	let t = "Find FindAll x.Find ; [ZC-Find]";
	let (c, _, h) = run(t, "Find", F_CASE | F_WHOLE);
	assert_eq!(c, 3, "{:?}", h); // Find, .Find, [ZC-Find] - not FindAll
	// the \[ZC- fix: a match starting/ending with a non-word char is not edge-checked there
	assert_eq!(run(t, r"\[ZC-", F_REGEX | F_WHOLE).0, 1);
	assert_eq!(run("a[ZC-x", r"\[ZC-", F_REGEX | F_WHOLE).0, 1);
}

#[test]
fn comments_strings() {
	let t = "x = 1 ; x\ns$ = \"x\" + 'x' + ~\"a\\\"x\" + x";
	let (c, s, _) = run(t, "x", F_NO_COMMENTS | F_NO_STRINGS);
	assert_eq!((c, s), (2, 4));
	let (c, s, _) = run(t, "x", F_NO_COMMENTS);
	assert_eq!((c, s), (5, 1));
}

#[test]
fn utf16_columns() {
	let t = "é😀 abc abc";
	let (_, _, h) = run(t, "abc", 0);
	assert_eq!(h, vec![(0, 4, 3), (0, 8, 3)]); // 😀 = 2 UTF-16 characters
}

#[test]
fn regex_flags() {
	let t = "Procedure A()\nEndProcedure\nprocedure b()";
	assert_eq!(run(t, "^procedure", F_REGEX | F_MULTILINE).0, 2);
	assert_eq!(run(t, "^procedure", F_REGEX | F_MULTILINE | F_CASE).0, 1);
	assert_eq!(run(t, "^procedure", F_REGEX).0, 1);
	assert_eq!(run(t, r"(?<=End)Procedure", F_REGEX | F_CASE).0, 1);
	assert_eq!(run(t, r"A\(\).End", F_REGEX | F_DOTALL).0, 1);
	assert_eq!(run(t, r"(\w)\(\)", F_REGEX).0, 2);
	assert!(make_finder("([", F_REGEX).is_none());
}

#[test]
fn disk_text() {
	assert!(read_disk_text(b"ab\0c").is_none());
	assert_eq!(read_disk_text(b"\xEF\xBB\xBFhi").unwrap(), "hi");
	assert_eq!(read_disk_text(b"\xFF\xFEh\0i\0").unwrap(), "hi");
}

#[test]
fn job_files_and_stop() {
	let dir = std::env::temp_dir().join("zcs_t");
	std::fs::create_dir_all(&dir).unwrap();
	let a = dir.join("a.pb");
	std::fs::write(&a, "Debug 1\r\nDebug 2\r\n").unwrap();
	let mut j = Job::new();
	j.add(a.to_string_lossy().into(), None);
	j.add("open.pb".into(), Some("debug x".into()));
	j.add(dir.join("missing.pb").to_string_lossy().into(), None);
	assert_eq!(j.run("debug", 0, &|| false), 3);
	assert_eq!(j.line_text(0, 1), Some("Debug 2"));
	assert_eq!(j.run("debug", 0, &|| true), R_STOPPED);
	assert_eq!(j.run("", 0, &|| false), R_NOTHING);
}

#[test]
fn wildcards() {
	let w = |p: &str, s: &str| wild_match(&p.chars().collect::<Vec<_>>(), &s.chars().collect::<Vec<_>>());
	assert!(w("*.pb", "test.pb"));
	assert!(!w("*.pb", "test.pbi"));
	assert!(w("t?st*", "test.pb"));
	assert!(w("*", "x"));
}

#[test]
fn folder_order_and_ansi() {
	let d = std::env::temp_dir().join("zcs_g");
	let _ = std::fs::remove_dir_all(&d);
	std::fs::create_dir_all(d.join("sub")).unwrap();
	std::fs::write(d.join("a.pb"), "Debug 1").unwrap();
	std::fs::write(d.join("b.pbi"), b"Debug \xE9\x80").unwrap(); // ANSI é €
	std::fs::write(d.join("c.txt"), "Debug").unwrap();
	std::fs::write(d.join("sub").join("s.pb"), "Debug").unwrap();
	let mut j = Job::new();
	let dir = d.to_string_lossy().to_string();
	assert_eq!(j.add_folder(&dir, "*.pb, *.pbi", true, &|| false), Some(3));
	assert!(j.file_name(0).unwrap().ends_with("s.pb")); // sub folders first
	assert!(j.file_name(1).unwrap().ends_with("a.pb"));
	assert!(j.file_name(2).unwrap().ends_with("b.pbi"));
	assert_eq!(j.run("debug", 0, &|| false), 3);
	assert_eq!(j.line_text(2, 0), Some("Debug é€"));
	let mut j2 = Job::new();
	assert_eq!(j2.add_folder(&dir, "*.pb", false, &|| false), Some(1));
	assert_eq!(j2.add_folder(&dir, "", false, &|| true), None);
}
