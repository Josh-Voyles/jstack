---
name: sap-govcloud
description: "SAP HANA, NetWeaver, Pacemaker HA, Backint, and STIG guardrails on AWS GovCloud. Use for /sap-govcloud or SAP workloads."
---

# SAP on AWS GovCloud

Apply these rules whenever designing, editing, auditing, or troubleshooting **SAP workloads** (HANA, NetWeaver, ASCS/ERS, Pacemaker/STONITH, Backint, `saptune`, SAP STIG) on AWS or AWS GovCloud (`aws-us-gov`). Follow [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md) for Always-Pause gates, Data Hygiene, and precedence over official global `aws-*` skills.

## 1. Standalone GovCloud & identity guardrails

- **Identity & region first:** For authorized live AWS reads, verify the intended profile, account ID, `arn:aws-us-gov:` partition, and region per [Safety Gates](../dev-mode/references/safety-gates.md#authorized-live-reads). Obtain explicit approval before executing on live hosts, including health checks, or writing to AWS.
- **Partition, FIPS & isolation:** Never hardcode `arn:aws:` or commercial regions; verify GovCloud service parity, use FIPS endpoints (`AWS_USE_FIPS_ENDPOINT=true`) where required, encrypt all storage, backups, and logs with customer-managed KMS keys (rotation enabled) and TLS 1.2+, enforce IMDSv2 and private VPC endpoints (including `ec2` and `sts`), and never expose `0.0.0.0/0` on admin or SAP ports.
- **Data hygiene (FedRAMP / DoD IL4-IL5 / ITAR / CUI):** Never paste customer AWS account IDs, ARNs, private IPs, SAP SIDs/hostnames, credentials, or CUI into committed logs, CR/PR descriptions, external web queries, or world-readable `/tmp` files (use `chmod 700` scratch dirs).

## 2. SAP on AWS architecture and HA safety

- **Certified compute, OS, and regional parity:** Keep SAP HANA and NetWeaver on SAP-certified EC2 instance families (e.g., `r6i`, `r7i`, `x2iedn`, High Memory `u-*`) and certified OS releases. Verify regional parity between `us-gov-west-1` and `us-gov-east-1` for High Memory `u-*` and `x2iedn` instance types before designing DR or multi-region deployments. Distinguish **SLES for SAP** (`crm`, `SAPHanaSR` or SLES 15 SP5+ `SAPHanaSR-angi`, `saptune`, LTSS minor-release lock) vs **RHEL for SAP** (`pcs`, `tuned-adm`, E4S minor-release lock `subscription-manager release --set=...`). Never silently change instance family, CPU/RAM ratio, or OS minor/major version without checking SAP Note certification.
- **Storage layout and protection:** Keep `/hana/data`, `/hana/log`, `/hana/shared`, and `/usr/sap` on SAP-compliant EBS (`gp3`/`io2`) or EFS/FSx layouts meeting SAP HANA storage KPIs (IOPS, throughput, striping where required). Never leave EBS `gp3` at its default 125 MiB/s throughput (fails SAP HANA KPIs); size throughput and IOPS explicitly. Protect data/log volumes and Backint S3 buckets with `RemovalPolicy.RETAIN`, `DeletionPolicy: Retain`, and `UpdateReplacePolicy: Retain`, plus explicit backup and snapshot policies.
- **AWS Backint Agent & Data Provider:** Verify Backint targets KMS-encrypted GovCloud S3 via VPC gateway endpoint with least-privilege instance-profile IAM scoped to the backup bucket/prefix and KMS key. Keep **AWS Data Provider for SAP** (SAP Note 1656250) installed and permitted to reach EC2 and CloudWatch endpoints so SAP support remains valid.
- **Overlay IP & cluster networking:** Allocate SAP HA Overlay IP CIDRs **outside** the VPC CIDR, set `SourceDestCheck=false` on cluster ENIs, and configure VPC route tables plus NLB/TGW routing for cross-VPC and on-prem access. Corosync on AWS VPC must use **unicast** (`udpu` or `knet`, UDP 5404-5405, TCP 2224 `pcsd`); AWS VPC does not support multicast.
- **Pacemaker / Corosync / STONITH HA:**
  - Verify AWS fence agent (`fence_aws`) and overlay IP (`aws-vpc-move-ip` / `aws-vpc-route53`) IAM policies follow least privilege, support IMDSv2, and target the `aws-us-gov` region/endpoint via `ec2` and `sts` VPC endpoints.
  - Before any node reboot, OS patch, kernel update, or HA config change, verify cluster health (`crm_mon -1` on SLES / `pcs status` on RHEL) and put the target resource or node into Pacemaker maintenance mode as required by the runbook so fencing (STONITH) does not trigger split-brain or unplanned takeover.
  - Enforce **secondary-first** rolling HA patch order: patch the secondary node first, verify HANA System Replication is `ACTIVE` and synchronized via `systemReplicationStatus.py` (`rc=15`, run as `<sid>adm`, not `hdbnsutil -sr_state` exit code 0 alone), perform a controlled Pacemaker takeover, patch the former primary, then verify sync and exit maintenance mode.
  - For ASCS/ERS (`ENSA2`), verify enqueue replication state before moving or restarting ASCS/ERS nodes.
- **OS tuning vs STIG/CIS hardening:** Account for SAP-required OS tuning (`saptune` on SLES, `tuned-adm` SAP profiles on RHEL, sysctl/limits, `umask`, `/usr/sap` and `/tmp` mount options like `noexec`/`nosuid` caveats, SELinux/firewalld rules). Whenever applying STIG/CIS hardening to SAP hosts, explicitly guard known SAP conflicts: `systemd-logind` **`RemoveIPC=no`** (SAP Note 2292690), `fapolicyd` SAP path allowlist, `auditd` exclusions on `/hana/data` and `/hana/log`, and kernel `fips=1` compatibility with CommonCryptoLib and Corosync `knet`, alongside SAP start/stop, HANA memory/hugepages, and Corosync unicast/fencing traffic.

## 3. Change and cutover rigor

- **No destructive one-wave replacements on stateful infra:** Never allow CDK/CloudFormation refactors to replace live EBS/HANA volumes, KMS keys, S3 buckets, VPC/TGW routes, or active cluster nodes. Compare the local CDK assembly with a saved template per the [offline gate](../dev-mode/references/safety-gates.md#local-offline). Review removals, additions, and replacement properties; a renamed logical ID can appear as a removal and addition.
- **Pre-flight, rollout, rollback:** Every live SAP/HA change requires (1) read-only pre-flight health check, (2) rolling blast-radius caps (`serial: 1`, `MaxConcurrency: "1"`, `MaxErrors: "0"`), (3) explicit rollback steps, and (4) operator sign-off before execution.
