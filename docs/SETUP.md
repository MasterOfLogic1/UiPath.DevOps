# Setup

Copy the `templates/manifest.json` and environment JSON files into `Deployment/` in each automation repository. `Config.xlsx` remains for process runtime only. Never put actual credentials in JSON. Configure separate DEV and PROD GitHub Environments with protected production approvals. The starter workflow is validation-only; deployment and provisioning must be implemented and integration tested before enabling.
