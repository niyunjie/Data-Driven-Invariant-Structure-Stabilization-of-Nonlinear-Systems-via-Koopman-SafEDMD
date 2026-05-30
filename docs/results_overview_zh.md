# 结果总览说明

本文档基于 `output/complete/results_summary.csv`，并参考 `rich` 的一致性结果。当前完整实验包含 37 个系统，分为 11 类不变结构。整体目标不是让所有系统都成功，而是区分三种证据：

- 理论正例：局部可参数化不变结构，闭环稳定，理论证书通过。
- 非侵入稳定例：开环已经稳定，闭环不破坏结构，并保持或改善局部吸引。
- 挑战/失败例：仿真可能成功但证书不过，或仿真失败，用来说明理论条件的边界。

## 总体结论

`complete` 中所有非 challenge 系统均没有失败标记。典型正例包括不稳定平衡点、Hopf/椭圆不稳定周期轨道、Rossler UPO、慢流形、NHIM、盆边界、不变平面/球面/圆柱面和离散不变曲线。它们共同说明：只要结构局部可参数化、横向 chart 有效、SafEDMD 残差可控，闭环可以稳定横向误差 `zeta`。

挑战例保留了有价值的负面信息。`lorenz_upo`、`halvorsen_upo`、`underactuated_surface_challenge` 属于失败诊断；`rossler_upo_c8`、`fold_slow_manifold_challenge` 属于仿真成功但理论证书未通过。这些例子说明理论条件不是装饰性检查，而是真正筛选局部模型、输入通道和残差大小。

## 11 类文件

- [平衡点](results_equilibria_zh.md)
- [周期轨道](results_limit_cycles_zh.md)
- [受迫周期响应](results_forced_periodic_responses_zh.md)
- [混沌 UPO](results_chaotic_upo_zh.md)
- [准周期环面](results_quasiperiodic_tori_zh.md)
- [慢流形](results_slow_manifolds_zh.md)
- [中心流形](results_center_manifolds_zh.md)
- [NHIM](results_nhim_zh.md)
- [盆边界](results_basin_boundaries_zh.md)
- [一般不变流形](results_invariant_manifolds_zh.md)
- [离散不变集](results_discrete_invariant_sets_zh.md)
- [supplement 补充实验](results_supplement_zh.md)

## 读表建议

优先看 `theoryPass`、`closedSuccess`、`failureReason` 三列。`theoryPass=1` 且 `closedSuccess=1` 是理论与仿真一致成功；`theoryPass=0` 且 `closedSuccess=1` 是仿真有效但当前证书不够；`closedSuccess` 很低则是失败或局部 chart/输入结构不合适。

`onStructureControlMax` 和 `onStructureControlRms` 当前均用于检查闭环在结构上是否非侵入。成功正例中这些值为 0，表示 `zeta=0` 时反馈不破坏原不变结构。

## 通用图怎么看

每个系统通常有七张图。先看 `_phase.png` 获得直观印象，再看 `_convergence.png` 判断横向误差 `||zeta_k||` 是否收缩；后者才是最直接对应理论稳定性的图。`_control.png` 用来检查控制量是否随误差下降而减小，`_radius_sweep.png` 用来判断局部吸引域大小。

如果某个结果看起来矛盾，优先看 `_certificate.png` 和汇总表中的 `theoryPass/failureReason`。`_dictionary.png` 用于解释为什么某些低 RMSE 字典没有被选中：本文关心的是闭环稳定证书，而不只是一步预测误差。每一类结果文档中都有对应的“图怎么看”小节，解释该类结构里的 `zeta` 和相图该如何理解。
