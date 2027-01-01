#!/usr/bin/env bash
# Creates everything the API needs in Azure. Run it once, in Azure Cloud Shell (Bash):
#   bash azure_setup.sh REGION
# It is safe to run again if it stops halfway. It contains no passwords or keys.
set -euo pipefail

REGION="${1:?Give a region, for example: bash azure_setup.sh swedencentral}"
OWNER=jnmiddleton
REPO=3D_DT_Course
APP=shadetwin-api
GROUP=shadetwin-rg
ENVIRONMENT=shadetwin-env
IDENTITY=shadetwin-github
IMAGE="ghcr.io/$OWNER/$APP:latest"

echo "1/5 Checking that the container image is public"
TOKEN=$(curl -fsS "https://ghcr.io/token?scope=repository:$OWNER/$APP:pull" | jq -r .token) || TOKEN=""
STATUS=$(curl -s -o /dev/null -w '%{http_code}' \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/vnd.oci.image.index.v1+json" \
  -H "Accept: application/vnd.oci.image.manifest.v1+json" \
  -H "Accept: application/vnd.docker.distribution.manifest.v2+json" \
  "https://ghcr.io/v2/$OWNER/$APP/manifests/latest") || true
if [ "$STATUS" != "200" ]; then
  echo "STOP: $IMAGE cannot be downloaded (status $STATUS)."
  echo "Check that the GitHub workflow has run, and that the package is public."
  exit 1
fi

echo "2/5 Switching on the Azure services (this can take a few minutes)"
az provider register --namespace Microsoft.App --wait
az provider register --namespace Microsoft.ManagedIdentity --wait

echo "3/5 Creating the API in $REGION"
az group create --name "$GROUP" --location "$REGION" --output none
if ! az containerapp env show --name "$ENVIRONMENT" --resource-group "$GROUP" --output none 2>/dev/null; then
  az containerapp env create --name "$ENVIRONMENT" --resource-group "$GROUP" \
    --location "$REGION" --logs-destination none --output none
fi
az containerapp create --name "$APP" --resource-group "$GROUP" \
  --environment "$ENVIRONMENT" --image "$IMAGE" \
  --target-port 10000 --ingress external \
  --cpu 0.5 --memory 1.0Gi --min-replicas 0 --max-replicas 1 --output none

echo "4/5 Telling the API its own address"
ADDRESS="https://$(az containerapp show --name "$APP" --resource-group "$GROUP" \
  --query properties.configuration.ingress.fqdn --output tsv)"
az containerapp update --name "$APP" --resource-group "$GROUP" \
  --set-env-vars "PYGEOAPI_URL=$ADDRESS" --output none

echo "5/5 Allowing GitHub Actions of this repository (branch main) to update the API"
az identity create --name "$IDENTITY" --resource-group "$GROUP" --location "$REGION" --output none
CLIENT_ID=$(az identity show --name "$IDENTITY" --resource-group "$GROUP" --query clientId --output tsv)
PRINCIPAL_ID=$(az identity show --name "$IDENTITY" --resource-group "$GROUP" --query principalId --output tsv)
GITHUB=$(curl -fsS "https://api.github.com/repos/$OWNER/$REPO")
OWNER_ID=$(jq -r .owner.id <<<"$GITHUB")
REPO_ID=$(jq -r .id <<<"$GITHUB")
az identity federated-credential create --name github-main \
  --identity-name "$IDENTITY" --resource-group "$GROUP" \
  --issuer https://token.actions.githubusercontent.com \
  --subject "repo:$OWNER@$OWNER_ID/$REPO@$REPO_ID:ref:refs/heads/main" \
  --audiences api://AzureADTokenExchange --output none
GROUP_ID=$(az group show --name "$GROUP" --query id --output tsv)
az role assignment create --assignee-object-id "$PRINCIPAL_ID" \
  --assignee-principal-type ServicePrincipal \
  --role Contributor --scope "$GROUP_ID" --output none

echo
echo "Done. Address of the API: $ADDRESS/collections"
echo
echo "Add these three as VARIABLES in GitHub:"
echo "AZURE_CLIENT_ID        $CLIENT_ID"
echo "AZURE_TENANT_ID        $(az account show --query tenantId --output tsv)"
echo "AZURE_SUBSCRIPTION_ID  $(az account show --query id --output tsv)"