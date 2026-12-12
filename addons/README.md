# Project add-ons

Install only the profiles a project needs. Each command adds skills to that project's skill directories. The add-ons work alone, together, or with a global jstack install.

| Profile | Skills | Use it for |
|---|---|---|
| `aws` | [aws-infra](aws/aws-infra/SKILL.md), [ssm-documents](aws/ssm-documents/SKILL.md) | CDK, templates, SDKs, local emulation, and Systems Manager documents |
| `govcloud` | [govcloud](govcloud/govcloud/SKILL.md) | GovCloud partition, region, service availability, and compliance requirements |
| `amazon` | [amazon-workflow](amazon/amazon-workflow/SKILL.md) | Brazil packages and Amazon code reviews |
| `sap-sandbox` | [sap-sandbox](sap-sandbox/sap-sandbox/SKILL.md) | Explicitly requested, isolated SAP tests only |

```bash
./install.sh --project ~/projects/homelab --profile aws
./install.sh --project ~/work/package --profile amazon
./install.sh --project ~/work/package --profile govcloud
./install.sh --project ~/work/package --uninstall --profile govcloud
```

Name a skill in the task to use it explicitly. For example, “Use `amazon-workflow` and `govcloud` to review this package's synthesized template. Run local checks only.” The package's build instructions determine how to produce the artifact. The target environment determines which constraints to check.

Install `sap-sandbox` only in a dedicated test checkout, never in a shared parent directory. Some agents advertise every installed skill or inherit them from parent directories. Use a separate session with credentials and network access restricted to the test target. Skill instructions cannot enforce account isolation.

```bash
./install.sh --project ~/labs/isolated-test --profile sap-sandbox
```

**Upgrading:** The former `all` and `aws-sap` profiles have retired. Run `./install.sh` for the original targets first (include the original target flags or `--project` if used). This refreshes shared skills and prunes the three retired managed skills. For a project that previously had only the combined add-on, uninstall its managed skills with `./install.sh --project <dir> --uninstall` instead. Then add the individual profiles above. Preview with `--dry-run`.
