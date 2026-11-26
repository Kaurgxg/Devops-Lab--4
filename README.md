# Advanced Deployment & Delivery Lab (Lab 4)

**Name:** Gurnoor Kaur
**Roll No:** 2301010138

## Contents

| # | Topic | Report | Source |
|---|-------|--------|--------|
| 1 | Disaster recovery mechanism | [PDF](pdfs/Q1_Disaster_Recovery_Mechanism_Completed_Updated.pdf) | [scripts/dr_drill.sh](scripts/dr_drill.sh) |
| 2 | Automated testing in a CI/CD pipeline | [PDF](pdfs/Q2_Automated_Testing_CICD_Pipeline_Completed_Updated.pdf) | [.github/workflows/](.github/workflows/), [tests/](tests/) |
| 3 | Blue-Green deployment | [PDF](pdfs/Q3_Blue_Green_Deployment_Strategy_Completed_Updated.pdf) | [nginx/blue-green.conf](nginx/blue-green.conf) |
| 4 | GitOps-based delivery | [PDF](pdfs/Q4_GitOps_Based_Delivery_Completed_Updated.pdf) | [gitops/](gitops/) |
| 5 | Advanced deployment strategies report | [PDF](pdfs/Q5_Advanced_Deployment_Strategies_Report_Completed_Updated.pdf) | (report only) |
| 6 | Secret management for the pipeline | [PDF](pdfs/Q6_Secret_Management_For_Pipeline_Completed_Updated.pdf) | [scripts/vault_ctl.sh](scripts/vault_ctl.sh) |
| 7 | Canary deployment | [PDF](pdfs/Q7_Canary_Deployment_Strategy_Completed_Updated.pdf) | [scripts/canary_rollout.sh](scripts/canary_rollout.sh) |

## 1. Disaster Recovery
Backup, standby failover and restore using a drill script, with recovery objectives
documented (RTO target 15s, RPO 0s through snapshots and an automatic standby switch).

    ./scripts/dr_drill.sh backup
    ./scripts/dr_drill.sh failover
    ./scripts/dr_drill.sh restore

## 2. Automated Testing in CI/CD
A GitHub Actions workflow runs the unit and integration tests on every push and pull
request. The deploy step only runs if the tests pass, so a failing test blocks the release.

    pip install -r requirements.txt
    pytest tests/ -v

## 3. Blue-Green Deployment
Nginx upstream pointing at the active environment (GREEN v2.0 on port 8082) with BLUE
(port 8081) kept as a warm standby. Switching the upstream gives a zero-downtime cutover
and an instant rollback. Trade-offs: duplicate infrastructure cost, and the database
schema must stay backward-compatible.

## 4. GitOps Delivery
Git is the single source of truth. A reconciliation script compares the desired state in
`gitops/git-state/manifest.json` with the live state and corrects any drift.

    ./gitops/gitops_reconciler.sh      # requires jq

## 5. Advanced Deployment Strategies Report
Comparison of Blue-Green, Canary and GitOps in terms of blast radius, rollback speed and
key risk (see the PDF).

| Strategy | Blast Radius | Rollback Speed | Key Risk |
|----------|--------------|----------------|----------|
| Blue-Green | Environment | Instant | Duplicate resource cost |
| Canary | Small % | Fast (traffic shift) | Metric lag if unmonitored |
| GitOps | Declarative | Git revert | Drift if manual edits occur |

## 6. Secret Management
Secrets are encrypted with AES-256-GCM and injected into a process's environment only at
runtime. The key file (`.vault.key`) is gitignored and no plaintext secrets are committed.

    ./scripts/vault_ctl.sh put PROD_DB_PASS 'your-secret-here'
    ./scripts/vault_ctl.sh inject -- ./your_command

## 7. Canary Deployment
Traffic is shifted in steps (10% -> 50% -> 100%) while the error rate is checked at each
step. If it exceeds 2.0%, the rollout is reverted automatically.

    ./scripts/canary_rollout.sh
    CANARY_ERR_AT_50=3.1 ./scripts/canary_rollout.sh   # demonstrates rollback

## Notes
- No credentials or keys are stored in this repository.
- Error rates in the canary script are simulated; replace `get_error_rate` with a real metrics query.
