# 微笑与抬颊的扫描数据

John Hable 在 [Solving Blendshapes for ARKit](https://filmicworlds.com/blog/solving-face-scans-for-arkit/) 中记录了如何用 20 台相机拍摄真人表情，再用 102 组表情和同步记录的 ARKit 权重求解形态键。[原始扫描数据包](https://filmicworlds.com/downloads/2021_11_26_arkit/colin_shape_data.zip) 的网页、压缩包内的 `readme.txt` 和 `cc0_license.txt` 均标明 [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)。

扫描与解算由 John Hable 完成。Centaur Digital 清理扫描数据，Colin Zargarpour 担任扫描模特，Habib Zargarpour 协助组织拍摄。

## 游戏用到的部分

从 `colin_dst_rig.fbx` 的中性网格和左右两侧 `mouthSmile`、`cheekSquint` 四组顶点位移中提取表情。游戏只保留拟合后的位移系数，不包含原人物头模、贴图、FaceCap 示例录像或动画。沈弦仍使用游戏自己的脸型。动作时序来自另一份 Live Link Face 表情记录。

脚本按眼、鼻、唇和下巴位置将扫描模型对齐到游戏的头部，在中性脸的正投影上每毫米采样一次。对左右两侧取镜像均值，再按人物嘴唇与牙齿的间距、抬颊动作幅度分别缩放。用 16 个高斯基拟合两组三维位移。游戏里的 `scan_grin` 按实时微笑和抬颊权重混合这两组位移，边缘在眼睑、下巴和侧面渐隐。

重新生成时会检查拟合误差和局部折叠风险。渐隐前，微笑 XYZ 三轴的均方根误差分别约为 0.117、0.138、0.107 毫米，抬颊为 0.040、0.088、0.068 毫米。误差只针对投影、缩放后的拟合目标。在 0.5 毫米网格上分别检查中性、满幅微笑、满幅抬颊和两者叠加，单独位移场的平面雅可比行列式均为正。最终嘴唇和眼睑仍需结合其余动画在游戏里检查。

## 复现

下载上方原始压缩包即可，无需解压。脚本核对 SHA-256 `d93910584d2a15521fe60397b7fa8020c036a015f7ca89c777d8aabb3ea7efc3`。生成阶段依赖 Python、NumPy 和 SciPy，已用 NumPy 2.3.5 与 SciPy 1.18.1 验证。正常游玩无需这些依赖。

```sh
python3 pipeline/bake_grin.py /path/to/colin_shape_data.zip scan_grin.gdshaderinc
```

输出为 Godot 着色器函数，依赖 `portrait.gdshader` 中的 `mound`。坐标使用毫米，输入为横向距离绝对值和高度。返回向外、向上、向后的位移，调用方按左右脸方向恢复横向符号，并套用面部正面遮罩。
