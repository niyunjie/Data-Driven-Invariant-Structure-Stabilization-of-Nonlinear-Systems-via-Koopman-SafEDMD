# supplement 补充实验说明

本文档基于 `output/supplement/tables/` 中的结果。补充实验选取四个代表系统：

- `unstable_hopf`：开环不稳定周期轨道。
- `van_der_pol`：开环已稳定周期轨道，非侵入检查。
- `rossler_upo`：混沌吸引子中的 UPO 正例。
- `nhim_circle`：NHIM 正例。

这四个系统覆盖了周期轨道、开环稳定结构、混沌 UPO 和 NHIM。它们不是追求数量，而是用来检查主结论是否对数据量、噪声、饱和和字典选择稳健。

## 补充图怎么看

supplement 图不是展示某一个系统的一次轨迹，而是展示“改变实验条件后结论是否还稳”。`data_sensitivity_*.png` 横向比较训练样本数，主要看样本变少时 `closedSuccess` 和 `theoryPass` 是否掉下去。`training_noise_*.png` 看建模数据带噪声时证书是否仍通过；验证误差上升是正常的，关键是小增益裕度是否仍为正、闭环是否仍成功。

`feedback_noise_*.png` 和训练噪声不同，它模拟控制器实际读到的 `zeta` 被污染，因此更直接冲击闭环。读这类图时不要要求所有噪声下都 100% 成功，重点是找出从哪个噪声量级开始局部理论假设被破坏。`control_saturation_*.png` 看输入幅值限制：若小 `vClip` 下成功率低，说明控制能力不足；若饱和率很低但成功率高，说明成功不是靠长期打满控制。`dictionary_ablation_*.png` 用来证明字典选择不能只看 RMSE，必须同时看闭环成功率、`rho(A_K)` 和小增益证书。

## 基准结果

`supplement_base_summary.csv` 中四个系统全部满足：

- `theoryPass = 1`
- `closedSuccess = 1`
- `radiusClosedSuccess = 1`
- `failureReason = none`

其中 `unstable_hopf` 和 `rossler_upo` 的开环成功率为 0，闭环成功率为 1，说明闭环确实改变了横向稳定性。`van_der_pol` 和 `nhim_circle` 开环已稳定，闭环仍保持成功，说明反馈没有破坏原不变结构。

## 数据量敏感性

`data_sensitivity.csv` 扫描了每个控制输入下训练样本数 `40, 80, 160`。

四个系统在所有数据量下均保持：

- `closedSuccess = 1`
- `theoryPass = 1`

这说明当前局部结构模型不是依赖极大数据量才成立。特别是 `rossler_upo` 在较少数据下仍通过，说明局部 Poincare return 附近的可解释 Koopman-SafEDMD 模型足够稳定。

## 训练噪声

`training_noise.csv` 扫描了训练数据噪声 `0, 0.02, 0.05, 0.10`。

四个系统在所有训练噪声水平下均保持：

- `closedSuccess = 1`
- `theoryPass = 1`

验证误差会随噪声上升而增大，尤其是 `nhim_circle` 从接近 `1e-8` 上升到 `1e-3` 量级，但理论裕度仍为正。这说明当前证书对训练数据扰动有一定鲁棒性。

## 反馈测量噪声

`feedback_measurement_noise.csv` 扫描闭环反馈中测得的 `zeta` 噪声。

结果显示不同结构敏感性不同：

- `van_der_pol` 最稳健，噪声到 `0.15` 时仍 `closedSuccess = 1`。
- `nhim_circle` 在 `0.15` 时下降到约 `0.893`，但仍较稳健。
- `rossler_upo` 在中高噪声下下降，`0.10` 时约 `0.643`。
- `unstable_hopf` 对反馈测量噪声最敏感，`0.15` 时约 `0.321`。

这符合理论预期：闭环稳定性是局部结论，反馈看到的横向坐标如果被噪声污染，相当于控制输入被扰动。噪声足够大时，轨道不一定保持在理论局部邻域内。

## 控制饱和

`control_saturation.csv` 扫描 `vClip = 0.25, 0.50, 0.85, 1.25, 1.80`。

主要现象：

- `unstable_hopf` 在 `vClip=0.25` 时成功率约 `0.536`，从 `0.50` 开始成功率为 1。
- `van_der_pol`、`rossler_upo`、`nhim_circle` 在所有扫描饱和值下成功率为 1。
- 饱和率整体很低，说明大多数成功不是依赖长期顶满控制。

这说明控制幅值是局部吸引域的一部分。对于开环强不稳定结构，过小的输入约束会削弱稳定化能力；只要幅值超过阈值，闭环表现稳定。

## 字典消融

`dictionary_ablation.csv` 是最重要的补充表之一。它说明不能只看验证 RMSE。

典型现象：

- `unstable_hopf` 中，高阶字典 RMSE 更低，但闭环筛选成功率很差，`rho(A_K)` 或证书失败；最终应选 `linear`。
- `rossler_upo` 中，`poly2/poly3/RBF` 降低了一步预测误差，但闭环谱半径大于 1 或小增益失败；最终仍应选 `linear`。
- `nhim_circle` 中，高阶字典预测误差更低，但小增益裕度为负；`linear` 是唯一理论通过的字典。
- `van_der_pol` 中多个多项式字典都能成功，但 RBF 字典失败。

这直接支持当前理论路线：字典选择不是追求最小预测误差，而是联合考虑闭环稳定、Schur 条件、残差小增益和结构非侵入性。可解释的低阶字典在局部结构稳定问题中往往更可靠。

## 总结

supplement 结果支持以下结论：

1. 主结果不是单次调参偶然成功。
2. 可解释 Koopman-SafEDMD 模型在较少数据和训练噪声下仍能给出稳定闭环。
3. 反馈测量噪声会削弱局部稳定性，这符合局部理论边界。
4. 控制饱和会影响强不稳定结构的成功率。
5. 证书筛选比单纯 RMSE 更符合不变结构稳定理论。

因此，supplement 的作用不是新增更多系统，而是证明主实验中的理论证据链具有鲁棒性和诊断能力。
