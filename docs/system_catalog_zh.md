# 系统目录与实验角色

本文档只说明系统类别和用途。每个系统仍然保持“一个系统一个文件”，具体动力学见 `src/systems/system_*.m`。

## 运行层级

- `quick`：快速回归，覆盖平衡点、周期轨道、混沌 UPO、慢流形、NHIM。
- `rich`：代表性主实验，包含更多结构类型和边界例。
- `complete`：完整实验集合，采样更密、图像更细，运行时间明显更长。
- `supplement`：运行补充实验，包括数据量、训练噪声、反馈测量噪声、控制饱和和字典消融。

## 结构类别

| 类别 | 例子 | 理论作用 |
| --- | --- | --- |
| 平衡点 | `equilibrium_unstable`, `equilibrium_stable`, `saddle_equilibrium` | 0 维不变结构，是局部可参数化理论的最小例子。 |
| 周期轨道 | `unstable_hopf`, `van_der_pol`, `rayleigh`, `stable_limit_cycle` | 周期结构通过 Poincare chart 转成横向离散结构。 |
| 受迫周期响应 | `forced_duffing`, `forced_pendulum` | stroboscopic chart 下的周期响应结构。 |
| 混沌 UPO | `rossler_upo`, `lorenz_upo`, `halvorsen_upo` | 从开环混沌系统中发现并稳定局部周期结构。 |
| 准周期环面 | `quasiperiodic_torus`, `quasiperiodic_torus_weak`, `torus_challenge` | 局部横向 chart 验证环面附近稳定化。 |
| 慢流形 | `slow_manifold_parabola`, `slow_manifold_sine`, `slow_manifold_3d` | 快慢系统中可局部参数化的不变流形。 |
| 中心流形 | `center_manifold_cubic` | 中心方向内部运动较慢、横向方向快速收敛的局部结构。 |
| 一般不变流形 | `invariant_plane_3d`, `invariant_sphere`, `invariant_cylinder_surface` | 覆盖平面、球面、圆柱面等非周期结构。 |
| NHIM | `nhim_circle`, `nhim_cylinder` | 正规双曲不变结构的横向稳定化示例。 |
| 边界/挑战 | `saddle_boundary`, `stable_manifold_line`, `fold_slow_manifold_challenge`, `underactuated_surface_challenge`, `invariant_curve_map`, `invariant_curve_challenge` | 用于展示理论条件的边界、保守性或失败情况。 |

## 结果表中的字段

- `experimentRole`：系统在实验中的角色，例如理论正例、稳定结构保护、挑战例。
- `theoryFit`：是否贴合局部可参数化不变结构假设。
- `expectedOutcome`：设计时预期成功或作为诊断失败例。
- `theoryPass`：Schur、公共 Lyapunov 和小增益条件是否同时通过。
- `onStructureControlMax` / `onStructureControlRms`：在结构样本上的反馈输入是否接近 0，用来检查闭环是否破坏结构。
- `failureReason`：当闭环失败或理论不过时的粗分类。

## 图像判读

正例通常应满足：结构曲线清楚，开环轨迹偏离或不明显收敛，闭环黑色轨迹贴近结构，`_convergence.png` 中横向误差下降，`_certificate.png` 中理论证书通过且 `u on M` 接近 0。

挑战例和失败例同样重要。若闭环仿真成功但 `theoryPass=0`，它说明当前证书保守或局部模型不够强；若闭环失败，它说明理论假设、chart、字典、输入通道或局部区域需要重新检查。

## supplement 输出

运行 `supplement` 后，表格位于 `output/supplement/tables/`：

- `dictionary_ablation.csv`
- `control_saturation.csv`
- `feedback_measurement_noise.csv`
- `data_sensitivity.csv`
- `training_noise.csv`

对应图像位于 `output/supplement/figures/supplement/`。这些图用于支持“不是单次调参成功”的数值证据链。

## complete 结果说明

完整结果分析已经按 11 类拆分到以下文件：

- `results_overview_zh.md`
- `results_equilibria_zh.md`
- `results_limit_cycles_zh.md`
- `results_forced_periodic_responses_zh.md`
- `results_chaotic_upo_zh.md`
- `results_quasiperiodic_tori_zh.md`
- `results_slow_manifolds_zh.md`
- `results_center_manifolds_zh.md`
- `results_nhim_zh.md`
- `results_basin_boundaries_zh.md`
- `results_invariant_manifolds_zh.md`
- `results_discrete_invariant_sets_zh.md`
- `results_supplement_zh.md`
