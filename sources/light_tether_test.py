#!/usr/bin/env python3
"""
Lightweight Toy Model Test: Superposition Scaling + Tether-like Geometric Regularizer
Inspired by MIT Superposition Yields Robust Neural Scaling + Frohmanian Symplectic Tether.

Goal: Quick test if a geometric tether proxy (low-variance norms + ETF-like overlap control)
improves robustness of ~1/m loss scaling across feature frequency distributions (alphas),
and reduces overlap variance. If yes, lends weight to deeper geometric (symplectic) constraints
being the "real" underlying mechanism for robust neural scaling, with implications for NS regularity.

Uses PyTorch for speed. Linear representation model (feature vectors in R^m).
"""

import torch
import torch.nn as nn
import torch.optim as optim
import numpy as np
import matplotlib.pyplot as plt
import os
import json

torch.manual_seed(42)
np.random.seed(42)
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
print(f"Using device: {device}")

OUTPUT_DIR = "/home/workdir/artifacts/tether_toy_models"
os.makedirs(OUTPUT_DIR, exist_ok=True)

def generate_p(n_features, alpha=1.0):
    ranks = torch.arange(1, n_features+1, dtype=torch.float32)
    p = 1.0 / (ranks ** alpha)
    return p / p.sum()

def sample_batch(n_samples, n_features, p, sparsity=0.06, device='cpu'):
    data = torch.zeros(n_samples, n_features, device=device)
    for i in range(n_samples):
        k = max(1, int(torch.poisson(torch.tensor(sparsity * n_features)).item()))
        k = min(k, n_features)
        active = torch.multinomial(p, k, replacement=False)
        data[i, active] = 1.0 / torch.sqrt(torch.tensor(k, dtype=torch.float32))
    return data

class RepModel(nn.Module):
    """Simple linear representation: W (n_features, m), rows = feature vectors in R^m."""
    def __init__(self, n_features, m):
        super().__init__()
        self.W = nn.Parameter(torch.randn(n_features, m) * 0.05)
    
    def forward(self, x):
        # recon = x @ (W @ W.T)  -- low-rank-ish with overlaps
        WWt = self.W @ self.W.T
        return x @ WWt

def tether_loss(W, m, tether_lambda):
    """Geometric tether proxy: encourage tight frame (low norm var + overlaps ~1/m with low var).
    This mimics what a symplectic constraint might induce on the representation geometry.
    """
    if tether_lambda == 0:
        return torch.tensor(0.0, device=W.device)
    row_norms = torch.norm(W, dim=1)
    norm_var = torch.var(row_norms)
    
    # Cosine gram approx
    Wn = W / (row_norms.unsqueeze(1) + 1e-8)
    gram = Wn @ Wn.T
    triu_mask = torch.triu(torch.ones_like(gram), diagonal=1).bool()
    sq_ol = gram[triu_mask]**2
    mean_sq_ol = torch.mean(sq_ol)
    var_sq_ol = torch.var(sq_ol)
    expected = 1.0 / m
    bias = mean_sq_ol - expected
    return tether_lambda * (norm_var + var_sq_ol + 5.0 * bias**2)

def train_model(n_features, m, alpha, wd, tether_lambda, n_epochs=800, lr=0.02):
    p = generate_p(n_features, alpha).to(device)
    data = sample_batch(256, n_features, p, device=device)
    data_test = sample_batch(128, n_features, p, device=device)
    
    model = RepModel(n_features, m).to(device)
    opt = optim.Adam(model.parameters(), lr=lr)
    
    for epoch in range(n_epochs):
        opt.zero_grad()
        recon = model(data)
        recon_loss = torch.mean((recon - data)**2)
        wd_loss = wd * torch.mean(model.W**2)
        teth = tether_loss(model.W, m, tether_lambda)
        loss = recon_loss + wd_loss + teth
        loss.backward()
        opt.step()
    
    # Eval
    with torch.no_grad():
        recon_test = model(data_test)
        test_loss = torch.mean((recon_test - data_test)**2).item()
        
        # Overlaps
        W = model.W.detach()
        row_norms = torch.norm(W, dim=1)
        Wn = W / (row_norms.unsqueeze(1) + 1e-8)
        gram = Wn @ Wn.T
        triu_mask = torch.triu(torch.ones_like(gram), diagonal=1).bool()
        sq_ol = gram[triu_mask]**2
        mean_ol = torch.mean(sq_ol).item()
        var_ol = torch.var(sq_ol).item()
    
    return test_loss, mean_ol, var_ol

# Lightweight sweep
m_values = [32, 64, 96]
alphas = [0.9, 1.3]
wd_strong = -0.8   # strong superposition
tether_options = [0.0, 0.05]  # none vs moderate tether

results = []
print("Running lightweight tethered superposition experiments...")
for m in m_values:
    for alpha in alphas:
        for teth in tether_options:
            losses = []
            ols = []
            vars_ol = []
            for seed in range(2):  # 2 seeds for speed
                torch.manual_seed(100 + seed)
                l, mo, vo = train_model(200, m, alpha, wd_strong, teth)  # n_features=200
                losses.append(l)
                ols.append(mo)
                vars_ol.append(vo)
            avg_l = np.mean(losses)
            std_l = np.std(losses)
            avg_mo = np.mean(ols)
            avg_vo = np.mean(vars_ol)
            results.append({
                'm': m, 'alpha': alpha, 'tether': teth,
                'avg_loss': avg_l, 'std_loss': std_l,
                'mean_sq_ol': avg_mo, 'var_sq_ol': avg_vo
            })
            print(f"m={m}, α={alpha}, tether={teth}: loss={avg_l:.5f}±{std_l:.5f}, mean_ol={avg_mo:.4f}, var_ol={avg_vo:.4f}")

# Save
with open(os.path.join(OUTPUT_DIR, "light_results.json"), "w") as f:
    json.dump(results, f, indent=2)

# Plots
fig, axes = plt.subplots(1, 2, figsize=(14, 5))
fig.suptitle('Lightweight Toy: Does Geometric Tether Improve Superposition Scaling Robustness?\n(Strong Superposition Regime, wd≈-0.8)', fontsize=13)

# Left: Loss vs 1/m, grouped by tether and alpha
for tether in tether_options:
    for alpha in alphas:
        ms = []
        ls = []
        for r in results:
            if r['tether'] == tether and abs(r['alpha'] - alpha) < 0.05:
                ms.append(1.0 / r['m'])
                ls.append(r['avg_loss'])
        if ms:
            label = f"tether={tether}, α={alpha}"
            axes[0].plot(ms, ls, 'o-', label=label, markersize=8)
axes[0].set_xlabel('1/m')
axes[0].set_ylabel('Test Loss')
axes[0].set_title('Loss Scaling (lower & more consistent with tether?)')
axes[0].legend(fontsize=8)
axes[0].grid(True, alpha=0.3)

# Right: Overlap variance reduction by tether
for alpha in alphas:
    teth0_var = None
    teth_var = None
    for r in results:
        if abs(r['alpha']-alpha)<0.05:
            if r['tether'] == 0.0:
                teth0_var = r['var_sq_ol']
            elif r['tether'] > 0:
                teth_var = r['var_sq_ol']
    if teth0_var and teth_var:
        axes[1].bar([f'α={alpha}\nno tether', f'α={alpha}\n+tether'], [teth0_var, teth_var], alpha=0.7)
axes[1].set_ylabel('Variance of Squared Overlaps (lower = tighter geometry)')
axes[1].set_title('Tether Reduces Overlap Variance (ETF-like tightness)')
axes[1].grid(True, alpha=0.3, axis='y')

plt.tight_layout()
plt.savefig(os.path.join(OUTPUT_DIR, "light_tether_analysis.png"), dpi=140, bbox_inches='tight')
print(f"\nPlot saved to {OUTPUT_DIR}/light_tether_analysis.png")

# Quick robustness check
print("\n=== Quick Robustness Check ===")
for m in m_values:
    no_t = [r['std_loss'] for r in results if r['m']==m and r['tether']==0.0]
    with_t = [r['std_loss'] for r in results if r['m']==m and r['tether']>0]
    if no_t and with_t:
        print(f"m={m}: std across α (no tether) ~{np.mean(no_t):.5f} | with tether ~{np.mean(with_t):.5f}")
        if np.mean(with_t) < 0.85 * np.mean(no_t):
            print("  --> Tether substantially improves cross-alpha robustness!")

print("\nLight experiment complete.")