//! Refuses a push when what it adds names something private.
//!
//! The scan list comes from the inventories, so it cannot drift from them:
//! every address of the private system, its issue prefix, and every private
//! name that the public system does not also use. A terms file adds more
//! (paths, hosts); a line starting with `!` drops a term that is too generic.
//!
//! Usage, as a `pre-push` hook in the public checkout:
//!   leak-scan pre-push PRIVATE.ncl PUBLIC.ncl [TERMS]    (reads git's stdin)
//!   leak-scan range PRIVATE.ncl PUBLIC.ncl [TERMS] -- REV...
use std::collections::BTreeMap;
use std::error::Error;
use std::io::{self, BufRead};
use std::path::{Path, PathBuf};
use std::process::{Command, ExitCode};

use nickel_embed::{Program, Source};

#[derive(serde::Deserialize)]
struct Inventory {
    sys: String,
    ids: BTreeMap<String, String>,
}

type Result<T> = std::result::Result<T, Box<dyn Error>>;

/// Evaluates a system file. `x00/` imports resolve to the public file's
/// directory, then its parent, then to `NICKEL_IMPORT_PATH`, as in X00's
/// shells and exports. The flake's build adds its own X00 files to that path.
fn load(file: &Path, public_dir: &Path) -> Result<Inventory> {
    let public_dir = public_dir.canonicalize()?;
    let mut links = Vec::new();
    for dir in [Some(public_dir.as_path()), public_dir.parent()].into_iter().flatten() {
        let link = tempfile::tempdir()?;
        std::os::unix::fs::symlink(dir, link.path().join("x00"))?;
        links.push(link);
    }
    let mut program = Program::builder()
        .source(Source::file(file))
        .import_paths(links.iter().map(|l| l.path().to_path_buf()))
        .import_paths_from_env()
        .build()?;
    Ok(program.eval_deep_for_export()?.to_serde()?)
}

/// The private terms, lowercase.
fn terms(private: &Inventory, public: &Inventory, extra: &str) -> Vec<String> {
    let public_names: Vec<String> = public.ids.values().map(|n| n.to_lowercase()).collect();
    let sys = private.sys.to_lowercase();
    let mut out = vec![format!("{sys}."), format!("{sys}-")];
    out.extend(private.ids.keys().map(|id| format!("{sys}.{id}")));
    out.extend(private.ids.values().map(|n| n.to_lowercase()).filter(|n| !public_names.contains(n)));
    let mut drop = Vec::new();
    for line in extra.lines().map(str::trim).filter(|l| !l.is_empty() && !l.starts_with('#')) {
        match line.strip_prefix('!') {
            Some(term) => drop.push(term.trim().to_lowercase()),
            None => out.push(line.to_lowercase()),
        }
    }
    out.retain(|t| !drop.contains(t));
    out.sort();
    out.dedup();
    out
}

/// Lines a push adds: commit messages, file paths and added lines, never context or removals.
fn added(log: &str) -> impl Iterator<Item = (&str, &str)> {
    let mut commit = "";
    let mut in_diff = false;
    log.lines().filter_map(move |line| {
        if let Some(hash) = line.strip_prefix("\0commit ") {
            (commit, in_diff) = (hash, false);
            return None;
        }
        if line.starts_with("diff --git ") {
            in_diff = true;
            return Some((commit, line));
        }
        let keep = !in_diff
            || line.starts_with("+++ ")
            || line.starts_with("rename to ")
            || (line.starts_with('+') && !line.starts_with("+++"));
        keep.then_some((commit, line))
    })
}

/// Every (commit, term, line) where a term appears in what REVS add.
fn scan(repo: &Path, terms: &[String], revs: &[String]) -> Result<Vec<(String, String, String)>> {
    let out = Command::new("git")
        .arg("-C").arg(repo)
        .args(["log", "-p", "--no-color", "--no-ext-diff", "-M", "--format=%x00commit %H%n%B"])
        .args(revs)
        .arg("--")
        .output()?;
    if !out.status.success() {
        return Err(String::from_utf8_lossy(&out.stderr).into());
    }
    let log = String::from_utf8_lossy(&out.stdout);
    let mut hits = Vec::new();
    for (commit, line) in added(&log) {
        let lower = line.to_lowercase();
        for term in terms.iter().filter(|t| lower.contains(t.as_str())) {
            hits.push((commit.to_string(), term.clone(), line.chars().take(120).collect()));
        }
    }
    Ok(hits)
}

/// Revision ranges from git's pre-push stdin: `<local ref> <local sha> <remote ref> <remote sha>`.
fn pushed(stdin: impl BufRead) -> Result<Vec<String>> {
    const ZERO: &str = "0000000000000000000000000000000000000000";
    let mut revs = Vec::new();
    for line in stdin.lines() {
        let line = line?;
        let f: Vec<&str> = line.split_whitespace().collect();
        let [_, local, _, remote] = f[..] else { return Err(format!("bad hook input: {line}").into()) };
        if local == ZERO {
            continue; // deleting a branch adds nothing
        }
        revs.push(local.to_string());
        if remote == ZERO {
            revs.push("--not".into());
            revs.push("--remotes".into());
        } else {
            revs.push(format!("^{remote}"));
        }
    }
    Ok(revs)
}

fn run() -> Result<bool> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let (mode, rest) = args.split_first().ok_or("usage: leak-scan pre-push|range PRIVATE PUBLIC [TERMS]")?;
    let split = rest.iter().position(|a| a == "--").unwrap_or(rest.len());
    let (files, after) = rest.split_at(split);
    let [private, public, extra @ ..] = files else { return Err("need PRIVATE and PUBLIC system files".into()) };
    let real = |p: &String| PathBuf::from(p).canonicalize().map_err(|e| format!("{p}: {e}"));
    let (private, public) = (real(private)?, real(public)?);
    let public_dir = public.parent().ok_or("PUBLIC has no directory")?;
    let extra = match extra.first() {
        Some(p) => std::fs::read_to_string(p)?,
        None => String::new(),
    };
    let terms = terms(&load(&private, public_dir)?, &load(&public, public_dir)?, &extra);
    let revs = match mode.as_str() {
        "pre-push" => pushed(io::stdin().lock())?,
        "range" => after.iter().skip(1).cloned().collect(),
        _ => return Err(format!("unknown mode {mode}").into()),
    };
    if revs.is_empty() {
        return Ok(true);
    }
    // A pre-push hook runs in the repository being pushed.
    let hits = scan(Path::new("."), &terms, &revs)?;
    for (commit, term, line) in &hits {
        eprintln!("leak-scan: {} adds private term {term:?}: {line}", &commit[..commit.len().min(12)]);
    }
    Ok(hits.is_empty())
}

fn main() -> ExitCode {
    match run() {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => {
            eprintln!("leak-scan: push refused. Remove the terms, or list a generic one with ! in the terms file.");
            ExitCode::FAILURE
        }
        // Fail closed: a scanner that cannot run must not wave a push through.
        Err(e) => {
            eprintln!("leak-scan: {e}");
            ExitCode::from(2)
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn inv(sys: &str, ids: &[(&str, &str)]) -> Inventory {
        Inventory { sys: sys.into(), ids: ids.iter().map(|(k, v)| (k.to_string(), v.to_string())).collect() }
    }

    #[test]
    fn terms_skip_public_names_and_dropped_ones() {
        let private = inv("P01", &[("10.11", "Secret Garden"), ("10.12", "Shared Tool"), ("10.13", "Default")]);
        let public = inv("Q00", &[("20.11", "shared tool")]);
        let t = terms(&private, &public, "# paths\n/home/alice\n!default\n");
        assert_eq!(t, ["/home/alice", "p01-", "p01.", "p01.10.11", "p01.10.12", "p01.10.13", "secret garden"]);
    }

    #[test]
    fn only_added_lines_messages_and_paths_count() {
        let log = "\0commit abc\nAdd Secret Garden notes\n\ndiff --git a/x b/x\n--- a/x\n+++ b/x\n\
                   @@ -1 +1 @@\n-old secret garden\n context secret garden\n+new line\n";
        let lines: Vec<&str> = added(log).map(|(_, l)| l).collect();
        assert_eq!(lines, ["Add Secret Garden notes", "", "diff --git a/x b/x", "+++ b/x", "+new line"]);
    }

    #[test]
    fn hook_input_becomes_ranges() {
        let z = "0".repeat(40);
        let input = format!("refs/heads/a 111 refs/heads/a 222\nrefs/heads/b 333 refs/heads/b {z}\n(delete) {z} refs/heads/c 444\n");
        assert_eq!(pushed(input.as_bytes()).unwrap(), ["111", "^222", "333", "--not", "--remotes"]);
    }

    #[test]
    fn git_scan_catches_a_term_and_passes_clean_history() {
        let dir = tempfile::tempdir().unwrap();
        let git = |args: &[&str]| {
            assert!(Command::new("git").arg("-C").arg(dir.path())
                .args(["-c", "user.name=T", "-c", "user.email=t@example.invalid"]).args(args)
                .status().unwrap().success());
        };
        git(&["init", "-q"]);
        std::fs::write(dir.path().join("a.txt"), "hello\n").unwrap();
        git(&["add", "."]);
        git(&["commit", "-qm", "clean"]);
        let terms = vec!["secret garden".to_string()];
        assert!(scan(dir.path(), &terms, &["HEAD".into()]).unwrap().is_empty());
        std::fs::write(dir.path().join("a.txt"), "hello\nsee the Secret Garden\n").unwrap();
        git(&["commit", "-qam", "more"]);
        let hits = scan(dir.path(), &terms, &["HEAD~1..HEAD".into()]).unwrap();
        assert_eq!(hits.len(), 1);
        assert_eq!(hits[0].2, "+see the Secret Garden");
    }
}
