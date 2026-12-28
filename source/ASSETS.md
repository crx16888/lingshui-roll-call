# 校园与素材清单

《凌水·晚点名》0.11.0 是以既有校园模型为基础的游戏试玩版。以下清单对应可运行工程。上游素材的完整署名见 [制作与来源](licenses/署名与许可.txt)，公开版已对具名校徽、题字等网格做筛选。上游第三方标识不归入模型许可。

## 冬季扩展篇

冬季篇有七位虚构角色，其中三位女主均为成年人。林夏在一馆有独立坐姿，沈弦在自由镜头另有长裙造型。下表前三项采用 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。再发行时请保留作者、原作链接、许可和改编说明，以及面捕曲线的 MIT 许可原文。

| 原作及作者 | 在游戏中的用途与改编 |
| --- | --- |
| [Human face](https://sketchfab.com/3d-models/human-face-40295e89efc84e76aed673bb57bad1e4) · thunk3d.scanner | 经 [Allen AI Objaverse 1.0](https://huggingface.co/datasets/allenai/objaverse) 取得真人面部扫描。配准、截取正脸局部、平滑并重塑后，将深度样本保存在 [surface.npz](pipeline/surface.npz)。[surface.py](pipeline/surface.py) 将样本与三位女主各自的头部网格融合，保留独立的眼睑与口部。这份扫描仅用于面部 |
| [Real Women modelling](https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958) · Vaishakh I Kuppast | 从 40 台 RGB-D 相机拍摄的全身扫描取第七帧，提取沈弦两套造型共用的头颈轮廓。另重建长裙与身体，修补、减面并重新着色。详见[全身扫描](pipeline/BODY_SOURCES.md) |
| [The 100STYLE Dataset](https://www.ianxmason.com/100style/) · Ian Mason | 从同一名表演者的自然前行记录 `Neutral_FW.bvh` 选取片段，对齐落脚时刻，混合并重定向至三位角色。运行时从 [walk_samples.gd](game/winter/walk_samples.gd) 读取步态曲线，按实际速度和支撑脚修正。详见[动捕来源和复现方法](pipeline/WALK_SOURCES.md) |
| [Live Link Face 样本](pipeline/FACE_SOURCES.md) · Alexandre Donciu-Julin · MIT | 从两份 CSV 提取七段表情曲线，按每秒 30 帧重采样。保留 734 组眼睑、视线、嘴角等数据，不使用原角色、音轨或图像 |
| [Filmic Worlds 表情扫描](pipeline/SMILE_SOURCES.md) · John Hable · CC0 1.0 | Colin Zargarpour 担任扫描模特。提取左右嘴角与抬颊位移，拟合为两组三维形变系数。游戏不含原头模或贴图 |

[角色烘焙脚本](pipeline/winter_friends.py)组合头面、发束、衣物与关节。角色肤色与五官细节使用合成美术参考。沈弦的面部参考按新造型重绘，人物改为暖栗色长直发、黑色立领外套、腰带和长靴。风衣造型由工程建模，长裙仅在自由镜头中展示，保留原站姿并叠加呼吸与裙摆摆动。全身、五官和表情来自不同来源，未为中文配音定制面捕。可查阅[面部制作记录](pipeline/faces.md)与[初版人物参考](pipeline/portrait-prompt.md)。

八处冬季场景均由 Godot 实时渲染，《眼底微光》自由镜头复用摄影展的海滨栈道。`held_items.py` 生成七种手持道具。`hall.lsc` 使用上游一馆外观和主楼局部。街角橱窗中的三张全景取自原作，`shopfront.webp` 由白天相馆机位渲染。商铺、题卡、设备与剧情均含虚构设计。详见[冬季篇交接](WINTER.md)、[实景取材](PLACES.md)和[街道数据署名](licenses/署名与许可.txt)。

## 校园的两种呈现

大地图从一份校园模型提取，室外可以连续行走、飞行、战斗。四个精细地标分别烘焙，靠近相应入口后使用游戏提示切入。画面对照均由三维模型渲染，不能用来证明现实尺寸或室内布局的准确性。

| 地点 | 在哪里看 | 采用了什么 | 本版的取舍 |
| --- | --- | --- | --- |
| 主楼广场 | 再喊一遍、无尽守台、地标漫游 | 主楼外立面、门廊、铺装、绿地、周边道路 | 重做通行与遮挡，加入雨后反光、电台和撤离设备。未开放主楼内部 |
| 伯川图书馆 | 地标漫游、无尽守台 | 正门、南广场、水池、台阶、中庭 | 入口常开，重建反射与首层通行。上层仅显示外观 |
| 凌水湖 | 校园漫游第 3 处、末班车 | 湖岸、沿湖道路、黑天鹅和野鸭 | 重做水面与倒影，水鸟可以游动。位置经过调整 |
| 中心体育场 | 全员到齐、最后一圈、无尽守台 | 跑道、看台、周边地形 | 增加比赛与信号装置。看台和周边建筑未开放室内 |
| 令希图书馆 | 校园漫游第 5 处、末班车起点 | 图书馆外立面、广场、周边地形 | 用作室外起点，未开放室内 |
| 彩虹桥 | 桥上回声、地标漫游、末班车 | 红色桥拱、栏杆、桥面和两岸轮廓 | 增加桥面道具、灯号和接收器，桥外水面单独处理 |
| 银杏路 | 叶落之前、校园漫游第 7 处 | 沿路楼体、车道和树阵 | 以树木位置重建近景植被，加入落叶和阵风。该章直接在大地图运行 |
| 研究生教育大楼 | 校园漫游第 8 处、全域生存 | 楼体与周边街景 | 保留外观，未开放室内 |
| 校史馆 | 校园漫游第 9 处落地、全域生存 | 楼体与周边广场 | 第 9 处的空中视角展示校园全景，落地后位于校史馆一带 |

四个精细地标为主楼广场、彩虹桥、中心体育场和伯川图书馆。末班车的六段路线始终使用大地图，场景精度与这些地标模式有差别。未单列的区域没有做逐栋覆盖率统计。远景、转角、绿化带、阶梯、桥下和室外高差均存在简化。游戏碰撞数据只适合游玩。

## 资料从哪里来

[原模型说明](https://github.com/ruihong1109-ctrl/DUT-Modeling) 和 [原作者的参考资料索引](https://github.com/ruihong1109-ctrl/DUT-Modeling/blob/main/src/readcampus.py) 记录了地图、高程和照片的使用方法。原作者明确说明部分尺寸、窗格、植被与室内布置是目测估计。本作使用发布文件提取几何，未将校方的网页照片作为贴图。以下是核对地标的校方资料，页面更新时间不同。

- [主楼介绍](https://news.dlut.edu.cn/info/1261/83254.htm) 可对照中央立面与两翼的层次。游戏保留了中央体量较高的轮廓。
- [图书馆介绍](https://www.lib.dlut.edu.cn/gqgk/bgjs.htm) 和 [伯川开馆资料](https://news.dlut.edu.cn/info/1022/79556.htm) 可核对两座图书馆的名称和相关历史。中庭的摆设、照明与可走范围含游戏设计。
- [凌水湖落成资料](https://jjc.dlut.edu.cn/info/1018/3286.htm) 可对照湖面、环湖步道与亭岛景观。游戏中鸟群的动作与位置为动态设定。
- [秋日大工图集](https://news.dlut.edu.cn/info/1011/159955.htm) 可参考植被和色调。游戏中的银杏叶色、密度与风力经过调整。
- [中心运动场地介绍](https://tycgzx.dlut.edu.cn/info/1020/4114.htm) 可对照场地用途。游戏中的检查点与障碍为虚构。
- [校方关于三维校园的介绍](https://its.dlut.edu.cn/info/1011/1779.htm) 介绍学校自己的平台。本游戏的模型来自独立作者公开发布的 Blender 文件，未接入校方平台。

## 资源对应关系

| 资源 | 最终文件或索引 | 来源与修改 |
| --- | --- | --- |
| 校园整体 | `game/art/overview.lsc`、`sky_floor.lsc`、`walk.lsc`、`groves.lsc`、`details.lsc` | [DUT-Modeling v1.0](https://github.com/ruihong1109-ctrl/DUT-Modeling/releases/tag/v1.0)，简化网格、分块、材质替换、地形采样和近景实例 |
| 地标 | `quadrangle.lsc` 与 `bridge/`、`stadium/`、`library/` | 同一版模型，局部重新投影和烘焙通行、环境光与地图 |
| 地图与引导 | `atlas.png`、`line0.lsc` 至 `line5.lsc`、`lastbus.json` | 根据游戏地形生成。地图数据 © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright)，地形采用 [Mapzen Terrain Tiles](https://registry.opendata.aws/terrain-tiles/) |
| 环视与对照 | 上级目录的实测与场景对照页 | 原模型效果图来自 [DUT-Modeling 的渲染图集](https://github.com/ruihong1109-ctrl/DUT-Modeling/tree/main/docs/images)，游戏画面由本机引擎渲染。原模型与效果图中作者有权授权的原创内容 © 2026 DUT-Modeling contributors，[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| 丧尸和第一人称动作 | `husk*.lsc`、`sidearm.lsc`、`scatter.lsc`、`compact.lsc` | 为本作构建的关节网格、第一人称手臂与动作。敌人仅为虚构感染体 |
| 任务物品 | `radio.lsc`、`shuttle.lsc`、`interference.lsc` 等 | 本作生成的剧情装置、计时器、车辆和补给物品，不对应真实布置 |
| 台词与声效 | `game/audio/voice.json`、`peaks.json`、`*.wav`、`*.ogg` | 三位虚构合成音色，70 条普通话和 194 条地方口语混音，四套文字，16 条档案可在游戏内回听。Sound 制作配音、配乐与部分环境音，另有程序化音效。已做剪辑和混音 |
| 字形和引擎 | `game/art/title.png`、`game/project.godot` | Noto Sans CJK SC 标题渲染，内嵌 Lingshui UI 子集字体。Godot 引擎许可及组件清单在 `licenses` 内 |

## 实景核验的缺口

本版本未取得现场采集的原片与控制尺寸。原模型含估算，材质和光影在游戏中有重新设计，不能声称达到 1∶1 实测还原。原方案中的 10 个未参与建模的实拍视角、10 段可测尺寸误差和 5 位熟悉校园者的辨认测试均未完成。首版的交付依据为本机可运行、可通关、可重试和实际性能记录。
