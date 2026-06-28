#!/usr/bin/env python3
"""Quick PyTorch GPU smoke test — verifies CUDA works and runs a small training loop."""

import time
import torch
import torch.nn as nn

def main():
    # Check GPU
    if not torch.cuda.is_available():
        print("ERROR: No CUDA GPU available")
        return 1

    device = torch.device("cuda")
    props = torch.cuda.get_device_properties(0)
    print(f"GPU: {props.name} | {props.total_mem / 1e9:.1f} GB | CUDA {torch.version.cuda}")

    # Small model: 3-layer MLP
    model = nn.Sequential(
        nn.Linear(1024, 2048),
        nn.ReLU(),
        nn.Linear(2048, 2048),
        nn.ReLU(),
        nn.Linear(2048, 10),
    ).to(device)

    optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
    loss_fn = nn.CrossEntropyLoss()

    # Fake dataset: random tensors
    batch_size = 256
    x = torch.randn(batch_size, 1024, device=device)
    y = torch.randint(0, 10, (batch_size,), device=device)

    # Train 100 steps
    print("Training 100 steps...")
    start = time.time()
    for step in range(100):
        logits = model(x)
        loss = loss_fn(logits, y)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()

    torch.cuda.synchronize()
    elapsed = time.time() - start

    mem_used = torch.cuda.max_memory_allocated() / 1e6
    print(f"Done: loss={loss.item():.4f} | {elapsed:.2f}s | peak GPU mem: {mem_used:.0f} MB")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
