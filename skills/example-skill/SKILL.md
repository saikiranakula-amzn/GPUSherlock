---
name: example-skill
description: >
  Diagnoses and resolves example issues. Use when the user reports errors,
  failures, or needs troubleshooting help. Covers common failure patterns
  and provides step-by-step remediation.
metadata:
  author: Your Name
  version: 1.0.0
  category: troubleshooting
  tags: [example, diagnostics, troubleshooting]
---

# Example Skill

Diagnose and fix common issues using a structured workflow.

---

## Step 1: Collect Information

Ask the user for:

- **Resource name or ID**
- **Region** (e.g., `us-east-1`)
- **Error message** — exact text from console or CLI
- **What they were doing** when the error occurred

## Step 2: Run Diagnostics

```bash
bash scripts/diagnose.sh --resource <RESOURCE_NAME> --region <REGION>
```

### Read the Output

| Tag      | Meaning                        | Action              |
| -------- | ------------------------------ | ------------------- |
| `[PASS]` | Check passed                   | None                |
| `[FAIL]` | Problem found — blocks action  | Fix before proceed  |
| `[WARN]` | Advisory — may cause issues    | Review              |
| `[INFO]` | Informational                  | None                |

## Step 3: Match Error to Fix

| Error Message             | Root Cause          | Fix                          |
| ------------------------- | ------------------- | ---------------------------- |
| `Connection refused`      | Service not running | Restart the service          |
| `Permission denied`       | Missing IAM policy  | Attach required policy       |
| `Timeout`                 | Network issue       | Check security groups / VPC  |

## Step 4: Verify the Fix

Re-run diagnostics to confirm the issue is resolved:

```bash
bash scripts/diagnose.sh --resource <RESOURCE_NAME> --region <REGION>
```

All checks should show `[PASS]`.

---

## Skill Delegation

| Need                    | Use                    |
| ----------------------- | ---------------------- |
| Deeper network analysis | `network-debug` skill  |
| Log collection          | `log-collector` skill  |

## References

- `references/troubleshooting.md` — common error catalog with fixes
