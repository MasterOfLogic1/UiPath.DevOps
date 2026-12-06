# UiPath.DevOps

Central reusable UiPath deployment framework (development integration candidate).

## Features
- Validates automation `Deployment/manifest.json` (queues, storage buckets, triggers) and `Deployment/development.json` (environment folder and assets).
- DEV-only OAuth connection, numeric package version selection (including legacy four-part versions), CLI pack/deploy, missing-resource creation and disabled trigger creation.
- Validation runs on push; **deployment is only available when an automation repository explicitly calls `operation: deploy-dev`**. No production deployment exists.
- `Data/Config.xlsx` is runtime-only and is never read or modified.

## Files
- [Reusable workflow](.github/workflows/deploy.yml)
- [Validation composite action](.github/actions/validate/action.yml)
- [DEV deployment composite action](.github/actions/deploy-dev/action.yml)
- [DEV onboarding instructions](docs/DEV-DEPLOYMENT.md)
- [Automation workflow example](templates/automation/.github/workflows/ci-cd.yml)

## Safety / status
**Not yet verified with HelpAtHome DEV Orchestrator.** UiPath API payloads, external-app scopes, feed-specific version lookup and CLI compatibility require integration testing. Existing queues, buckets, assets and triggers are not updated or deleted. Any newly provisioned trigger is disabled. Production deploy is not supported.

The repository was public when prepared: do not commit company tokens, secrets, private process data or customer information. Use approved CLI artifacts and verify `UIP_CLI_SHA256`. For organisation use, review the GitHub Actions policy for executing actions from this personal repository.

The authoritative organisation repository remains `HelpAtHome/UiPath.DeploymentFramework`. Changes here do **not** automatically update that repository; copy or merge the reviewed changes into the organisation repository before switching its consumers.
