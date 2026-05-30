# 混沌 UPO 结果说明

混沌 UPO 是嵌入混沌吸引子中的不稳定周期结构。实验先从截面返回中发现局部周期点，再在该局部结构附近学习 Koopman-SafEDMD 横向模型。

## 系统与结果

| 系统 | 角色 | 理论通过 | 开环成功 | 闭环成功 | 结论 |
| --- | --- | --- | --- | --- | --- |
| `rossler_upo` | 理论正例 | 是 | 0 | 1 | 混沌 UPO 被成功稳定。 |
| `rossler_upo_c8` | 挑战例 | 否 | 0.958 | 1 | 仿真成功但证书不过。 |
| `lorenz_upo` | 挑战例 | 否 | 0 | 0 | 局部 return 不足以稳定。 |
| `halvorsen_upo` | 挑战例 | 否 | 0 | 0 | 公共 Lyapunov 证书失败且仿真失败。 |

## 理论含义

`rossler_upo` 是核心正例：开环不收敛，闭环成功，理论证书通过。`rossler_upo_c8` 表明仿真可以成功但小增益证书仍可能保守或残差过大。`lorenz_upo` 和 `halvorsen_upo` 是必要的失败例，说明混沌系统中的局部 Poincare chart 并不总是足够规则或足够可控。

## 图怎么看

混沌 UPO 的图最容易误读。目标不是稳定整个混沌吸引子，而是稳定嵌在吸引子里的某一条不稳定周期轨道。`_original.png` 展示被选中的 UPO 或其局部投影；如果背景看起来像混沌云，也不要把整团吸引子当成目标结构。`_phase.png` 中应看黑色闭环轨迹是否贴近蓝色 UPO，橙色开环通常会很快离开该周期结构并回到混沌运动。

`_convergence.png` 的横轴对应 Poincare/section return 步数，`||zeta_k||` 是截面上的横向误差。`rossler_upo` 中黑线快速下降是理论正例；`lorenz_upo` 和 `halvorsen_upo` 若黑线不下降或下降不稳定，就说明局部 return、字典或控制通道不足。`_dictionary.png` 尤其重要，因为混沌 UPO 上预测误差很容易被局部数据误导。`_certificate.png` 如果显示小增益失败，即使 `_phase.png` 某些轨迹看起来成功，也只能说是经验成功，不能作为定理支持。

以 `rossler_upo_original.png` 为例，背景细线或云状轨迹表示开环混沌吸引子的一段运动，蓝色粗线才是从其中挑出的目标 UPO。读图时不要把整团混沌吸引子当成要稳定的集合。`rossler_upo_phase.png` 中如果黑线绕着蓝色 UPO 走，而橙色线离开蓝色 UPO 进入混沌背景，就说明反馈把局部不稳定周期结构稳定住了。

## 使用建议

正文建议放 `rossler_upo_original.png` 和 `rossler_upo_phase.png`。失败例不要删除，它们可用于说明理论条件的实际筛选作用。
