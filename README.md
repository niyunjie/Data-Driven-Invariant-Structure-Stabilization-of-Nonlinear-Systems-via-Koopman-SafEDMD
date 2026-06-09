# Invariant-Structure Chart-Atlas Experiments

This MATLAB project is the main implementation of the new invariant-structure
chart theory. The old fixed-chart theory code has been removed from this
workspace. The remaining code treats known invariant structures as independent
candidate charts and evaluates stabilization, model fit, certificates, and
simulation outcomes.

## Entrypoints

Use the four public entrypoints from the project root:

```matlab
quick
complete
supplement
massive
```

For targeted internal modes:

```matlab
run_theory("core")
run_theory("geometry")
run_theory("multichart")
run_theory("maps")
run_theory("chaotic_upo")
run_theory("stress")
```

## Code Layout

```text
config/
  default_config.m
  theory_config.m

experiments/
  run_chart_experiment.m
  run_suite.m
  run_supplement_suite.m

src/theory/
  build_dictionary.m
  chart_diagnostics.m
  check_certificate.m
  design_controller.m
  fit_transverse_model.m
  sample_dataset.m
  simulate_ensemble.m
  systems/
  theta/
  plotting/

src/utils/
  shared numerical helpers
```

## Current System Families

The system catalog covers multiple invariant-structure types:

- multiple equilibria and saddle equilibria
- invariant circles and periodic-orbit charts
- quasiperiodic tori and multiple tori
- slow surfaces, folded surfaces, NHIM cylinders, and basin boundaries
- discrete maps and invariant curves
- Rossler/Lorenz chaotic UPO surrogate charts, including Lorenz strict and
  u0-extended wing target-line charts
- empirical-cloud and underactuated surface stress cases

Lorenz is represented in two current chart variants:

- `lorenz_upo_surrogate`: strict positive/negative wing target-line charts
  extracted from the full Lorenz flow, with no nominal `u0` correction.
- `lorenz_upo_surrogate_u0`: the same Lorenz wing target-line construction
  with a nominal `u0` correction, so the open-loop comparison is `Lorenz + u0`
  and the closed-loop comparison is `Lorenz + u0 + Kzeta`.

## Outputs

Each mode writes under:

```text
output/<mode>/
```

Primary files:

```text
results_summary.csv
tables/results_summary.csv
figures/summary_success.png
figures/summary_success_by_category.png
figures/summary_certificate_margin.png
figures/summary_dashboard.png
figures/multi_chart_ranking.png
tables/multi_chart_ranking.csv
```

Per-chart figures are grouped by structure type and system:

```text
figures/<structure_type>/<system>/<system>_<structure>_original.png
figures/<structure_type>/<system>/<system>_<structure>_phase.png
figures/<structure_type>/<system>/<system>_<structure>_structure.png
figures/<structure_type>/<system>/<system>_<structure>_convergence.png
figures/<structure_type>/<system>/<system>_<structure>_certificate.png
figures/<structure_type>/<system>/<system>_<structure>_control.png
figures/<structure_type>/<system>/<system>_<structure>_theta_fields.png
```

## Tests

Compact checks:

```matlab
run_smoke_tests
run_regression_tests
run_stress_smoke_tests
```

These use reduced grids and disabled plots where appropriate.
