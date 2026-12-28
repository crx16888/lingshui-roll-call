# 沈弦的全身扫描、头颈和舞台长裙

[Real Women modelling](https://sketchfab.com/3d-models/real-women-modelling-98a9dc4ab2b742dfa94529b3c2ab6958) © Vaishakh I Kuppast (vaishak.i.kuppast) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。作者说明记录采用 40 台 RGB-D 相机。本作经 [Allen AI 的 Objaverse 1.0](https://huggingface.co/datasets/allenai/objaverse) 取得 GLB，模型 ID 为 `98a9dc4ab2b742dfa94529b3c2ab6958`，SHA-256 为 `4dd6d2012483abb0dd5a92837042dc12938f1584eeb0f593fd1f43d28581581c`。

本作取第七帧的全身，统一尺度和轴向，重建表面，修补孔洞，重采样顶点颜色，减面，调整颈口，并重新着色。摄影模式下按 G 可切换长裙。衣服和身体共 122,000 个三角面，保留原姿势，叠加轻微呼吸与裙摆摆动。行走使用原有绑定风衣。长裙模式只在自由镜头中提供。

`cranial.npz` 保存同一帧全周头颈的轮廓。沈弦的两个造型都使用这份轮廓数据。眉眼、鼻唇区域另融合了 thunk3d.scanner 的 [Human face](https://sketchfab.com/3d-models/human-face-40295e89efc84e76aed673bb57bad1e4) 局部曲面，按游戏角色重塑并制作可动眼睑、口部、耳朵与头发。脸部颜色沿用虚构角色贴图。扫描者和面捕表演者均未代言本作。

## 从原始模型复现

工程已经包含可玩的资产，不必下载原始扫描。重新烘焙需要 Python、NumPy、SciPy 和 fast-simplification。进入工程根目录，以原始 GLB 的实际路径替换下列文件名。

```sh
python3 pipeline/bake_cranial.py 98a9dc4.glb
python3 pipeline/winter_friends.py
python3 pipeline/scan_outfit.py 98a9dc4.glb game/art
```
