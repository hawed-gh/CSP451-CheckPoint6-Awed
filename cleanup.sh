#!/bin/bash
set -euo pipefail

RG="Student-RG-2253717"
VM="ck6-vm-hawed"
NIC="CK6-NIC"
PIP="CK6-PublicIP"
VNET="CK6-VNet"
NSG="CK6-NSG"

echo "This will delete CK6 resources from resource group: $RG"
echo "The resource group itself will NOT be deleted."
read -rp "Are you sure? Type yes to confirm: " CONFIRM

if [[ "$CONFIRM" != "yes" ]]; then
  echo "Aborted. Nothing was deleted."
  exit 0
fi

echo "[1/5] Deleting VM..."
az vm delete -g "$RG" -n "$VM" --yes --no-wait

echo "      Waiting 30 seconds for VM deletion..."
sleep 30

echo "[2/5] Deleting NIC..."
az network nic delete -g "$RG" -n "$NIC"

echo "[3/5] Deleting Public IP..."
az network public-ip delete -g "$RG" -n "$PIP"

echo "[4/5] Deleting VNet (includes subnet)..."
az network vnet delete -g "$RG" -n "$VNET"

echo "[5/5] Deleting NSG..."
az network nsg delete -g "$RG" -n "$NSG"

echo ""
echo "==== CLEANUP COMPLETE ===="
echo "Resource group $RG still exists for future checkpoints."
