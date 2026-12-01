use crate::config::ServiceConfig;
use std::collections::HashMap;
use thiserror::Error;

#[derive(Debug, Error)]
pub enum EnvError {
    #[error("missing required secret: {0}")]
    MissingSecret(String),
}

pub fn build_environment(
    service: &ServiceConfig,
    decrypted_secrets: &HashMap<String, String>,
) -> Result<HashMap<String, String>, EnvError> {
    let mut env = service.env.clone();

    for secret_name in &service.secrets {
        let secret_value = decrypted_secrets
            .get(secret_name)
            .ok_or_else(|| EnvError::MissingSecret(secret_name.clone()))?;
        env.insert(secret_name.clone(), secret_value.clone());
    }
    Ok(env)
}

#[cfg(test)]
#[path = "../tests/unit/env.rs"]
mod tests;
