#!/bin/bash
set -euo pipefail

# ── Variables ──────────────────────────────────────────────────────────────────
RESOURCE_GROUP="Student-RG-2253717"
LOCATION="canadacentral"
TEMPLATE_FILE="azuredeploy.json"
DEPLOYMENT_NAME="ck6-deploy-$(date +%Y%m%d-%H%M%S)"
ADMIN_USER="azureuser"

# ── Detect my public IP ────────────────────────────────────────────────────────
echo "[1/7] Detecting your current public IP..."
MY_IP="$(curl -s https://ifconfig.me)/32"
echo "      Source IP for SSH rule: $MY_IP"

# ── Read SSH public key ────────────────────────────────────────────────────────
SSH_KEY="$(cat ~/.ssh/id_rsa.pub)"

# ── Validate template ──────────────────────────────────────────────────────────
echo "[2/7] Validating ARM template..."
az deployment group validate \
  --resource-group "$RESOURCE_GROUP" \
  --template-file "$TEMPLATE_FILE" \
  --parameters sshSourcePrefix="$MY_IP" sshPublicKey="$SSH_KEY" \
  -o table
echo "      Validation passed."

# ── Deploy ─────────────────────────────────────────────────────────────────────
echo "[3/7] Deploying template (deployment name: $DEPLOYMENT_NAME)..."
az deployment group create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$DEPLOYMENT_NAME" \
  --template-file "$TEMPLATE_FILE" \
  --parameters sshSourcePrefix="$MY_IP" sshPublicKey="$SSH_KEY" \
  -o table
echo "      Deployment complete."

# ── Retrieve outputs ───────────────────────────────────────────────────────────
echo "[4/7] Retrieving deployment outputs..."
PUBLIC_IP=$(az deployment group show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$DEPLOYMENT_NAME" \
  --query "properties.outputs.publicIpAddress.value" -o tsv)

SSH_CMD=$(az deployment group show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$DEPLOYMENT_NAME" \
  --query "properties.outputs.sshCommand.value" -o tsv)

WEB_URL=$(az deployment group show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$DEPLOYMENT_NAME" \
  --query "properties.outputs.webUrl.value" -o tsv)

echo "      Public IP:   $PUBLIC_IP"
echo "      SSH Command: $SSH_CMD"
echo "      Web URL:     $WEB_URL"

# ── Wait for cloud-init ────────────────────────────────────────────────────────
echo "[5/7] Waiting 75 seconds for cloud-init to finish installing NGINX..."
sleep 75

# ── Test HTTP ──────────────────────────────────────────────────────────────────
echo "[6/7] Testing HTTP access..."
curl -I "http://$PUBLIC_IP"

# ── Test SSH ──────────────────────────────────────────────────────────────────
echo "[7/7] Testing SSH access..."
ssh -o StrictHostKeyChecking=no "$ADMIN_USER@$PUBLIC_IP" "echo 'SSH is working on: \$(hostname)'"

echo ""
echo "==== DEPLOYMENT COMPLETE ===="
echo "Public IP:   $PUBLIC_IP"
echo "SSH Command: $SSH_CMD"
echo "Web URL:     $WEB_URL"
