# 0.13.0 镜头之外 · 人物制作

## 七张脸的造型与表演

[recast.py](recast.py) 用每人独立的面中线、头部截面与鼻颧曲面塑造脸型。眼睑和唇缘采用每条九点的实测轮廓。坐标按 627 逻辑像素标注，四张 1254 像素的颜色图分别对应三位主角和 2 × 2 配角图集。眼球、眼睑、睫毛、唇缘、口腔和牙齿仍然是三维网格。配角的头颈继续使用程序建模。

从自然到微笑，嘴角先后启动，眼下肌肉随面颊抬起，表情结束时延迟回落。按 R 观察沈弦回眸，按 V 检查台词，按住 Q 或 E 检查侧面。 [七人同光位试镜](https://crx16888.github.io/lingshui-roll-call/portraits/cast.html) 展示自然、转头、微笑、灰模四种状态。灰模模式仅替换皮肤颜色，保留眼球与头发。

## 沈弦的头颈、发际线与身体

沈弦的头颈、面部深度基底、发际线和体型基础来自同一位模特的七帧着装扫描。[Real Women modelling](https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958) 由 Vaishakh I Kuppast 使用 40 台 RGB-D 相机采集，按 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 署名改编。原文件信息与长裙重建见 [BODY_SOURCES.md](BODY_SOURCES.md)。

| 部位 | 取样与制作 | 对应文件 |
| --- | --- | --- |
| 面部 | 以第七帧为基准，逐帧对齐面部。将前表面深度取中位数，平滑小孔洞，再拟合到可动的眼睑、鼻翼和唇周。沈弦不再叠加下文的 Human face 曲面 | [bake_single.py](bake_single.py)、`single.npz`、[single.py](single.py)、[features.py](features.py) |
| 头颈 | 从第七帧提取全周轮廓，两套造型共用。转头时，颈部从领口到颅底逐步跟随 | [bake_cranial.py](bake_cranial.py)、`cranial.npz`、[cranial.py](cranial.py) |
| 头发 | 从七帧的颜色和深度估计前额发际线、鬓角和头顶体积，把发根贴合到重建后的皮肤。扫描中头发盘起，游戏中的暖栗长发沿发根另行梳理。发尾随转头、肩膀、风向和步态摆动 | [bake_roots.py](bake_roots.py)、`roots.npz`、[locks.py](locks.py)、[strand.gdshader](../game/winter/strand.gdshader) |
| 风衣和长靴 | 从第六、七帧提取肩线、躯干和胯部截面，从第二、三帧量取脚踝与鞋头宽度。根据布料厚度和活动空间设计风衣、腰带与长靴。宽袖和长裙遮住的上臂、膝盖和腿部按可见轮廓及骨架估算 | [measure_shen.py](measure_shen.py)、`shen_fit.npz`、[fashion.py](fashion.py) |
| 手部 | 第七帧提供前臂、腕和手背曲面，第二帧提供四指背侧轮廓。手心和部分指尖贴着长裙，需要补建掌心、拇指、指尖与甲面，再将两手镜像适配 | [shen_tailor.py](shen_tailor.py)、[verify_shen_fit.py](verify_shen_fit.py) |
| 长裙 | 第七帧重建的衣物与身体合计 122,000 个三角面，仅在自由镜头中展示。站姿叠加呼吸和裙摆起伏。按空格恢复可行走的风衣 | [scan_outfit.py](scan_outfit.py)、[silk.gdshader](../game/winter/silk.gdshader) |

沈弦的[面部纹理](../game/winter/shen.png)由 ImageGen 参考虚构角色的气质和光影重新绘制。眼球、眼睑、鼻孔、口腔和耳廓等细节在三维网格上制作。中性脸的几何、角色纹理与表情运动可以分别调整。详见[纹理说明](portrait-prompt.md)。

## 表情、口型与步态

- [Live Link Face 曲线](FACE_SOURCES.md)来自 Alexandre Donciu-Julin 的两份 MIT 样本。七个片段共 734 个采样，每秒 30 帧，每帧 17 个值。头部转动由游戏按视线补入。[performance.gd](../game/winter/performance.gd) 的 `quiet_take` 用于沈弦入镜时的闭唇浅笑。按 R 则以回眸、微笑、露齿笑和放松的顺序播放。
- [Filmic Worlds 笑容扫描](SMILE_SOURCES.md)提供嘴角和抬颊的位移。John Hable 解算的四组左右位移经对齐与拟合后，由 `scan_grin.gdshaderinc` 按实时权重混合。表情、笑容和[步行动捕](WALK_SOURCES.md)均独立于全身扫描，未为这位模特逐句采集中文面捕。
- [shen_diction.gd](../game/winter/shen_diction.gd) 为摄影展介绍、约会回应和近景试词编排逐字时长、韵母、重音和停顿。试词复用介绍的前两句。「面、没」起音保持闭唇比「别、波、陪、杯、吧」稍久，韵尾 n、ng 仅收窄唇缝。圆唇时嘴角向内收，牙齿亮度降低。三处均无录音。
- 林夏与赵原的 15 段对白沿用声音包络。其他字幕按字与标点估计口型。修改沈弦台词时，需同步更新 [exhibit.gd](../game/winter/exhibit.gd) 和口型脚本。遇到无法匹配的句子会退回通用字幕口型。
- [gait.gd](../game/winter/gait.gd) 从站姿求起步时的脚踝位置。减速时预估身体还会向前移动多远，落脚后让后脚抬起归位。上臂和前臂沿用步行动捕，依据风衣宽度调整摆动。

## 林夏、许棠的面部几何与许可

[Human face](https://sketchfab.com/3d-models/human-face-40295e89efc84e76aed673bb57bad1e4) 由 [thunk3d.scanner](https://sketchfab.com/thunk3d.scanner) 于 2021 年发布。作者注明采用 Thunk3d Fisher S 扫描。原作与本工程的截取曲面按 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 署名。原始网格经 [Allen AI Objaverse 1.0](https://huggingface.co/datasets/allenai/objaverse) 获取。原始 GLB 校验值 SHA-256 为 `afb01dcc312086eb24bbe764e63d9e3844c42af898fc38f1f660981d58eea16e`。

- 在扫描坐标上依次绕固定 X、Y、Z 轴旋转 11°、5°、1.15°，正交投射前表面。剔除头套、背面和扫描边缘。以眼线、鼻尖、鼻底、唇缝与颏点做分段三次插值，降噪、校正不对称、调整鼻宽和下颌曲率。截取结果为 `surface.npz`，X 从 −66 到 66 毫米，Y 从 −101 到 56 毫米，每格 0.25 毫米。数值表示朝前深度，单位 0.01 毫米，0 表示裁边。
- [surface.py](surface.py) 将局部深度按角色权重投到头部网格上。原始扫描闭眼，眼球、眼睑、嘴部、口腔和耳廓由 `features.py` 单独构建。眼眶和唇周向周围皮肤过渡。
- [portrait.gdshader](../game/winter/portrait.gdshader) 在局部坐标驱动眼睑、眉弓、脸颊、嘴唇和下颌。三位角色均有独立的肤色与眉眼参考。

## 离线重建

运行游戏或从 Godot 导出时可以直接使用随工程提供的资产。重新生成步行角色需 NumPy、SciPy。以下命令从工程根目录执行，第一条只检查手部与服装几何，第二条重新生成七位角色和林夏的坐姿。

```sh
python3 pipeline/verify_shen_fit.py
python3 pipeline/winter_friends.py
```

只需重建沈弦时，可用以下命令替代第二条命令。

```sh
PYTHONPATH=pipeline python3 -c 'import winter_friends; winter_friends.avatar(5)'
```

如果需要从原始 GLB 重新提取扫描数据，另安装 fast-simplification。按 [BODY_SOURCES.md](BODY_SOURCES.md) 核对来源和摘要后，替换下列文件名。最后一条会覆盖游戏中的长裙模型。

```sh
python3 pipeline/bake_cranial.py 98a9dc4.glb
python3 pipeline/bake_single.py 98a9dc4.glb
python3 pipeline/bake_roots.py 98a9dc4.glb
python3 pipeline/measure_shen.py 98a9dc4.glb
python3 pipeline/winter_friends.py
python3 pipeline/scan_outfit.py 98a9dc4.glb game/art
```

更新录音口型曲线可运行 `python3 pipeline/articulation.py`，另需 SoundFile。沈弦的无声口型由脚本直接读取。复核入口见[冬季回归测试](../verification/winter_qa.md)。

## 林夏与许棠的纹理参考

### [林夏](../game/winter/lin.png)

Create one square neutral diffuse reference headshot for a very high-fidelity 3D game character, 1024 x 1024 square crop, live action photography of a completely invented gorgeous Chinese actress in her mid twenties, NOT a specific celebrity or existing fictional character, mature modern genuine beauty. No artificial filters, not illustration. Perfectly straight on face with centered head and eyes exactly level, no turn, no tilt. Face fills the square. Frame exactly from hair crown just above top of frame to the entire chin ending just above the bottom of the frame. Only the very uppermost edge of neck visible. Eyes looking straight at us softly like she is listening to her best friend. A restrained yet warm closed mouth smile, slight asymmetry where one corner of her mouth lifts; vivid detailed gentle irises and natural small catchlights, realistic lashes, subtle under-eye folds, a few stray eyebrow hairs, natural skin pores, fine peach fuzz and a little color in cheeks. No artificial skin smoothing or porcelain skin. An accurate portrait shot on an 85mm full-frame studio camera under very broad soft neutral daylight wraparound lighting, light neutral gray background. Both sides evenly exposed, delicate ambient occlusion under chin and nostrils. Barely perceptible soft nose shadow. Her hairline should have realistic wispy baby hairs and soft variations, visible forehead. Hair must stay off her eyes and most of her cheeks; no jewelry or accessories. Contemporary off-duty actress quality, full color, cinematic. She is a fictional adult Dalian graduate student aged 23 with luminous soft light warm ivory skin, deep black silky long straight hair parted a little off center with rooted volume, tucked back to the ears, soft natural finely arched dark brows, dark gentle curved eyes with tear ducts and realistic skin folds, softly plump cheeks and a natural oval jaw with a soft ROUNDED chin. Delicate nose tip, rosy berry natural lip tint, discreet elegant Korean style natural makeup. A single tiny beauty mark under the eye on the viewer's right. Beauty that feels like an unforgettable campus first love in an indie film. Quiet, kind, wistful.

### [许棠](../game/winter/tang.png)

Create one square neutral diffuse reference headshot for a very high-fidelity 3D game character, 1024 x 1024 square crop, live action photography of a completely invented gorgeous Chinese actress in her mid twenties, NOT a specific celebrity or existing fictional character, mature modern genuine beauty. No artificial filters, not illustration. Perfectly straight on face with centered head and eyes exactly level, no turn, no tilt. Face fills the square. Frame exactly from hair crown just above top of frame to the entire chin ending just above the bottom of the frame. Only the very uppermost edge of neck visible. Eyes looking straight at us softly like she is listening to her best friend. A restrained yet warm closed mouth smile, slight asymmetry where one corner of her mouth lifts; vivid detailed gentle irises and natural small catchlights, realistic lashes, subtle under-eye folds, a few stray eyebrow hairs, natural skin pores, fine peach fuzz and a little color in cheeks. No artificial skin smoothing or porcelain skin. An accurate portrait shot on an 85mm full-frame studio camera under very broad soft neutral daylight wraparound lighting, light neutral gray background. Both sides evenly exposed, delicate ambient occlusion under chin and nostrils. Barely perceptible soft nose shadow. Her hairline should have realistic wispy baby hairs and soft variations, visible forehead. Hair must stay off her eyes and most of her cheeks; no jewelry or accessories. Contemporary off-duty actress quality, full color, cinematic. A heartwarmingly pretty 24 year old adult Chinese female film actress with a bright, softly rounded face, dimpled cheeks, clear dark brown lively eyes softly curved with a secret mischievous smile, realistic warm skin with a few tiny delicate freckles over her short subtly upturned nose, natural full blushing peach lips, soft cheeks and a ROUNDED chin, light makeup, graceful natural brows. Deep mocha brown short layered hair, side part tucked behind one ear. Small wispy bangs along the side of the forehead with no hair across eyes or brows. She looks like an outgoing funny photographer who is usually on the other side of the camera.

## 其他人物与说话测试

`others.py` 为赵原、小舟、玩家和售卖员改用新图集，分别校准脸型、眼睑、口腔、耳廓、发帽与颈部。这四人没有使用上述全身或正脸扫描建模。三位女主可在标题页按 K 再按 8，按 V 测试台词。林夏播放现有录音，沈弦与许棠由文本驱动，未新增配音。
