#!/usr/bin/env bash
set -euo pipefail

# Example diagnostic script
# Usage: ./diagnose.sh --resource <NAME> --region <REGION>

RESOURCE=""
REGION="us-east-1"

while [[ $# -gt 0 ]]; do
  case $1 in
    --resource) RESOURCE="$2"; shift 2 ;;
    --region)   REGION="$2"; shift 2 ;;
    *)          echo "Unknown option: $1"; exit 1 ;;
  esac
done

if [[ -z "$RESOURCE" ]]; then
  echo "Usage: $0 --resource <NAME> [--region <REGION>]"
  exit 1
fi

echo "============================================"
echo " Diagnostics for: $RESOURCE"
echo " Region: $REGION"
echo "============================================"

# Example check: verify resource exists
echo ""
echo "--- Check 1: Resource exists ---"
echo "[INFO] Checking if resource '$RESOURCE' exists in $REGION..."
# Replace with actual check
echo "[PASS] Resource found"

# Example check: connectivity
echo ""
echo "--- Check 2: Connectivity ---"
echo "[INFO] Testing connectivity..."
# Replace with actual check
echo "[PASS] Connectivity OK"

echo ""
echo "============================================"
echo " Diagnostics complete"
echo "============================================"
