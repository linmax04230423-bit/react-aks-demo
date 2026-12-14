# React AKS demo

A small React app deployed to Azure Kubernetes Service (AKS) with an Azure DevOps pipeline. The pipeline follows the same structure as `cxp-checkout/devops`: a Build stage, one reusable deploy stage per environment, variable groups, `<<placeholder>>` replacement, then `kubectl apply`.

## How it maps to checkout

| This repo | cxp-checkout | Difference |
|---|---|---|
| `devops/azure-pipelines.yml` | same file | Stages DEV → PROD only; no `releaseStream` |
| `devops/azure-deploy.yml` | same file | Two variable groups per stage (`COMMON_<ENV>`, `DEMO_<ENV>`) instead of three |
| `devops/templates/replace-placeholders.yml` | same file | Same `Replace-FileContent` mechanism. Also fails on any leftover `<<X>>`, and doesn't print the secret file |
| `devops/templates/deploy.yml` | `get-container-image`, `setup-kubelogin`, `create-namespace`, `deploy` from `cxp-yaml-templates` | Written here, since a personal org can't use that repo |
| `devops/k8s/deployment.yml`, `secrets.yml` | same files | Smaller; no Key Vault CSI volume |
| `devops/k8s/service.yml` | `service.yml` + `ingress.yml` | A `LoadBalancer` service with a public IP, no ingress or TLS |
| `docker/40-app-config.sh` | (none) | A static React app can't read `process.env` at runtime like Next.js, so the container writes `config.js` from the env vars at start-up |

## 1. Run it locally

```powershell
npm install
npm run dev
```

## 2. Create the Azure resources

This costs money while it exists, mostly the one AKS node VM (`Standard_B2s`). Pause the cluster with `az aks stop` or delete everything with `infra/teardown-azure.ps1`.

If you also use the Azure CLI for work, give this account its own CLI profile so the two logins never mix. Run every `az` command for this demo in that shell.

```powershell
$env:AZURE_CONFIG_DIR = "$HOME\.azure-personal"   # separate CLI profile for this account
az login                       # sign in with the account that owns the subscription
az account set --subscription <subscription id>
./infra/setup-azure.ps1 -SubscriptionId <subscription id>
```

The script refuses to run if the CLI is signed in to any other subscription. At the end it prints the values for the `COMMON_*` variable groups.

## 3. Set up Azure DevOps

1. Go to https://dev.azure.com, sign in with the same account, and create an organization and a project.
2. **Repo:** the code lives on GitHub (https://github.com/linmax04230423-bit/react-aks-demo). The pipeline reads it from there, so nothing is pushed to Azure Repos. In step 6, pick **GitHub** as the source.
3. **Agents:** a new organization has no free Microsoft-hosted pipeline minutes until Microsoft grants them. Request them at https://aka.ms/azpipelines-parallelism-request (takes a few business days), or set up a self-hosted agent and change `vmImage: ubuntu-latest` to `name: <your pool>`.
4. **Service connection:** Project settings → Service connections → New → Azure Resource Manager → Workload identity federation (automatic). Pick the subscription and resource group `rg-react-aks-demo`, and name it `demo-azure-connection`.
5. **Variable groups:** Pipelines → Library → + Variable group. Create these four:

   | Group | Variables |
   |---|---|
   | `COMMON_DEV` | `COMMON_AKSName`, `COMMON_AKSresourceGroup`, `COMMON_CRName`, `COMMON_CRBaseUrl`: values from step 2 |
   | `COMMON_PROD` | Clone `COMMON_DEV`. The demo deploys both environments to the same cluster. |
   | `DEMO_DEV` | `DEMO_aksnamespace` = `demo-dev`, `APP_ENV` = `DEV`, `REPLICAS_NUMBER` = `1`, `DEMO_API_BASE_PATH` = `https://api.dev.example.com`, `DEMO_GREETING` = `Hello from DEV`, `DEMO_SECRET` = any value, marked secret (lock icon) |
   | `DEMO_PROD` | Same names: `demo-prod`, `PROD`, `1`, `https://api.example.com`, `Hello from PROD`, a secret |

6. **Pipeline:** Pipelines → New pipeline → GitHub → authorize the Azure Pipelines app for `linmax04230423-bit/react-aks-demo` → pick the repo → Existing Azure Pipelines YAML file → `/devops/azure-pipelines.yml` → Run. On the first run, click **Permit** for the service connection, the variable groups and the environments.
7. **App:** the DEV stage log ends with `App URL: http://<ip>`. Open it to see the DEV values.
8. **Gate PROD (optional):** Pipelines → Environments → PROD → Approvals and checks → Approvals.

## Clean up

```powershell
./infra/teardown-azure.ps1 -SubscriptionId <subscription id>
```
