# Invariant-Structure Stability Experiments

The plotting and experiment organization follow the earlier `cycle` project,
but the theory-facing variables are invariant-structure variables:

- invariant structure `A`
- internal coordinate/chart
- transverse coordinate `zeta`
- structure-map step
- Koopman-SafEDMD transverse model
- proportional residual certificate
- feedback `v = K Phi(zeta)`

## Run

```matlab
cd
summaries = quick;
```

Representative rich run:

```matlab
summaries = rich;
```

Complete run:

```matlab
summaries = complete;
```

Supplement entry:

```matlab
summaries = supplement;
```

`supplement` writes robustness and ablation tables under `output/supplement/tables/`
and matching figures under `output/supplement/figures/supplement/`.

## Output

Results are written under:

```text
output/<mode>/
```

Each system generates:

- `_original.png`
- `_phase.png`
- `_convergence.png`
- `_control.png`
- `_radius_sweep.png`
- `_dictionary.png`
- `_certificate.png`

Only `.png`, `.csv`, and `.mat` files are generated. MATLAB `.fig` files are
not saved.

## Current Quick Systems

- `equilibrium_unstable`
- `unstable_hopf`
- `van_der_pol`
- `rossler_upo`
- `slow_manifold_parabola`
- `nhim_circle`

`rossler_upo` is now a UPO structure, not the whole Rössler attractor.
