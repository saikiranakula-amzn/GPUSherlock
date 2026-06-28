#!/usr/bin/env bash
set -euo pipefail

# GPU diagnostics script
# Usage: ./diagnose-gpu.sh [--host <HOST>] [--json]
# If --host is omitted or "localhost", runs checks locally.
# Otherwise, runs checks over SSH on the remote host.

HOST="localhost"
JSON=false

while [[ $# -gt 0 ]]; do
  case $1 in
    --host) HOST="$2"; shift 2 ;;
    --json) JSON=true; shift ;;
    *)      echo "Unknown option: $1"; exit 1 ;;
  esac
done

run_cmd() {
  if [[ "$HOST" == "localhost" ]]; then
    eval "$1" 2>/dev/null
  else
    ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no "$HOST" "$1" 2>/dev/null
  fi
}

PASS=0; FAIL=0; WARN=0

check() {
  local name="$1" cmd="$2" pass_pattern="$3"
  echo ""
  echo "--- $name ---"
  local output
  if output=$(run_cmd "$cmd" 2>&1); then
    if echo "$output" | grep -qiE "$pass_pattern"; then
      echo "[PASS] $name"
      ((PASS++))
    else
      echo "[WARN] $name — unexpected output"
      echo "       $output" | head -3
      ((WARN++))
    fi
  else
    echo "[FAIL] $name"
    ((FAIL++))
  fi
}

echo "============================================"
echo " GPU Diagnostics: $HOST"
echo "============================================"

# Check 1: nvidia-smi
echo ""
echo "--- Check 1: nvidia-smi ---"
if SMI_OUT=$(run_cmd "nvidia-smi --query-gpu=name,driver_version,memory.total,memory.used,utilization.gpu --format=csv,noheader" 2>&1); then
  echo "[PASS] nvidia-smi available"
  echo "$SMI_OUT" | while IFS=',' read -r name driver mem_total mem_used util; do
    echo "       GPU: $name | Driver: $driver | Mem: $mem_used /$mem_total | Util: $util"
  done
  ((PASS++))
else
  echo "[FAIL] nvidia-smi not available — driver may not be installed"
  ((FAIL++))
fi

# Check 2: CUDA toolkit
echo ""
echo "--- Check 2: CUDA Toolkit ---"
if NVCC_OUT=$(run_cmd "nvcc --version 2>/dev/null | grep 'release'" 2>&1); then
  echo "[PASS] CUDA toolkit found"
  echo "       $NVCC_OUT"
  ((PASS++))
else
  echo "[WARN] nvcc not found — CUDA toolkit may not be installed (runtime-only is OK)"
  ((WARN++))
fi

# Check 3: GPU memory pressure
echo ""
echo "--- Check 3: GPU Memory Pressure ---"
if MEM_OUT=$(run_cmd "nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader,nounits" 2>&1); then
  while IFS=',' read -r used total; do
    used=$(echo "$used" | tr -d ' ')
    total=$(echo "$total" | tr -d ' ')
    if [[ "$total" -gt 0 ]]; then
      pct=$((used * 100 / total))
      if [[ "$pct" -gt 95 ]]; then
        echo "[FAIL] GPU memory critically high: ${pct}% (${used}/${total} MiB)"
        ((FAIL++))
      elif [[ "$pct" -gt 80 ]]; then
        echo "[WARN] GPU memory high: ${pct}% (${used}/${total} MiB)"
        ((WARN++))
      else
        echo "[PASS] GPU memory OK: ${pct}% (${used}/${total} MiB)"
        ((PASS++))
      fi
    fi
  done <<< "$MEM_OUT"
else
  echo "[FAIL] Could not query GPU memory"
  ((FAIL++))
fi

# Check 4: GPU errors (Xid)
echo ""
echo "--- Check 4: GPU Errors (Xid) ---"
if XID_OUT=$(run_cmd "dmesg 2>/dev/null | grep -i 'xid' | tail -5" 2>&1); then
  if [[ -n "$XID_OUT" ]]; then
    echo "[WARN] Xid errors found in dmesg:"
    echo "$XID_OUT" | while read -r line; do echo "       $line"; done
    ((WARN++))
  else
    echo "[PASS] No Xid errors in dmesg"
    ((PASS++))
  fi
else
  echo "[INFO] Could not read dmesg (may need root)"
  ((PASS++))
fi

# Check 5: EFA
echo ""
echo "--- Check 5: EFA Devices ---"
if EFA_OUT=$(run_cmd "fi_info -p efa 2>/dev/null | head -3" 2>&1); then
  if [[ -n "$EFA_OUT" ]]; then
    echo "[PASS] EFA devices detected"
    ((PASS++))
  else
    echo "[INFO] No EFA devices (not required for single-node)"
  fi
else
  echo "[INFO] fi_info not available — EFA not installed (OK for single-node)"
fi

# Check 6: NCCL
echo ""
echo "--- Check 6: NCCL ---"
if NCCL_OUT=$(run_cmd "python3 -c 'import torch; print(torch.cuda.nccl.version())' 2>/dev/null" 2>&1); then
  echo "[PASS] NCCL version: $NCCL_OUT"
  ((PASS++))
else
  echo "[INFO] NCCL not detected via PyTorch (OK for single-GPU)"
fi

# Summary
echo ""
echo "============================================"
echo " Summary: $PASS passed, $FAIL failed, $WARN warnings"
echo "============================================"

exit "$FAIL"
