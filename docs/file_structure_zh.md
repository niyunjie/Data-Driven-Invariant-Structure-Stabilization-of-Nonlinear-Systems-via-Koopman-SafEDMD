# 文件结构说明

```text
structure_stability_matlab/
  quick.m
  rich.m
  complete.m
  supplement.m
  README.md

  config/
    default_config.m

  experiments/
    run_structure_suite.m
    run_single_structure_experiment.m
    summarize_structure_result.m

  docs/
    figure_guide_zh.md
    file_structure_zh.md
    results_*_zh.md
    system_catalog_zh.md
    theory_mapping_zh.md

  src/
    charts/        结构 chart 与 return map / sampled flow
    control/       反馈设计、闭环筛选、radius sweep
    data/          不变结构邻域采样
    dictionaries/  可解释 observable 字典
    model/         Koopman-SafEDMD 拟合与验证
    plotting/      论文风格图像
    systems/       每个动力系统一个入口文件
    utils/         通用工具

  output/
    quick/
    rich/
    complete/
```

## 入口

- `quick`：快速验证，当前包含不稳定平衡点、Hopf、Van der Pol、Rossler UPO、抛物慢流形、NHIM circle。
- `rich`：代表性系统集合，图和统计更完整。
- `complete`：完整系统集合，运行时间较长。
- `supplement`：噪声、饱和、数据量和字典消融等补充实验。

## 设计说明

本项目继承 `cycle` 项目的工程风格和图像表达，但理论核心换成“不变结构稳定”：

- 周期轨道/UPO 是不变结构的特例。
- Poincare 截面是结构 chart 的一种。
- NHIM、环面、吸引域边界、离散不变曲线等通过各自的横向 chart 接入同一套 `zeta` 稳定判据。
