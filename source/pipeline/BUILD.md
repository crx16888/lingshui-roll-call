# 离线资源与构建说明

**要导出游戏，直接使用 [项目说明里的打包命令](../README.md)。** 独立工程包已含所有可运行资源。克隆仓库时请先运行 `python3 prepare_maps.py`。下面记录重做模型、调整场景、复现测试所需的条件。烘焙会覆盖同名游戏资源，建议在工作副本执行。

## 工具

本版在 Apple 芯片上用 Godot 4.8 stable（引擎标识 6b1d9928d）、匹配的 macOS 导出模板、Blender 4.5.18、Apple Clang 和 Python 3.12.16 制作。Blender 使用自身附带的 Python。其余脚本使用 NumPy 2.3.5、SciPy 1.18.1、Pillow 13.0.0 和 SoundFile 0.14.0。工具请自行安装，模板版本为 `4.8.stable`。以下为原建模流程，文件路径可改为本地设置。

以下命令均从包含 `game` 与 `pipeline` 的目录执行，使用 Bash 或 zsh。迁移到新机器后可把 `W`、`B`、`G`、`P` 换成实际绝对路径。`W` 需可写。

```sh
export W="$PWD/../work"
mkdir -p "$W/downloads"
export B="$W/tools/Blender.app/Contents/MacOS/Blender"
export G="$W/tools/Godot.app/Contents/MacOS/Godot"
export P="$W/py/bin/python"
export VECLIB_MAXIMUM_THREADS=1
mkdir -p "$W/bake" "$W/previews" "$W/tmp" "$W/logs"
```

## 校园素材

源文件为 [DUT-Modeling v1.0](https://github.com/ruihong1109-ctrl/DUT-Modeling/releases/tag/v1.0) 发布的 `DUT-Lingshui-Campus.blend`，906,846,926 字节。在以下流程中保存为 `$W/downloads/campus.blend`。换机器后需另行下载，核对 SHA-256 与上游署名。脚本按这一版的集合名和坐标系提取，更换模型版本后需复核筛选逻辑。

```sh
echo "da24a3f8e2a34768cfdb73642abd50142e3c968089471c69788c9c2dcc79a527  $W/downloads/campus.blend" | shasum -a 256 -c -
```

[模型作者与地图数据授权](../licenses/署名与许可.txt) 见随包清单。原图与游戏图对照用于看模型转化前后的差异，图像角度和光照有变化。没有对校园进行现场扫描，也未测量建筑尺寸误差。

## 提取和烘焙

每个步骤都依赖前面的输出。先用 Blender 后台读取原模型，关闭联网和内嵌脚本自动执行。`raw` 生成主楼区域 2,935 条放置记录，`sky` 生成全域 18,719 条记录。两者只统计通过筛选的网格实例。

```sh
"$B" -b --factory-startup --offline-mode --disable-autoexec "$W/downloads/campus.blend" \
  --python-exit-code 1 --python "$PWD/pipeline/read_campus.py" -- "$W/bake/raw"
"$B" -b --factory-startup --offline-mode --disable-autoexec "$W/downloads/campus.blend" \
  --python-exit-code 1 --python "$PWD/pipeline/read_campus.py" -- "$W/bake/sky" --overview
clang++ -O3 -std=c++17 -dynamiclib pipeline/raster.cpp -o "$W/bake/raster.dylib"
clang++ -O3 -std=c++17 -dynamiclib pipeline/street.cpp -o "$W/bake/street.dylib"
unset LS_BRIDGE
(
  set -e
  for part in bake passable bridge stadium library overview atlas waterside lamplight details lastbus
  do
    "$P" "pipeline/$part.py"
  done
)
```

- `bake` 和 `passable` 生成主楼广场、通行区域、反射近似和采光纹理。`bridge`、`stadium`、`library` 各自构建局部地形。图书馆只开放入口层，调整了门洞和台阶，水池与大理石映像由游戏视口实时绘制。
- `overview` 调用 `groves` 和 `roam`。交付版 `overview.lsc` 共 653 个分块、7,915,432 个三角面，分批载入并按距离控制显示。另有近景树木与灌木放置点。`walk.lsc` 为 4,096 × 4,096 的单层高度与通行数据，每格 0.5 个模型米。局部坡道、窄路、低矮障碍和连通性均做了游戏化处理。
- `atlas`、`waterside`、`lamplight` 和 `details` 生成地图、湖岸、灯光位置和局部模型。`lastbus` 读取通行数据，产生六站的目标方向场。初始引导线合计 2,041.4 个模型米，玩家实际行进距离随绕行变化。

## 其他美术与音频

```sh
(
  set -e
  for part in textures creatures compact stage sports dressing carries
  do
    "$P" "pipeline/$part.py"
  done
)
```

`compact` 也会导入 `arms` 并生成另外两种武器。`dressing` 读取校园提取结果。`title.py` 可单独渲染磨损字标，依赖 `~/Library/Fonts/NotoSansCJKsc-Black.otf`。打包及运行均直接读取现有 PNG。选图缩略图随游戏提供。

`sound.py`、`compact_audio.py`、`air.py`、`waveforms.py` 用于制作音效、语音、环境循环与波形，部分步骤依赖 `$W/audio` 中未随 Git 交付的原始录音和分轨。`speech.json`、`mail.json`、`night.json` 为制作时的台词数据。`game/audio` 内的最终声音和 `voice.json` 已可直接使用。引擎和应用都不需要访问音色服务或任何私人账号。



## 公开版的附加步骤

公开版使用 `marks.py` 过滤含第三方标识的命名网格，然后重建受影响的桥区和全域资源。测试时应核对地图通行、最后一班车的方向场及桥区录音机交互。外部 Blender 原模型不包含在工程内，运行游戏只需要已烘焙的数据。

`bundle_type.py` 使用 fontTools 制作 Regular 和 Bold 两种字形子集。重做时通过 `--source` 指定包含两个原始 OTF 的目录。新增字幕后需重新检查简体、繁体和特殊字符。

`regions.py` 是方言素材的生产工具。它读入自行准备的分角色音频和时间表，进行切段、滤波、短噪声、可选音域处理、Ogg 编码与波形生成。音域处理使用 Praat-Parselmouth。现有混音和索引可以直接用于游戏，无需重新运行该脚本。运行时不访问任何合成服务。

全景由 `panoramas.gd` 使用游戏摄像机从各地点渲染。全景投影接缝、反射和天空可能与实时视口略有不同。测试和导出流程见 [开发入口](../README.md) 与 [验证记录](../TESTING.md)。
