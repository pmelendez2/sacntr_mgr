use super::*;

#[test]
fn merge_and_missing_secret() {
    let service = ServiceConfig {
        compose: "example.yml".into(),
        project_name: "example".into(),
        env: HashMap::from([("TZ".into(), "UTC".into())]),
        secrets: vec!["VALUE".into()],
    };
    assert!(build_environment(&service, &HashMap::new()).is_err());
    let env = build_environment(
        &service,
        &HashMap::from([("VALUE".into(), "synthetic".into())]),
    )
    .unwrap();
    assert_eq!(env["TZ"], "UTC");
    assert_eq!(env["VALUE"], "synthetic");
}
