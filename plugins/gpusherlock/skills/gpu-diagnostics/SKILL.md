---
name: gpu-diagnostics
description: >
  Diagnoses GPU issues on compute nodes including driver mismatches, CUDA errors,
  memory problems, EFA/NCCL failures, and performance degradation. Use when users
  report GPU errors, training failures, nvidia-smi issues, CUDA out of memory,
  NCCL timeouts, or slow GPU utilization.
metadata:
  version: "0.1.0"
  category: diagnostics
  tags: [gpu, nvidia, cuda, nccl, efa, troubleshooting]
---

# GPU Diagnostics

Diagnose and resolve GPU-related issues on compute nodes.

## Step 1: Collect Information

Ask the user for:

- **Node or host identifier** (hostname, IP, or instance ID)
- **Error message** — exact text from logs or terminal
- **What was running** — training job, inference, idle

## Step 2: Run Diagnostics

```bash
bash scripts/diagnose-gpu.sh --host <HOST>
```

### Read the Output

| Tag      | Meaning                       | Action             |
| -------- | ----------------------------- | ------------------ |
| `[PASS]` | Check passed                  | None               |
| `[FAIL]` | Problem found                 | Fix before proceed |
| `[WARN]` | Advisory — may cause issues   | Review             |
| `[INFO]` | Informational                 | None               |

## Step 3: Match Error to Fix

| Error / Symptom                        | Root Cause                  | Fix                                      |
| -------------------------------------- | --------------------------- | ---------------------------------------- |
| `nvidia-smi` not found                 | Driver not installed        | Install NVIDIA driver                    |
| `CUDA out of memory`                   | GPU memory exhaustion       | Reduce batch size or enable gradient checkpointing |
| `NCCL timeout`                         | Network/EFA misconfiguration| Check security group self-referencing rules |
| GPU utilization < 30%                  | Data loading bottleneck     | Increase DataLoader workers, use prefetch |
| `Xid error` in dmesg                   | Hardware fault              | Replace node or contact support          |

## Step 4: Verify

Re-run diagnostics to confirm resolution:

```bash
bash scripts/diagnose-gpu.sh --host <HOST>
```

## Defaults

- Timeout for remote commands: 30 seconds
- Output format: text (use `--json` for structured output)

## Error Handling

- If the node is unreachable, report the connectivity error and suggest checking SSH or agent status
- If `nvidia-smi` is not available, skip GPU-specific checks and report driver installation needed
- If credentials are invalid, surface the auth error clearly — do not proceed with partial results

## References

- `references/troubleshooting.md` — common GPU error catalog with fixes
