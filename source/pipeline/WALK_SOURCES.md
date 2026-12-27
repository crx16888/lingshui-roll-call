# 步行动捕来源与复现

林夏、沈弦、许棠的步行动作改编自 [The 100STYLE Dataset — Ian Mason](https://www.ianxmason.com/100style/)，采用 [CC BY 4.0 国际许可](https://creativecommons.org/licenses/by/4.0/)。该数据集由同一名表演者使用 Xsens 系统录制，每秒 60 帧。三人共用这名表演者的自然步行记录，分别选取片段并调整幅度与步频。

- 原始文件为 [Neutral_FW.bvh](https://drive.google.com/uc?id=1-TqZdIJvpr-QVvAmYJREUZkuAgpAQSfd&export=download)，也可以从作者网站表格的 Neutral 行下载。只使用向前行走的这一份记录。
- 校验值为 SHA-256 `2f28800baa299547c42c257d1c926172542a1e69b46a3d3e6aa0aded0e9b40f6`。
- 论文为 Ian Mason、Sebastian Starke、Taku Komura（2022），[Real-Time Style Modelling of Human Locomotion via Feature-Wise Transformations and Local Motion Phases](https://doi.org/10.1145/3522618)。
- 生成的动作曲线位于 `game/winter/walk_samples.gd`，沿用 CC BY 4.0。再发行时请保留作者、来源、许可链接和改编说明。

## 改编内容

`pipeline/bake_walk.py` 对原始骨骼执行正向运动学，移除行进路线，保留重心起伏、肩线与骨盆转动、头部、两臂屈伸和鞋的运动。脚跟着地时刻对齐后，每人以 72% 和 28% 混合两段记录，闭合首尾、平滑并按冬装比例重定向。每组曲线含 32 个采样点。帧号从 0 开始，每组三个数字依次是右、左、右脚落地。

| 角色 | 第一段 | 第二段 |
| --- | --- | --- |
| 林夏 | 535、575、613 | 1369、1411、1452 |
| 沈弦 | 1869、1910、1951 | 535、575、613 |
| 许棠 | 613、652、694 | 1615、1658、1699 |

`game/winter/gait.gd` 按实际速度对曲线循环插值。游戏路线控制整体位移，双腿逆运动学控制足部支撑，另对长靴脚掌弯折、摆动脚绕行、袖口与外套间距、转弯以及起停做实时修正。程序保留实时视线和对话表情。玩家可直接离线运行，游戏包不含原始 BVH。

## 开发者复现

使用 Python、NumPy、SciPy 与 curl，在仓库根目录执行以下命令。首次执行会把官方 BVH 下载到临时目录，并核对其 SHA-256。去掉 `--check` 即可重新生成文件。也可向脚本传入已有的原始文件路径并省略 `--download`。

```sh
cache="$(mktemp -d)"
python3 pipeline/bake_walk.py "$cache/Neutral_FW.bvh" --download --check
```

已在 Python 3.12.16、NumPy 2.3.5、SciPy 1.18.1 环境复现。
