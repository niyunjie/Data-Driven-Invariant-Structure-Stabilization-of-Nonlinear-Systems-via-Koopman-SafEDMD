# 受迫周期响应结果说明

受迫系统通过 stroboscopic map 表示固定相位下的周期响应。这里的不变结构不是自治系统中的闭合曲线，而是扩展相位空间中的周期响应。

## 系统与结果

| 系统 | 角色 | 理论通过 | 开环成功 | 闭环成功 | 结论 |
| --- | --- | --- | --- | --- | --- |
| `forced_duffing` | 非侵入稳定例 | 是 | 1 | 1 | 稳定周期响应被保持。 |
| `forced_duffing_hard` | 挑战例 | 是 | 1 | 1 | 强非线性下仍通过证书。 |
| `forced_pendulum` | 非侵入稳定例 | 是 | 1 | 1 | 受迫摆响应稳定且非侵入。 |

## 理论含义

这类系统说明理论不局限于自治周期轨道。只要能定义合适的结构步进，即固定 forcing phase 的 stroboscopic map，就可以对横向误差做 SafEDMD 学习和闭环证书检查。

## 图怎么看

受迫周期响应的图不要按自治极限环来理解。这里的结构步进是固定外部激励相位后的 stroboscopic map，所以 `_phase.png` 中的闭环成功表示“每个激励周期采样时回到目标响应附近”，而不是要求连续时间轨迹在二维相图里像自治系统那样形成独立闭合轨道。`_original.png` 用来确认目标受迫响应和投影形状；如果投影看起来有重叠或不闭合，通常是因为隐藏了 forcing phase。

`_convergence.png` 中的 `||zeta_k||` 是逐周期采样误差，黑线下降或维持在极小值表示受迫响应被保持。`_control.png` 用来检查反馈是否只在偏离目标响应时起作用。`_radius_sweep.png` 说明不同初始扰动下 stroboscopic 闭环的局部吸引范围。`_certificate.png` 重点看 `theoryPass` 对应的小增益裕度和 `u on M`：后者接近 0 表示控制没有改变目标受迫响应本身。

以 `forced_duffing_phase.png` 为例，图里看到的是状态变量投影，不包含外部 forcing phase。蓝色结构表示固定激励相位下重复出现的周期响应投影；橙色和黑色轨迹可能在投影里重合或交叉，这不一定是错误，因为真实结构在扩展相位空间中。判断时应回到 `forced_duffing_convergence.png`：每个横坐标步数表示一个 forcing 周期后的采样，黑线保持很小表示 stroboscopic 响应被稳定保留。

## 使用建议

正文可把 `forced_duffing` 或 `forced_pendulum` 作为“非自治/受迫系统也适用”的证据。`forced_duffing_hard` 可作为较强非线性但仍成功的挑战型正例。
