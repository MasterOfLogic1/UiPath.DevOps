# Architecture

- `manifest.json` declares queues, buckets, and triggers.
- Environment JSON files declare environment-specific assets, credential references, folder and trigger activation.
- Runtime `Data/Config.xlsx` is outside deployment automation.
- Credentials reside in an approved vault or GitHub Environment Secrets.
- Create missing resources idempotently; never delete resources automatically.
- Version by numeric package versions; serialize competing builds.
- Build and test release artifact in DEV, then promote that exact package to PROD after approval.
- Initial starter scripts do not mutate Orchestrator.
