# 凌水 · 晚点名　/　Lingshui Roll Call

**[在线游玩和实机演示](https://crx16888.github.io/lingshui-roll-call/)**　 · 　[桌面版下载](https://github.com/crx16888/lingshui-roll-call/releases/tag/v0.2.0)　 · 　[开发者入口](source/README.md)　 · 　[项目上下文](source/CONTEXT.md)

选个频道直接开局　[普通话](https://crx16888.github.io/lingshui-roll-call/play/?voice=zh)　 [东北话](https://crx16888.github.io/lingshui-roll-call/play/?voice=db)　 [四川话](https://crx16888.github.io/lingshui-roll-call/play/?voice=sc)　 [粤语](https://crx16888.github.io/lingshui-roll-call/play/?voice=yue)

手机可用 [广播试听](https://crx16888.github.io/lingshui-roll-call/#radio) 和 [校园全景](https://crx16888.github.io/lingshui-roll-call/#campus)。建议用电脑键鼠游玩，网页首次传输约 65 MB，后续地图按需加载。

> “这里是凌水广播站。广场上那位同学，听得见吗？别出声，它们听得见。”

以大连理工大学凌水校区为背景的中文单人生存 FPS。雨夜的主楼广场只剩下一部电台，晚点名还有三个人没答到。

![雨夜里，主楼广场的广播设备还亮着](docs/media/rain.webp)

## 下载 0.2.0 公开体验版

**每个桌面版 ZIP 都含四个广播频道、四章剧情及全部模式。只需按电脑系统选一份，完整解压后启动。** 无需账号、联网或安装 Godot。

| 系统 | 直接下载 | 解压后打开 |
| --- | --- | --- |
| Windows 10 / 11，x64 | [Windows 版 · 223 MiB](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.2.0/Lingshui-0.2.0-Windows-x64.zip) | `Lingshui.exe` |
| macOS 13+，Apple 芯片及 Intel | [Mac 通用版 · 242 MiB](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.2.0/Lingshui-0.2.0-macOS-Universal.zip) | `凌水·晚点名.app` |
| Linux x86_64 图形桌面 | [Linux 版 · 216 MiB](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.2.0/Lingshui-0.2.0-Linux-x64.zip) | `Lingshui.x86_64` |

下载列表中的 **Source code** 是 GitHub 自动生成的仓库快照。直接玩游戏请选择文件名以 **Lingshui-** 开头的 ZIP。Windows 和 Linux 需要把同目录的 `.pck` 文件一起保留。[核对 SHA-256](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.2.0/SHA256SUMS.txt)。

## 先选广播

标题页按 **L**，用 **1 / 2 / 3 / 4** 依次选择普通话、东北话、四川话和粤语。左右切换角色，空格试听，Tab 选字幕，回车保存。暂停后在「设置」中也可以切换。

四套字幕各覆盖 70 句剧情。普通话和四川话各有 70 句语音，东北话 65 句，粤语 59 句。东北话开场 5 句，粤语彩虹桥后 4 句与银杏路 7 句沿用普通话。虚构角色使用合成配音，口音和个别字音有差异。

![广播站、赵原和林夏均有片段可试听](docs/media/station.webp)

## 第一局

选择「开始行动」。沿橙色菱形找到主楼台阶上的备用电芯，靠近并按住 **E**。按 **Q** 把信标投到空处引开感染体，守住电台，等同伴答到。

**WASD** 移动，**Shift** 跑，**左键** 射击，**右键** 瞄准，**R** 换弹，**M** 地图，**Esc** 暂停。只想看校园，可以选「校园漫游」，用 **Tab** 在空中与地面间切换，按 **T** 换时段。

## 今晚去哪里

| 再喊一遍 · 主楼广场 | 桥上回声 · 彩虹桥 |
| --- | --- |
| ![主楼广场](docs/media/first.webp) | ![桥上的三种感染体](docs/media/bridge.webp) |
| 叶落之前 · 银杏路 | 全员到齐 · 中心体育场 |
| ![银杏路](docs/media/woods.webp) | ![中心体育场](docs/media/arena.webp) |

四章剧情可以直接选择，各章进度单独保存。还有从令希图书馆出发的六站「末班车」、体育场计时挑战「最后一圈」、无尽守台和全域生存。地标漫游可走进伯川图书馆中庭。校园漫游可以切换晴日、晚霞与月夜，按左键保存留影。

![凌水湖上空的日落](docs/media/sky.webp)

## 体验版说明

- macOS 应用为本地临时签名，未获 Apple 公证。Windows 程序未用商业证书签名，系统可能提示无法确认发布者。
- 在 Apple M4 上做了原生测试。Intel 架构经 Rosetta 测试，Windows 经 Wine 测试，Linux 经虚拟机无窗口测试。实际电脑的显卡和驱动可能影响表现。
- 含感染体、射击与光闪。可在「设置」弱化强光及镜头晃动。
- 以大连理工大学凌水校区为背景的独立虚构游戏，场景有简化和改编。与学校及原作者无隶属或背书关系。场景改编自 [DUT-Modeling](https://github.com/ruihong1109-ctrl/DUT-Modeling) © 2026 DUT-Modeling contributors，相关模型采用 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。地图数据 © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright)，地形来自 [Mapzen Terrain Tiles](https://registry.opendata.aws/terrain-tiles/)。[完整署名和许可](https://github.com/crx16888/lingshui-roll-call/tree/main/credits)。

本仓库用于分发可玩版本、游戏网页和说明。截图由游戏渲染，部分画面为演示布置。若遇到问题，可在 [Issues](https://github.com/crx16888/lingshui-roll-call/issues) 留下系统、显卡、运行版本及复现步骤。请勿附上个人资料。

## 接手开发

**[下载完整 Godot 工程 · 205 MiB](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.2.0/GodotProject-0.2.0.zip)**　 · 　[最初的 8 页游戏企划](design/Original-brief.pdf)　 · 　[设计与开发交接](source/CONTEXT.md)

解压后使用 Godot 4.8 导入 `game/project.godot`，等资源导入后按 **F5**。这个独立压缩包包含完整地图。GitHub 自动生成的 Source code 对应发布当时的早期快照，请使用这里的工程包或 main 分支。

[游戏工程](source/) 内有 Godot 脚本、着色器、素材、场景处理工具与 [测试说明](source/TESTING.md)。从 [main 分支](https://github.com/crx16888/lingshui-roll-call/archive/refs/heads/main.zip) 克隆或下载后，按 [源码启动指南](source/README.md) 还原与网页共用的地图。需要了解创作目标、取舍、每章机制、配音覆盖与后续开发建议，先读 [项目交接](source/CONTEXT.md)。
