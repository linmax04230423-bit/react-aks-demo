<#
Creates the Azure resources the pipeline deploys to: a resource group, a container registry (ACR)
and a one-node AKS cluster that can pull from the registry.

Costs money while it exists (mostly the AKS node VM). Remove everything with infra/teardown-azure.ps1.

Usage:
  az login                                    # sign in with the account that owns the subscription
  ./infra/setup-azure.ps1 -SubscriptionId <subscription id>
#>
param(
    [Parameter(Mandatory = $true)][string]$SubscriptionId,
    [string]$Location = 'canadacentral',
    [string]$ResourceGroup = 'rg-react-aks-demo',
    [string]$AksName = 'aks-react-aks-demo',
    [string]$AcrName = ('acrreactaksdemo' + (Get-Random -Minimum 1000 -Maximum 9999)),
    [string]$NodeSize = 'Standard_B2s'
)

$ErrorActionPreference = 'Stop'

function Invoke-Az {
    az @args
    if ($LASTEXITCODE -ne 0) { throw "az $($args -join ' ') failed" }
}

# Refuse to run against any subscription except the one named, e.g. a work subscription.
$current = az account show --query id -o tsv
if ($current -ne $SubscriptionId) {
    $currentName = az account show --query name -o tsv
    throw "The Azure CLI is signed in to '$currentName' ($current), not $SubscriptionId. Run 'az login' with the right account, then 'az account set --subscription $SubscriptionId', and try again."
}
Write-Host "Using subscription $(az account show --query name -o tsv) ($SubscriptionId)"

Write-Host 'Registering resource providers (first time only, can take a few minutes)...'
Invoke-Az provider register --namespace Microsoft.ContainerService --wait
Invoke-Az provider register --namespace Microsoft.ContainerRegistry --wait

Write-Host "Creating resource group $ResourceGroup..."
Invoke-Az group create --name $ResourceGroup --location $Location --output none

Write-Host "Creating container registry $AcrName..."
Invoke-Az acr create --resource-group $ResourceGroup --name $AcrName --sku Basic --output none

Write-Host "Creating AKS cluster $AksName (5-10 minutes)..."
Invoke-Az aks create `
    --resource-group $ResourceGroup `
    --name $AksName `
    --node-count 1 `
    --node-vm-size $NodeSize `
    --tier free `
    --generate-ssh-keys `
    --attach-acr $AcrName `
    --output none

$loginServer = az acr show --name $AcrName --query loginServer -o tsv

Write-Host ''
Write-Host 'Done. Put these in the COMMON_DEV and COMMON_PROD variable groups:' -ForegroundColor Green
[pscustomobject]@{
    COMMON_AKSName          = $AksName
    COMMON_AKSresourceGroup = $ResourceGroup
    COMMON_CRName           = $AcrName
    COMMON_CRBaseUrl        = $loginServer
} | Format-List
Write-Host "To pause the cluster and stop paying for the node: az aks stop -g $ResourceGroup -n $AksName"
