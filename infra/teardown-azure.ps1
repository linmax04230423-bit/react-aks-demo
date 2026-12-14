<#
Deletes the demo resource group and everything in it (AKS, its node resource group, ACR, public IP).

Usage:
  ./infra/teardown-azure.ps1 -SubscriptionId <subscription id>
#>
param(
    [Parameter(Mandatory = $true)][string]$SubscriptionId,
    [string]$ResourceGroup = 'rg-react-aks-demo'
)

$ErrorActionPreference = 'Stop'

$current = az account show --query id -o tsv
if ($current -ne $SubscriptionId) {
    throw "The Azure CLI is signed in to $current, not $SubscriptionId. Switch with 'az account set --subscription $SubscriptionId'."
}

Write-Host "Deleting resource group $ResourceGroup in $(az account show --query name -o tsv)..."
az group delete --name $ResourceGroup --yes --no-wait
if ($LASTEXITCODE -ne 0) { throw 'az group delete failed' }
Write-Host 'Deletion started. It finishes in the background in about 10 minutes.'
