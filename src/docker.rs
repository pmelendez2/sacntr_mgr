use std::collections::HashMap;
use std::path::Path;
use std::process::Command;

pub fn validate_compose_file(
    compose: &str,
) -> Result<(), Box<dyn std::error::Error>> {
    let path = Path::new(compose);

    if !path.is_file() {
        return Err(format!("compose file not found: {compose}").into());
    }

    Ok(())
}

fn run_docker_with_env(
    args: &[&str],
    env: &HashMap<String, String>,
) -> Result<(), Box<dyn std::error::Error>> {
    let status = Command::new("docker").args(args).envs(env).status()?;

    if !status.success() {
        return Err(format!("docker {} failed", args.join(" ")).into());
    }

    Ok(())
}

pub fn start_service(
    compose: &str,
    project: &str,
    env: &HashMap<String, String>,
) -> Result<(), Box<dyn std::error::Error>> {
    validate_compose_file(compose)?;

    println!("Starting service: {project}");

    run_docker_with_env(
        &["compose", "-f", compose, "-p", project, "up", "-d"],
        env,
    )
}

pub fn stop_service(
    compose: &str,
    project: &str,
    env: &HashMap<String, String>,
) -> Result<(), Box<dyn std::error::Error>> {
    validate_compose_file(compose)?;

    println!("Stopping service: {project}");

    run_docker_with_env(&["compose", "-f", compose, "-p", project, "stop"], env)
}

pub fn list_service(
    compose: &str,
    project: &str,
    env: &HashMap<String, String>,
) -> Result<(), Box<dyn std::error::Error>> {
    validate_compose_file(compose)?;

    run_docker_with_env(&["compose", "-f", compose, "-p", project, "ps"], env)
}

pub fn show_logs(
    compose: &str,
    project: &str,
    since_time: &str,
    log_tail: usize,
    env: &HashMap<String, String>,
) -> Result<(), Box<dyn std::error::Error>> {
    validate_compose_file(compose)?;

    run_docker_with_env(
        &[
            "compose",
            "-f",
            compose,
            "-p",
            project,
            "logs",
            "--since",
            since_time,
            "--tail",
            &log_tail.to_string(),
        ],
        env,
    )
}

pub fn show_start_command(compose: &str, project: &str) {
    println!(
        "docker compose -f {compose} \
         -p {project} up -d"
    );
}

pub fn show_stop_command(compose: &str, project: &str) {
    println!(
        "docker compose -f {compose} \
         -p {project} stop"
    );
}

pub fn show_list_commands(
    compose: &str,
    project: &str,
    since_time: &str,
    log_tail: usize,
) {
    println!(
        "docker compose -f {compose} \
         -p {project} ps"
    );

    println!(
        "docker compose -f {compose} \
         -p {project} logs \
         --since {since_time} \
         --tail {log_tail}"
    );
}
