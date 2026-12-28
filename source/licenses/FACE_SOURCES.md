# 真人面部动作的来源与复现

## 原始记录

游戏采用 Alexandre Donciu-Julin 的 [LiveLinkFace CSV Retarget for MotionBuilder](https://github.com/alexdjulin/LiveLinkFace-CSV-Retarget-For-Motionbuilder/tree/6492a4a14721ed2c080ae739f453dc667d580f16) 所附两份 [Live Link Face 面部动作样本](https://github.com/alexdjulin/LiveLinkFace-CSV-Retarget-For-Motionbuilder/tree/6492a4a14721ed2c080ae739f453dc667d580f16/anim)。[上游 MIT 许可](https://github.com/alexdjulin/LiveLinkFace-CSV-Retarget-For-Motionbuilder/blob/6492a4a14721ed2c080ae739f453dc667d580f16/LICENSE) 原文附在下方。

只使用 CSV 中的动作曲线。没有使用上游的 FBX、角色、骨骼、映射、图像或任何音频。两份记录属于表情活动范围演示，文件中没有头部转动数据变化或台词文本。它们能提供表情转换、眼部运动和唇形变化，不能证明某段动作与某句中文对白对应。下列片段名按数值变化和游戏用途命名，并非对原演员情绪或所说内容的标注。

| 文件 | 采样行数 | SHA-256 |
| --- | ---: | --- |
| [alex_rom_3.csv](https://raw.githubusercontent.com/alexdjulin/LiveLinkFace-CSV-Retarget-For-Motionbuilder/6492a4a14721ed2c080ae739f453dc667d580f16/anim/alex_rom_3.csv) | 4,030 | `424bf902b436ee7bcb6dc5ef722e13348cd995e7f6d2e510abdebedfcf1b74f6` |
| [alex_rom_4.csv](https://raw.githubusercontent.com/alexdjulin/LiveLinkFace-CSV-Retarget-For-Motionbuilder/6492a4a14721ed2c080ae739f453dc667d580f16/anim/alex_rom_4.csv) | 3,809 | `985a5699f1384e41155480b32353d53a8851c9dc7598acf3c26187a8dadfb317` |

## 采样与重定向

每份 CSV 在时间码和通道数之后有 61 个通道。原始时间码每秒有 60 个刻度，相邻采样通常相差两个刻度。以各自文件的第一行数据为零点，按实际时间码取样，每秒输出 30 个采样，遇到缺失帧线性补间。起止时间均按秒计，表中四舍五入，脚本保留了精确的取样位置。

| 游戏片段 | 原始记录 | 开始 | 结束 | 采样数 | 主要观察点 |
| --- | --- | ---: | ---: | ---: | --- |
| smile | 4 | 8.467 | 12.200 | 113 | 嘴角先抬起，脸颊跟随，眨眼后逐渐放松 |
| soft | 3 | 112.967 | 116.967 | 121 | 小幅抬起嘴角，眼睛转向，嘴角左右有差异 |
| laugh | 3 | 128.533 | 132.567 | 122 | 眯眼、张口、合唇，随后嘴角回落 |
| rest | 4 | 64.500 | 68.900 | 133 | 小幅注视变化和一次眨眼 |
| look | 4 | 116.700 | 119.300 | 79 | 侧看、眨眼、回看 |
| blink | 3 | 2.267 | 2.833 | 18 | 一次较完整的闭眼和复位 |
| speech | 4 | 41.200 | 46.100 | 148 | 类似发音的连续开合与圆唇 |

两侧嘴角和眼睑分别保留。抬颊、眯眼、唇峰、压唇等通道先按两侧均值处理，再调整零位与幅度。开口量取下颌张开与嘴唇闭合之差，限制在 0 到 1 之间。眼睑开合减去下视造成的部分遮挡。双眼方向取均值，以该片段内注视参考区间的中位数校正相对视线，闭眼期间由前后可见视线补间。输出每帧 17 个值，以 1/4096 为单位存储，共 734 个采样。游戏中的实际幅度和时序还会随角色状态与台词调整。

## 重建

游戏已附烘焙好的曲线。仅需在重新烘焙时下载上面的两份 CSV，按原名保存到同一目录。使用 Python 3.9 或更新版本的标准库，在工程根目录运行下列命令。脚本会在读取时核对散列。

```sh
python3 pipeline/bake_face.py /path/to/anim game/winter/face_samples.gd
```

## MIT 许可原文

```text
MIT License

Copyright (c) 2021 Alexandre Donciu-Julin

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
