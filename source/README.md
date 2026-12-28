# 凌水 · 晚点名　开发者入口

**[七个人物的试镜照](https://crx16888.github.io/lingshui-roll-call/portraits/cast.html)**　·　[三位主角的新旧对照](https://crx16888.github.io/lingshui-roll-call/portraits/)

林夏、沈弦、许棠与赵原、小舟、玩家和售卖员都换了新面孔。每个人有独立的眼型、唇形与脸部轮廓。这次也重做了角膜反光、嘴角和面颊联动。七个人物均为虚构，肤色和五官纹理由 ImageGen 生成。

这是 0.13.0《镜头之外》公开体验版的 Godot 4.8 工程。只想玩，可以去 [在线试玩](https://crx16888.github.io/lingshui-roll-call/) 或 [下载桌面包](https://github.com/crx16888/lingshui-roll-call/releases/tag/v0.13.0)。

- [项目背景、设计决定和续做任务](CONTEXT.md)
- [地图覆盖与场景来源](ASSETS.md) · [建模与烘焙流程](pipeline/BUILD.md) · [许可清单](licenses/署名与许可.txt)
- [验证范围和已知问题](TESTING.md) · [冬季回归命令](verification/winter_qa.md) · [旧版记录](verification/release-0.2.json)

## 冬季篇《考完见》

标题页按 K，再选数字。也可在启动命令后追加 `-- --winter=8` 等参数。

| 按键 | 网页入口 | 内容 |
| --- | --- | --- |
| K → 8 | [镜头之外](https://crx16888.github.io/lingshui-roll-call/play/?winter=8&voice=zh) | 自由镜头从沈弦特写开始，不写任务进度 |
| K → 7 | [风从海上来](https://crx16888.github.io/lingshui-roll-call/play/?winter=7&voice=zh) | 摄影展任务、选片、邀请和合影 |
| K → 6 | [考完去看海](https://crx16888.github.io/lingshui-roll-call/play/?winter=6&voice=zh) | 在星海湾听浪和拍照 |
| K → 1–5 | [从第一教学馆开始](https://crx16888.github.io/lingshui-roll-call/play/?winter=1&voice=zh) | 五章冬季主线 |

自由镜头开场自动播放沈弦的闭唇浅笑。**R** 播放完整的回眸和露齿笑，**V** 试台词，再按一次中断。沈弦的试镜短句、桥边自我介绍和接受邀请的回应都按字编排口型，三处均无配音。

**G** 切换沈弦风衣与长裙，空格走动或停下（自动换回风衣），Tab 换人，Q / E 环绕，F 变焦，Y 换表情，B 开关景深，J 保存照片，Esc 回章节。景深需选「均衡」或「精细」画质。摄影展任务中空格用于选片。

[冬季篇交接](WINTER.md)列出输入、任务和脚本入口。[素材清单](ASSETS.md#冬季扩展篇)记录角色与场景来源。沈弦的脸、发际线、头颈、身形和长裙均取材于[同一组全身扫描](pipeline/BODY_SOURCES.md)。改动角色请看[人物制作与重建](pipeline/faces.md)。使用随项目提供的数据时，安装 NumPy、SciPy 后可运行 `python3 pipeline/winter_friends.py` 重新烘焙，游戏运行和导出无需重建。

[面捕曲线](pipeline/FACE_SOURCES.md)、[笑容形变](pipeline/SMILE_SOURCES.md)和[步行动捕](pipeline/WALK_SOURCES.md)有各自的来源与生成脚本。沈弦的逐字口型见 [shen_diction.gd](game/winter/shen_diction.gd)，更改对白时需同步检查 [exhibit.gd](game/winter/exhibit.gd) 和 [verify_winter.gd](game/winter/verify_winter.gd)。另见[实景取材](PLACES.md)。

## 最快启动

使用独立的 [**Godot 工程压缩包**](https://github.com/crx16888/lingshui-roll-call/releases/download/v0.13.0/GodotProject-0.13.0.zip) 时，完整解压后，在 Godot 4.8 标准版中导入 `game/project.godot`，等待资源导入，按 F5 运行。大地图已经还原。无需下载 Blender 模型、原始录音、额外字体或付费服务。

从 GitHub 获取源码时，请使用 [完整 main 分支 ZIP](https://github.com/crx16888/lingshui-roll-call/archive/refs/heads/main.zip) 或下面的命令。首次打开编辑器前，运行随附脚本，从同一份仓库的 `docs/play/data/` 还原 21 个完整地图文件。该步骤使用 Python 3.9 及以上版本的标准库，仅在本机读取文件。项目与网页版共用同一份大型场景数据。

```sh
git clone --depth 1 https://github.com/crx16888/lingshui-roll-call.git
cd lingshui-roll-call/source
python3 prepare_maps.py
godot --editor --path game
```

Windows 上也可以在仓库的 `source` 目录运行 `py -3 prepare_maps.py`，然后用图形界面导入项目。若已修改本地地图，脚本会提示冲突，请先备份自己的改动。保留仓库中的 docs/play/data，地图还原脚本会校验分块。

## 复现玩法检查

以下命令以当前目录为工程根目录，需能在命令行调用 Godot。也可用完整程序路径代替 `godot`。首次导入需要一些时间。

```sh
godot --headless --path game --import
python3 pipeline/assetcheck.py
godot --headless --path game --quit-after 2500 -- --winter-checks
godot --headless --path game --quit-after 1300 -- --checks
godot --headless --path game --quit-after 1300 -- --qa --languages
godot --headless --path game --quit-after 9000 -- --sequence
```

日志中应依次出现 `RESULT WINTER`、`RESULT CHECKS`、`RESULT TUNER`、`RESULT SEQUENCE`。冬季自检共 206 项，原作基础自检共 82 项。分支和行走检查另见[冬季回归测试](verification/winter_qa.md)。验证脚本隔离玩家存档。普通模式下运行 `godot --path game -- --voice=yue` 可直接选择粤语，另有 `zh`、`db`、`sc`。

## 导出

安装与编辑器版本匹配的导出模板。项目已配置 macOS、Windows、Linux 和 Web。下列示例使用 Bash，Windows 用户可直接在编辑器的「项目 → 导出」中操作。导出目录应位于 `game/` 外。

```sh
mkdir -p build/Windows-x64 build/Linux-x64 build/macOS-Universal build/web
godot --headless --path game --export-release Windows "$PWD/build/Windows-x64/Lingshui.exe"
godot --headless --path game --export-release Linux "$PWD/build/Linux-x64/Lingshui.x86_64"
godot --headless --path game --export-release macOS "$PWD/build/macOS-Universal/凌水·晚点名.app"
godot --headless --path game --export-release Web "$PWD/build/web/Lingshui.html"
```

- Windows 和 Linux 需保留同目录的 `Lingshui.pck`。正式分发前，在有相应工具的电脑上处理应用图标、签名和许可。Windows 体验包另用 rcedit 写入游戏图标和版本信息。编辑器直接导出的图标可能不同。
- 在 macOS 上，`GODOT_BIN="$(command -v godot)" ROLLCALL_WORK="$PWD/build" bash pipeline/package.sh` 会附带署名并生成临时签名的 `build/tmp/Lingshui.app`。完成本机分发检查后，可将此应用复制到对应的 `build/macOS-Universal/`，替换前请保留所需的旧构建。
- `python3 pipeline/zip_release.py build build/zips` 将三种已导出构建整理成离线包并写入 SHA-256 文件。该脚本需要 Python 3.11 或更新版本。
- 网页版分两步。先导出上述 Web 模板，再执行 `python3 pipeline/pack_web.py build/web build/site/play` 生成自定义载入页、校验清单和数据分块。新项目用新目录，避免覆盖已发布站点。运行 `python3 -m http.server 8080 --bind 127.0.0.1 --directory build/site` 后访问 `http://127.0.0.1:8080/play/`。直接用文件管理器打开 HTML 会受浏览器安全限制。运行时需要 WebGL 2、WebAssembly、Web Crypto 和 gzip 解压流。
- 公开仓库的 `docs/` 还包含分享站、环视图和音频试听。在仓库根目录运行 `python3 -m http.server 8080 --bind 127.0.0.1 --directory docs` 可预览全站。修改大地图后，重新生成对应地图和分块，验证两个版本的相同场景，再提交。
