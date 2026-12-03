mod config;
mod docker;
mod env;
mod secrets;

use clap::error::ErrorKind;
use clap::{ArgGroup, CommandFactory, Parser};
use std::collections::HashMap;
use std::path::PathBuf;
use std::process::ExitCode;
use zeroize::Zeroize;

#[derive(Debug, Parser)]
#[command(version, about = "Standalone Docker container manager")]
#[command(group(ArgGroup::new("action").args(["list", "stop", "up"])))]
struct Cli {
    /// Configuration file (default: ~/.config/sacntr_mgr/sacntr_mgr.toml)
    #[arg(short, long)]
    config: Option<PathBuf>,
    /// Show commands without executing Docker or AGE
    #[arg(long)]
    dry_run: bool,
    /// Configured service name or all (optional for list)
    service: Option<String>,
    /// List names, or status and logs for selected services
    #[arg(short, long)]
    list: bool,
    /// Stop selected services
    #[arg(short, long)]
    stop: bool,
    /// Start selected services
    #[arg(short, long)]
    up: bool,
    /// Validate the configuration without external commands
    #[arg(long, conflicts_with_all = ["action", "service", "dry_run"])]
    validate_config: bool,
}

fn default_config_path() -> Result<PathBuf, String> {
    std::env::var_os("HOME")
        .map(PathBuf::from)
        .map(|home| home.join(".config/sacntr_mgr/sacntr_mgr.toml"))
        .ok_or_else(|| "HOME environment variable is not set".to_string())
}

fn names(config: &config::Config) -> Vec<&String> {
    let mut names: Vec<_> = config.services.keys().collect();
    names.sort();
    names
}

fn display_names(config: &config::Config) {
    println!("Configured services:");
    for name in names(config) {
        println!("  {name}");
    }
    println!("Total configured services: {}", config.services.len());
}

fn show_help_config() {
    // Clap handles help first; recover only the selected config argument.
    let args: Vec<_> = std::env::args_os().skip(1).collect();
    let mut path = None;
    let mut iter = args.iter();
    while let Some(arg) = iter.next() {
        if arg == "--" {
            break;
        }
        if arg == "-c" || arg == "--config" {
            path = iter.next().map(PathBuf::from);
        } else if let Some(arg) = arg.to_str() {
            if let Some(value) = arg.strip_prefix("--config=") {
                path = Some(PathBuf::from(value));
            } else if let Some(value) = arg.strip_prefix("-c") {
                path = Some(PathBuf::from(value.trim_start_matches('=')));
            }
        }
    }
    match path.map_or_else(default_config_path, Ok) {
        Ok(path) => match config::load_config(path) {
            Ok(config) => display_names(&config),
            Err(err) => eprintln!("Configuration notice: {err}"),
        },
        Err(err) => eprintln!("Configuration notice: {err}"),
    }
}

fn operate(
    cli: &Cli,
    config: &config::Config,
    name: &str,
) -> Result<(), Box<dyn std::error::Error>> {
    let service = &config.services[name];
    let compose = &service.compose;
    let project = &service.project_name;
    let runtime = &config.runtime;
    println!("Service: {name}");
    if cli.dry_run {
        if cli.list {
            docker::show_list_commands(
                compose,
                project,
                &runtime.since_time,
                runtime.log_tail,
            );
        } else if cli.stop {
            docker::show_stop_command(compose, project);
        } else {
            docker::show_start_command(compose, project);
        }
        return Ok(());
    }
    docker::validate_compose_file(compose)?;
    let mut decrypted = if service.secrets.is_empty() {
        HashMap::new()
    } else {
        let identity = secrets::resolve_identity_file(&config.secrets)?;
        secrets::load_age_secrets(
            std::path::Path::new(&config.secrets.age_file),
            &identity,
        )?
    };
    let result = env::build_environment(service, &decrypted);
    for value in decrypted.values_mut() {
        value.zeroize();
    }
    let mut runtime_env = result?;
    let result = if cli.list {
        docker::list_service(compose, project, &runtime_env).and_then(|()| {
            docker::show_logs(
                compose,
                project,
                &runtime.since_time,
                runtime.log_tail,
                &runtime_env,
            )
        })
    } else if cli.stop {
        docker::stop_service(compose, project, &runtime_env)
    } else {
        docker::start_service(compose, project, &runtime_env)
    };
    for value in runtime_env.values_mut() {
        value.zeroize();
    }
    result
}

fn run(cli: &Cli) -> Result<bool, Box<dyn std::error::Error>> {
    if !cli.list && !cli.stop && !cli.up && !cli.validate_config {
        if cli.service.is_some() || cli.dry_run {
            return Err("an operation is required".into());
        }
        Cli::command().print_help()?;
        println!();
        show_help_config();
        return Ok(true);
    }
    if (cli.stop || cli.up) && cli.service.is_none() {
        return Err("specify a service name or all".into());
    }
    let path = cli.config.clone().map_or_else(default_config_path, Ok)?;
    let config = config::load_config(path)?;
    if cli.validate_config {
        println!("Configuration valid");
        return Ok(true);
    }
    let Some(selector) = &cli.service else {
        display_names(&config);
        return Ok(true);
    };
    let selected = if selector == "all" {
        names(&config)
    } else if let Some((name, _)) = config.services.get_key_value(selector) {
        vec![name]
    } else {
        display_names(&config);
        return Err(format!("Unknown service: {selector}").into());
    };
    let mut failures = 0;
    for name in &selected {
        match operate(cli, &config, name) {
            Ok(()) => println!("OK: {name}"),
            Err(err) => {
                eprintln!("ERROR: {name}: {err}");
                failures += 1;
            }
        }
    }
    println!(
        "Services: {} succeeded, {} failed",
        selected.len() - failures,
        failures
    );
    Ok(failures == 0)
}

fn main() -> ExitCode {
    let cli = match Cli::try_parse() {
        Ok(cli) => cli,
        Err(err) if err.kind() == ErrorKind::DisplayHelp => {
            let _ = err.print();
            show_help_config();
            return ExitCode::SUCCESS;
        }
        Err(err) => err.exit(),
    };
    match run(&cli) {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(err) => {
            eprintln!("ERROR: {err}");
            ExitCode::FAILURE
        }
    }
}
