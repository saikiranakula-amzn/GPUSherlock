# GPU Troubleshooting Reference

## nvidia-smi Errors

### Command Not Found

Driver not installed or not in PATH.

```bash
# Check if driver module is loaded
lsmod | grep nvidia

# Install driver (Ubuntu)
sudo apt-get install -y nvidia-driver-535
```

### No Devices Found

```
No devices were found
```

- GPU not attached to instance
- Driver/hardware mismatch
- Check `lspci | grep -i nvidia`

## CUDA Errors

### Out of Memory

```
RuntimeError: CUDA out of memory
```

Fixes:
- Reduce batch size
- Enable gradient checkpointing
- Use mixed precision (fp16/bf16)
- Set `PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True`

### Version Mismatch

```
CUDA driver version is insufficient for CUDA runtime version
```

- Update NVIDIA driver to match CUDA toolkit version
- Check compatibility: `nvidia-smi` shows driver CUDA vs `nvcc --version` shows toolkit CUDA

## NCCL Errors

### Timeout

```
NCCL WARN Timeout on NCCL operation
```

- Check EFA security group has self-referencing inbound/outbound rules
- Verify `fi_info -p efa` shows EFA devices
- Set `NCCL_DEBUG=INFO` for detailed logs

## Xid Errors

Check `dmesg | grep -i xid` for hardware-level GPU errors.

| Xid | Meaning | Action |
|-----|---------|--------|
| 31  | GPU memory page fault | Check for memory corruption, restart job |
| 48  | Double-bit ECC error | Replace GPU / node |
| 79  | GPU fallen off bus | Hardware failure, replace node |
