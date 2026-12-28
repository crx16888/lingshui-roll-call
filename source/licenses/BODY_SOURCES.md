# 沈弦的全身扫描、头颈和舞台长裙

[Real Women modelling](https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958) © Vaishakh I Kuppast (vaishak.i.kuppast) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。作者说明记录采用 40 台 RGB-D 相机。本作经 [Allen AI 的 Objaverse 1.0](https://huggingface.co/datasets/allenai/objaverse) 取得 GLB，模型 ID 为 `98a9dc4ab2b742dfa94529b3c2ab6958`，SHA-256 为 `4dd6d2012483abb0dd5a92837042dc12938f1584eeb0f593fd1f43d28581581c`。

本作取第七帧的全身，统一尺度和轴向，重建表面，修补孔洞，重采样顶点颜色，减面，调整颈口，并重新着色。摄影模式下按 G 可切换长裙。衣服和身体共 122,000 个三角面，保留原姿势，叠加轻微呼吸与裙摆摆动。行走使用原有绑定风衣。长裙模式只在自由镜头中提供。

## 0.12.0 同一位模特的七帧数据

同一份扫描贯穿两套造型。原始模型没有游戏骨架。第七帧的全周头颈轮廓由 `cranial.npz` 保存。用额头、鼻梁与双颊配准另六帧，保留共同可见部分的中位深度，生成 `single.npz`，再将活动网格贴合此曲面。遮挡、深度噪声、眼睑和唇缝单独校正。沈弦不再混入另一人的面部扫描。`roots.npz` 包含 57 个发际线采样和 22×43 的头冠表面采样。模特原为盘发，披肩长发和发色是重新设计的。

贴图由 ImageGen 参考正面网格渲染重制，用于虚构成年角色的皮肤和五官。角色不代表扫描者的真实长相。眼球、睫毛、嘴唇、口腔和耳廓为可动造型重建。现有的表情与步行动作由另外的表演数据驱动，见 [面部动作](FACE_SOURCES.md)、[笑容形变](SMILE_SOURCES.md) 和 [步行](WALK_SOURCES.md)。不暗示扫描作者、模特或动作表演者代言本游戏。

## 默认风衣的步行身形

默认风衣与摄影模式长裙都参考了 [Vaishakh I Kuppast 的 Real Women modelling](https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958)，依据 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 改编。风衣、皮靴和配件由项目自行建模。

- 取第 6、7 帧的肩线、躯干前后轮廓、束带和胯部截面，按风衣面料厚度、抬臂和迈步所需的空间校正裁片。扫描服装的外轮廓包含布料松量。
- 取第 7 帧的前臂、腕部和手背曲面。第 2 帧的手指张开，可量取四根手指的背侧轮廓。扫描里手心和部分指尖贴着长裙，手部改为连续曲面，加上补建的拇指、掌心、指尖和甲面，两手镜像适配。
- 取第 2、3 帧的脚踝和鞋头宽度。上臂、膝盖和大小腿被宽袖长裙遮住，按肩、肘、胯和踝的尺寸估算。关节位置沿用步行动画，完整遮住的部位只烘焙外衣表面。
- `shen_fit.npz` 保存了截面、局部起伏和颜色样本。普通构建可直接使用。需要重新提取时执行下方第一条命令，输入与长裙相同的原始 GLB。第二条命令仅重新生成沈弦。

```sh
python3 pipeline/measure_shen.py 98a9dc4.glb
PYTHONPATH=pipeline python3 -c 'import winter_friends; winter_friends.avatar(5)'
```

## 从原始模型复现

工程已经包含可玩的资产，不必下载原始扫描。重新烘焙需要 Python、NumPy、SciPy 和 fast-simplification。进入工程根目录，以原始 GLB 的实际路径替换下列文件名。

```sh
python3 pipeline/bake_cranial.py 98a9dc4.glb
python3 pipeline/bake_single.py 98a9dc4.glb
python3 pipeline/bake_roots.py 98a9dc4.glb
python3 pipeline/measure_shen.py 98a9dc4.glb
python3 pipeline/verify_shen_fit.py
python3 pipeline/winter_friends.py
python3 pipeline/scan_outfit.py 98a9dc4.glb game/art
```

## 0.13.0 镜头之外

本版在上述配准曲面上重塑沈弦的下颌、颧颊、鼻形、眼睑和唇缘，调整发根。面部材质为新生成的虚构人物图，表情及行走素材来自独立的表演者。扫描只作为几何基础，不能将角色外观或表演归于原模特。
