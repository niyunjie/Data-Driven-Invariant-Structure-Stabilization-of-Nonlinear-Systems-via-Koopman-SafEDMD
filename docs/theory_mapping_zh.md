# 理论到代码的对应

| 理论符号 | 代码对象 |
| --- | --- |
| 不变结构 `A` | `sys.structureTrajectory` / `sys.chart` |
| 内部坐标 `theta` | chart 隐含的结构相位、截面返回或采样流 |
| 横向坐标 `zeta` | `sys.chart.fromState(x)` |
| 结构步进 | `structure_step(sys,zeta,v,cfg,...)` |
| Koopman observable `Phi(zeta)` | `lift_data(dict,zeta)` |
| SafEDMD 模型 | `fit_structure_safedmd.m` |
| 比例误差证书 | `estimate_structure_certificate.m` |
| 反馈 `u=K(theta)zeta` | lifted 形式 `v=K Phi(zeta)` |
| Schur/Lyapunov/小增益诊断 | `check_structure_theory.m` |
| 闭环不破坏结构 | `estimate_on_structure_control.m` 中的 `onStructureControlMax` / `onStructureControlRms` |

对于周期轨道和 UPO，Poincare 截面是当前实现中使用的 chart；这仍然是当前不变结构理论的特例，而不是退回旧理论。
