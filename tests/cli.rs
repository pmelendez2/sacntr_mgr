use std::fs;
use std::path::PathBuf;
use std::process::{Command, Output};
use std::sync::atomic::{AtomicUsize, Ordering};

static NEXT: AtomicUsize = AtomicUsize::new(0);
struct Fixture(PathBuf);
impl Fixture {
    fn new() -> Self {
        let path = std::env::temp_dir().join(format!(
            "sacntr-test-{}-{}",
            std::process::id(),
            NEXT.fetch_add(1, Ordering::Relaxed)
        ));
        fs::create_dir(&path).unwrap();
        fs::write(
            path.join("config.toml"),
            include_str!("../examples/sacntr_mgr.example.toml"),
        )
        .unwrap();
        Self(path)
    }
    fn run(&self, args: &[&str]) -> Output {
        Command::new(env!("CARGO_BIN_EXE_sacntr_mgr"))
            .env("HOME", &self.0)
            .env("PATH", &self.0)
            .arg("-c")
            .arg(self.0.join("config.toml"))
            .args(args)
            .output()
            .unwrap()
    }
}
impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}
fn text(out: &Output) -> String {
    String::from_utf8_lossy(&out.stdout).into_owned()
}
#[test]
fn discovery_and_example() {
    let f = Fixture::new();
    for args in [&["-h"][..], &["--help"], &["-l"], &[]] {
        let out = f.run(args);
        assert!(out.status.success(), "{:?}", out);
        let s = text(&out);
        assert!(s.contains("Configured services:"));
        assert!(s.contains("  web\n  worker"));
    }
    assert!(f.run(&["--validate-config"]).status.success());
}
#[test]
fn preview_all_operations() {
    let f = Fixture::new();
    for (flag, expected) in [("-u", "up -d"), ("-s", "stop"), ("-l", "logs")] {
        let out = f.run(&[flag, "all", "--dry-run"]);
        assert!(out.status.success(), "{:?}", out);
        let s = text(&out);
        assert!(s.contains(expected));
        assert!(s.contains("2 succeeded, 0 failed"));
    }
}
#[test]
fn argument_validation() {
    let f = Fixture::new();
    for args in [&["-s"][..], &["-u"], &["-s", "-u", "web"], &["-l", "unknown"]]
    {
        assert!(!f.run(args).status.success());
    }
    let out = f.run(&["--version"]);
    assert!(out.status.success());
    assert!(text(&out).contains(env!("CARGO_PKG_VERSION")));
}
#[test]
fn invalid_config_and_help() {
    let f = Fixture::new();
    let config = f.0.join("config.toml");

    // Verify valid configuration without Docker or AGE.

    let out = f.run(&["--validate-config"]);
    assert!(out.status.success(), "{:?}", out);
    assert!(text(&out).contains("Configuration valid"));

    // Verify invalid TOML diagnostics.

    fs::write(&config, "[runtime]\nlog_tail = [\n").unwrap();

    let out = f.run(&["--validate-config"]);
    assert!(!out.status.success());

    let error = String::from_utf8_lossy(&out.stderr);

    assert!(error.contains("failed to parse config file"));
    assert!(error.contains("line 2, column 13"));
    assert!(error.contains("check schema and TOML syntax"));

    // Verify configuration contents are not disclosed.

    assert!(!error.contains("log_tail = ["));
    assert!(!error.contains("[runtime]"));

    // Verify configuration values are not disclosed.

    fs::write(&config, "[runtime]\nlog_tail = \"SYNTHETIC_PRIVATE_VALUE\"\n")
        .unwrap();

    let out = f.run(&["--validate-config"]);
    assert!(!out.status.success());

    let error = String::from_utf8_lossy(&out.stderr);

    assert!(error.contains("failed to parse config file"));
    assert!(!error.contains("SYNTHETIC_PRIVATE_VALUE"));

    // Help must remain available with invalid configuration.

    assert!(f.run(&["-h"]).status.success());
    assert!(!f.run(&["-l"]).status.success());

    // Help must also remain available without configuration.

    fs::remove_file(&config).unwrap();
    assert!(f.run(&["--help"]).status.success());
}
#[test]
fn mock_docker_failure_continues() {
    use std::os::unix::fs::PermissionsExt;
    let f = Fixture::new();
    let compose = f.0.join("compose.yml");
    fs::write(&compose, "services: {}\n").unwrap();
    let config = include_str!("../examples/sacntr_mgr.example.toml")
        .replace("/opt/example/web/compose.yml", compose.to_str().unwrap())
        .replace("/opt/example/worker/compose.yml", compose.to_str().unwrap())
        .replace("secrets = [\"WORKER_PASSWORD\"]", "secrets = []");
    fs::write(f.0.join("config.toml"), config).unwrap();
    let mock = f.0.join("docker");
    fs::write(
        &mock,
        "#!/bin/sh\ncase \"$5\" in example-web) exit 1;; esac\nexit 0\n",
    )
    .unwrap();
    fs::set_permissions(&mock, fs::Permissions::from_mode(0o700)).unwrap();
    let out = f.run(&["-u", "all"]);
    assert!(!out.status.success());
    assert!(text(&out).contains("1 succeeded, 1 failed"));
}
