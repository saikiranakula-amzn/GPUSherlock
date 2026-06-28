# GPUSherlock

GPU diagnostics and troubleshooting plugin for AI coding agents. Remotely diagnoses GPU health on compute nodes, covering driver status, CUDA toolkit, memory pressure, hardware errors (Xid), EFA networking, and NCCL multi-GPU communication.

## Agent Skills

| # | Skill | Description | Documentation |
|---|-------|-------------|---------------|
| 1 | `gpu-diagnostics` | Diagnose GPU issues including driver mismatches, CUDA errors, memory pressure, EFA/NCCL failures, and Xid hardware faults | [SKILL.md](skills/gpu-diagnostics/SKILL.md) |

## What It Checks

| Check | What | Pass Criteria |
|-------|------|---------------|
| nvidia-smi | Driver installed, GPU visible | Command succeeds, returns GPU info |
| CUDA Toolkit | `nvcc` available | `nvcc --version` returns release info |
| GPU Memory | Memory utilization per GPU | < 80% usage |
| Xid Errors | Hardware faults via `dmesg` | No Xid entries |
| EFA Devices | Elastic Fabric Adapter presence | `fi_info -p efa` returns devices |
| NCCL | Multi-GPU comms via PyTorch | `torch.cuda.nccl.version()` succeeds |

## Usage

Run diagnostics against a remote host:

```bash
bash skills/gpu-diagnostics/scripts/diagnose-gpu.sh --host <user@hostname>
```

For SSH with a specific key, the script uses the system's default SSH config. To pass a custom key, use SSH directly or configure `~/.ssh/config`:

```ssh-config
Host my-gpu-node
    HostName ec2-xx-xx-xx-xx.us-west-2.compute.amazonaws.com
    User ec2-user
    IdentityFile ~/.ssh/my-key.pem
```

Then run:

```bash
bash skills/gpu-diagnostics/scripts/diagnose-gpu.sh --host my-gpu-node
```

Use `--json` for structured output.

### Output Tags

| Tag | Meaning | Action |
|-----|---------|--------|
| `[PASS]` | Check passed | None |
| `[FAIL]` | Problem found | Fix before proceeding |
| `[WARN]` | Advisory | Review |
| `[INFO]` | Informational | None |

## Common Fixes

| Symptom | Root Cause | Fix |
|---------|-----------|-----|
| `nvidia-smi` not found | Driver not installed | Install NVIDIA driver |
| `CUDA out of memory` | GPU memory exhaustion | Reduce batch size, enable gradient checkpointing, use mixed precision |
| `NCCL timeout` | EFA/network misconfiguration | Check security group self-referencing rules |
| GPU utilization < 30% | Data loading bottleneck | Increase DataLoader workers, use prefetch |
| Xid 48/79 in dmesg | Hardware fault | Replace node |

See [references/troubleshooting.md](skills/gpu-diagnostics/references/troubleshooting.md) for the full error catalog.

## Installation

### Install Skills with `npx skills`

```bash
# Claude Code
npx skills add https://github.com/<org>/GPUSherlock/tree/main/plugins/gpusherlock/skills --all --agent claude-code --copy

# Cursor
npx skills add https://github.com/<org>/GPUSherlock/tree/main/plugins/gpusherlock/skills --all --agent cursor --copy

# Kiro
npx skills add https://github.com/<org>/GPUSherlock/tree/main/plugins/gpusherlock/skills --all --agent kiro-cli --copy
```

## License

Apache-2.0
