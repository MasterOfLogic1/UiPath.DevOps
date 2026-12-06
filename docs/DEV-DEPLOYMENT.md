# DEV deployment integration guide

**Status: Unverified against your UiPath tenant. Use only with a non-production test folder.**

The central workflow is triggered from individual automation repositories using `templates/automation/.github/workflows/ci-cd.yml`. Choose the manual `deploy-dev` operation to make DEV Orchestrator changes. Ordinary pushes only run validation.

## Caller repository settings
Repository/organisation variables: `UIP_ORCH_URL`, `UIP_ORCH_ACC`.
GitHub `development` Environment variables: `UIP_ORCH_TENANT`, `UIP_APP_SCOPE`, `UIP_CLI_SHA256`.
GitHub `development` Environment secrets: `UIP_APP_ID`, `UIP_APP_SECRET`, optional `UIP_ASSET_CREDENTIALS_JSON`.
Set the SHA256 for an approved CLI download. Default CLI URL is **not set**; supply a vetted CLI URL when calling the workflow. A third-party raw GitHub download should not be used without vendor verification.
The environment's credentials must exist in the calling automation repository, not only the central repository.

## Flow
1. Validate manifests, verify `environment=development`, resolve DEV folder.
2. OAuth authentication using the external application.
3. Fetch published package versions, increment numeric package version.
4. Download approved legacy UiPath CLI, verify checksum, pack.
5. Create missing queues, buckets and assets without updating existing values.
6. Deploy to DEV using CLI, create new triggers **disabled**, verify package version.

## Safety and limitations
- API payloads, permissions, tenant package feed and CLI flags require an initial DEV integration test.
- Credential references resolve only from optional `UIP_ASSET_CREDENTIALS_JSON` environment secret. Prefer an approved enterprise credential vault for production.
- Existing resources are left unchanged, no deletions. Triggers never automatically enabled.
- Do not enable production promotion yet. Version allocation across different repos with the same package ID is not globally locked.
- Validate first, and ensure manually selected deploy-dev uses a test folder.
