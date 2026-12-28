# 凌水 · 晚点名　/　Lingshui Roll Call

**[在线游玩和实机演示](https://crx16888.github.io/lingshui-roll-call/)**　 · 　[桌面版下载](https://github.com/crx16888/lingshui-roll-call/releases/tag/v0.13.0)　 · 　[开发者入口](source/README.md)　 · 　[项目上下文](source/CONTEXT.md)

原作广播入口　[普通话](https://crx16888.github.io/lingshui-roll-call/play/?voice=zh)　 [东北话](https://crx16888.github.io/lingshui-roll-call/play/?voice=db)　 [四川话](https://crx16888.github.io/lingshui-roll-call/play/?voice=sc)　 [粤语](https://crx16888.github.io/lingshui-roll-call/play/?voice=yue)

手机可用 [广播试听](https://crx16888.github.io/lingshui-roll-call/#radio) 和 [校园全景](https://crx16888.github.io/lingshui-roll-call/#campus)。建议用电脑键鼠游玩，网页首次载入需要下载引擎和基础资源，后续地图按需加载。

## 0.13.0 《镜头之外》

**[七个人物的试镜照](https://crx16888.github.io/lingshui-roll-call/portraits/cast.html)**　·　[三位主角的新旧对照](https://crx16888.github.io/lingshui-roll-call/portraits/)

林夏、沈弦、许棠与赵原、小舟、玩家和售卖员都换了新面孔。每个人有独立的眼型、唇形与脸部轮廓。这次也重做了角膜反光、嘴角和面颊联动。七个人物均为虚构，肤色和五官纹理由 ImageGen 生成。

**[看沈弦近景](https://crx16888.github.io/lingshui-roll-call/play/?winter=8&voice=zh)**　·　**[直达摄影展](https://crx16888.github.io/lingshui-roll-call/play/?winter=7&voice=zh)**　·　[55 秒实机演示](https://crx16888.github.io/lingshui-roll-call/media/winter.mp4)　·　[人物和场景开发记录](source/WINTER.md)

![沈弦与星海湾](docs/media/beacon-cover.webp)

[两版同步看微笑和口型](https://crx16888.github.io/lingshui-roll-call/media/duet.mp4)　·　[24 秒人物实机近景](https://crx16888.github.io/lingshui-roll-call/media/cast.mp4?v=0.13.0)　·　[新旧版同机位对照](https://crx16888.github.io/lingshui-roll-call/portraits/)　·　[面部建模记录](source/pipeline/faces.md)　·　[步行动作来源](source/pipeline/WALK_SOURCES.md)

在标题页按 **K → 8**。沈弦先移开视线，回头时轻轻一笑。按 **R** 看她从微笑到露齿笑，再慢慢放松。按 **V** 看她说「你镜头歪了」。她的三段台词按音节制作了口型和停顿，暂无单独录音。

| 想看哪里 | 操作 |
| --- | --- |
| 侧脸、鬓发和颈部 | **Q / E** 绕到侧面，**C** 回正，**B** 开关景深 |
| 风衣长靴、起步和停步 | **空格** 走动，再按一次停下。**F** 切换远近 |
| 扫描长裙 | **G** 切换造型。长裙保留原始站姿，按空格时换回风衣 |
| 其他表情与同伴 | **Y** 切换表情，**Tab** 换人，**J** 存 PNG。**Esc** 返回章节，保留剧情进度 |

沈弦两套造型的扫描数据都来自[同一位模特](source/pipeline/BODY_SOURCES.md)。七帧配准用于面部、发际和头冠，身形按肩线、腰胯、前臂、手背与踝足拟合。原素材为盘发长裙，衣服遮住的部位按比例补建，长直发和风衣长靴另做。五官色图由 ImageGen 重制。[面捕](source/pipeline/FACE_SOURCES.md)、[笑容形变](source/pipeline/SMILE_SOURCES.md)和[步行](source/pipeline/WALK_SOURCES.md)使用独立表演数据。林夏和许棠沿用原有[局部扫描](source/pipeline/faces.md)。

| 林夏 · 偏爱冬天的人 | 沈弦 · 看桥的人 | 许棠 · 镜头后的人 |
| --- | --- | --- |
| ![林夏](docs/media/cast-lin.webp) | ![沈弦](docs/media/cast-shen.webp) | ![许棠](docs/media/cast-tang.webp) |

按 **K → 7**，沿着海边栈桥找到三个女生。**X** 引路，**E** 互动，数字键选对白。拍摄时 **Q / E** 环绕，**C** 回正，**F** 切镜头，**T** 换姿势，**Y** 换表情，**J** 存 PNG。按空格选片。看过三张作品后，邀请一人喝杯热饮，拍下最后一张合照。缩略图仅在本次游戏显示。

## 《考完去看海》

**[去星海湾](https://crx16888.github.io/lingshui-roll-call/play/?winter=6&voice=zh)**　·　[55 秒实机演示](https://crx16888.github.io/lingshui-roll-call/media/winter.mp4)　·　[取景笔记和出处](source/PLACES.md)

![林夏和星海湾跨海大桥](docs/media/bay-cover.webp)

从标题页按 **K → 6**，把一馆那盘磁带带到海边。录下五秒潮声，在大桥前和林夏碰面。走到三脚架旁，选择林夏独照、双人照或四人合照。**Q / E** 调角度，**F** 换镜头，**J** 存 PNG。五位角色重新建模，一馆、中心食堂和伯川 101 补充了实景细节。

## 冬季篇《考完见》

> “你先别翻面，再给我五秒，这题我真会。”

去年冬天，林夏卡在了罗尔定理的最后一句。一年后，空教室里又传来她的声音。你还记得她停了多久吗？

**[在线从一馆开始](https://crx16888.github.io/lingshui-roll-call/play/?winter=1&voice=zh)**　·　[实机演示](https://crx16888.github.io/lingshui-roll-call/media/winter.mp4)　·　[冬季篇设计稿](design/Winter-brief.pdf)　·　[实际功能、关卡和开发说明](source/WINTER.md)

![一馆窗边](docs/media/winter-1.webp)

桌面版进入标题页按 **K**，然后按 **1**。WASD 移动，E 互动，数字键选对白。X 自动引路，F 使用手持物，R 阅读金色光点，J 取景留影。Esc 暂停或就近到达。章节页可切换安静收听。冬季篇有 22 句普通话合成录音，部分对白只用字幕。

| [第二章 · 买份煎饼](https://crx16888.github.io/lingshui-roll-call/play/?winter=2&voice=zh) | [第三章 · 伯川 101](https://crx16888.github.io/lingshui-roll-call/play/?winter=3&voice=zh) |
| --- | --- |
| ![煎饼](docs/media/winter-2.webp) | ![咖啡](docs/media/winter-3.webp) |
| [第四章 · 西门见](https://crx16888.github.io/lingshui-roll-call/play/?winter=4&voice=zh) | [第五章 · 重拍合照](https://crx16888.github.io/lingshui-roll-call/play/?winter=5&voice=zh) |
| ![西门](docs/media/winter-4.webp) | ![合照](docs/media/winter-5.webp) |

还有六个独立日常短篇，包括秋日的银杏路。加上两篇海边番外共有 21 张可收集的随手记。冬季篇的室内布局、店面和街道有艺术加工，未做实地测量。原作故事、漫游和四个广播频道均保留。

## 下载 0.13.0 公开体验版

**每个桌面版 ZIP 都含冬季篇、原作四章、四个原作广播频道和其他模式。只需按电脑系统选一份，完整解压后启动。** 无需账号、联网或安装 Godot。

| 系统 | 直接下载 | 解压后打开 |
| --- | --- | --- |
| Windows 10 / 11，x64 | [Windows 版](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.13.0/Lingshui-0.13.0-Windows-x64.zip) | `Lingshui.exe` |
| macOS 13+，Apple 芯片及 Intel | [Mac 通用版](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.13.0/Lingshui-0.13.0-macOS-Universal.zip) | `凌水·晚点名.app` |
| Linux x86_64 图形桌面 | [Linux 版](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.13.0/Lingshui-0.13.0-Linux-x64.zip) | `Lingshui.x86_64` |

下载列表中的 **Source code** 是 GitHub 自动生成的仓库快照。直接玩游戏请选择文件名以 **Lingshui-** 开头的 ZIP。Windows 和 Linux 需要把同目录的 `.pck` 文件一起保留。[核对 SHA-256](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.13.0/SHA256SUMS.txt)。

## 原作广播

标题页按 **L**，用 **1 / 2 / 3 / 4** 依次选择普通话、东北话、四川话和粤语。左右切换角色，空格试听，Tab 选字幕，回车保存。暂停后在「设置」中也可以切换。

四套字幕各覆盖 70 句剧情。普通话和四川话各有 70 句语音，东北话 65 句，粤语 59 句。东北话开场 5 句，粤语彩虹桥后 4 句与银杏路 7 句沿用普通话。虚构角色使用合成配音，口音和个别字音有差异。

![广播站、赵原和林夏均有片段可试听](docs/media/station.webp)

## 原作第一局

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
- 在 Apple M4 上做了原生测试。Intel 架构经 Rosetta 测试，Windows 经 Wine 测试，Linux 经 QEMU 无窗口测试。四种环境均通过冬季篇 206 项与原作 82 项基础自检。实际电脑的显卡和驱动可能影响表现。
- 含感染体、射击与光闪。可在「设置」弱化强光及镜头晃动。
- 以大连理工大学凌水校区为背景的独立虚构游戏，场景有简化和改编。与学校及原作者无隶属或背书关系。场景改编自 [DUT-Modeling](https://github.com/ruihong1109-ctrl/DUT-Modeling) © 2026 DUT-Modeling contributors，相关模型采用 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。地图数据 © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright)，地形来自 [Mapzen Terrain Tiles](https://registry.opendata.aws/terrain-tiles/)。[完整署名和许可](https://github.com/crx16888/lingshui-roll-call/tree/main/credits)。

本仓库用于分发可玩版本、游戏网页和说明。截图由游戏渲染，部分画面为演示布置。若遇到问题，可在 [Issues](https://github.com/crx16888/lingshui-roll-call/issues) 留下系统、显卡、运行版本及复现步骤。请勿附上个人资料。

## 接手开发

**[下载完整 Godot 工程](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.13.0/GodotProject-0.13.0.zip)**　 · 　[最初的 8 页游戏企划](design/Original-brief.pdf)　 · 　[设计与开发交接](source/CONTEXT.md)

解压后使用 Godot 4.8 导入 `game/project.godot`，等资源导入后按 **F5**。这个独立压缩包包含完整地图。GitHub 自动生成的 Source code 对应发布当时的早期快照，请使用这里的工程包或 main 分支。

[游戏工程](source/) 内有 Godot 脚本、着色器、素材、场景处理工具与 [测试说明](source/TESTING.md)。从 [main 分支](https://github.com/crx16888/lingshui-roll-call/archive/refs/heads/main.zip) 克隆或下载后，按 [源码启动指南](source/README.md) 还原与网页共用的地图。需要了解创作目标、取舍、每章机制、配音覆盖与后续开发建议，先读 [项目交接](source/CONTEXT.md)。
