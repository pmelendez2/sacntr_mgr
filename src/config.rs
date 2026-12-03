use serde::Deserialize;
use std::collections::HashMap;
use std::fs;
use std::path::Path;
use thiserror::Error;

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Config {
    pub runtime: RuntimeConfig,

    // AGE secret configuration
    pub secrets: SecretsConfig,

    // Service names are dynamic and come from TOML
    pub services: HashMap<String, ServiceConfig>,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct RuntimeConfig {
    pub since_time: String,
    pub log_tail: usize,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct SecretsConfig {
    // Path to the AGE-encrypted standalone-container secrets file
    pub age_file: String,

    // Directory containing AGE identity files
    pub identity_dir: String,

    // Suffix used when constructing an AGE identity filename
    pub identity_suffix: String,

    // Optional hostname-to-AGE-identity-name mappings
    #[serde(default)]
    pub identity_names: HashMap<String, String>,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct ServiceConfig {
    pub compose: String,
    pub project_name: String,

    // Non-secret environment variables for this service
    // Missing [services.<name>.env] sections become an empty map
    #[serde(default)]
    pub env: HashMap<String, String>,

    // Names of secrets this service requires
    //
    // If omitted from TOML, defaults to an empty list.
    #[serde(default)]
    pub secrets: Vec<String>,
}

#[derive(Debug, Error)]
pub enum ConfigError {
    #[error("failed to read config file {path}: {source}")]
    Read { path: String, source: std::io::Error },

    #[error(
        "failed to parse config file {path}{location}; check schema and TOML syntax"
    )]
    Parse { path: String, location: String, source: Box<toml::de::Error> },

    // TOML parsed successfully, but the configuration is unusable
    #[error("invalid configuration: {0}")]
    Invalid(String),
}

// Validate the parsed configuration before
// it is used by the program
impl Config {
    pub fn validate(&self) -> Result<(), ConfigError> {
        // Validate AGE configuration
        if self.secrets.age_file.trim().is_empty() {
            return Err(ConfigError::Invalid(
                "secrets.age_file must not be empty".to_string(),
            ));
        }

        if self.secrets.identity_dir.trim().is_empty() {
            return Err(ConfigError::Invalid(
                "secrets.identity_dir must not be empty".to_string(),
            ));
        }

        if self.secrets.identity_suffix.trim().is_empty() {
            return Err(ConfigError::Invalid(
                "secrets.identity_suffix must not be empty".to_string(),
            ));
        }

        // Validate optional AGE hostname mappings.
        for (host, identity_name) in &self.secrets.identity_names {
            if host.trim().is_empty() {
                return Err(ConfigError::Invalid(
                    "secrets.identity_names contains an empty hostname"
                        .to_string(),
                ));
            }

            if identity_name.trim().is_empty() {
                return Err(ConfigError::Invalid(format!(
                    "AGE identity name for host '{host}' must not be empty"
                )));
            }
        }

        for (name, service) in &self.services {
            if name.trim().is_empty() || name == "all" {
                return Err(ConfigError::Invalid(
                    "service name must not be empty or reserved (all)"
                        .to_string(),
                ));
            }

            if service.compose.trim().is_empty() {
                return Err(ConfigError::Invalid(format!(
                    "services.{name}.compose must not be empty"
                )));
            }

            if service.project_name.trim().is_empty() {
                return Err(ConfigError::Invalid(format!(
                    "services.{name}.project_name must not be empty"
                )));
            }

            // Validate non-secret environment variables
            for (key, value) in &service.env {
                if key.trim().is_empty() {
                    return Err(ConfigError::Invalid(format!(
                        "services.{name}.env contains an empty variable name"
                    )));
                }

                if value.is_empty() {
                    return Err(ConfigError::Invalid(format!(
                        "services.{name}.env.{key} must not be empty"
                    )));
                }
            }

            for secret in &service.secrets {
                if secret.trim().is_empty() {
                    return Err(ConfigError::Invalid(format!(
                        "services.{name}.secrets contains an empty secret name"
                    )));
                }
            }
        }

        Ok(())
    }
}

pub fn load_config<P: AsRef<Path>>(path: P) -> Result<Config, ConfigError> {
    let path_ref = path.as_ref();
    let path_string = path_ref.display().to_string();

    let contents = fs::read_to_string(path_ref).map_err(|source| {
        ConfigError::Read { path: path_string.clone(), source }
    })?;

    // Parse into Config instead of immediately returning
    // toml::from_str()
    let config: Config = toml::from_str(&contents).map_err(|source| {
        // Report the error location without exposing configuration values.
        let location = source
            .span()
            .and_then(|span| contents.get(..span.start))
            .map(|prefix| {
                let line =
                    prefix.bytes().filter(|byte| *byte == b'\n').count() + 1;

                let column = prefix
                    .rsplit('\n')
                    .next()
                    .map_or(1, |value| value.chars().count() + 1);

                format!(" at line {line}, column {column}")
            })
            .unwrap_or_else(|| " (location unavailable)".to_string());

        ConfigError::Parse {
            path: path_string,
            location,
            source: Box::new(source),
        }
    })?;

    // Validate all configuration fields after TOML parsing.
    config.validate()?;

    // Return only validated configuration
    Ok(config)
}
