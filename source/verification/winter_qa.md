# 冬篇回归测试

在 macOS 或 Linux 上安装 Godot 4.8 和 Python 3。从仓库根目录执行下列命令。首次运行会导入项目资源。

```sh
python3 verification/winter_qa.py --godot "$GODOT_BIN" --import
```

`GODOT_BIN` 指向 Godot 可执行文件。若 `godot` 已在 PATH 中，省略 `--godot "$GODOT_BIN"` 即可。资源已导入时可省略 `--import`。

- `--suite choices` 从真实游戏入口进入冬篇，测试一馆三种背题方式、食堂选项、四种饮品决定、下棋、手绘、混音、自拍、暂停与重读存档。这个套件使用就近到达。
- `--suite walk` 用游戏自动寻路逐段走完五个章节和六个日常短章，每秒模拟 45 帧。走不通时打印目标、位置和路径长度，测试失败。
- 默认运行上述两组。加 `--trace` 可查看每步任务。每组结尾应出现 `QA-END` 与 `failed 0`，进程退出码应为 0。

两个套件均用安静模式或剧情中的只收听选项。测试不评估战斗难度、真实帧率或美术质量。选项测试会在空白临时目录读写专用存档，结束后清理。启动器隔离 HOME、CFFIXED_USER_HOME 和 XDG 目录。脚本在进入游戏前再次检查 Godot 的用户目录和存档路径，发现未隔离或已有存档就退出。
