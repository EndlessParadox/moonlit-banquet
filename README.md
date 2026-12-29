# 魔女夜宴 · 月蚀之塔

《魔女夜宴》是一款单人离线 3D 自走棋。16 位魔女分属 4 大阵营和 4 种职业。玩家在 7 × 6 棋盘的后半区布阵，选择遗物，挑战 12 层月蚀之塔。

[**下载 Windows x64 免安装版（v1.1，206 MiB）**](https://github.com/EndlessParadox/moonlit-banquet/releases/download/v1.1/Moonlit-Banquet-Windows-x64.zip)　·　[版本说明与校验值](https://github.com/EndlessParadox/moonlit-banquet/releases/tag/v1.1)　·　[下载 Godot 工程源码](https://github.com/EndlessParadox/moonlit-banquet/archive/refs/heads/main.zip)

- **直接试玩**　完整解压 Windows 版，双击 `魔女夜宴.exe`。请将同名的 `.pck` 文件保留在旁边，无需安装 Godot。
- **编辑工程**　解压源码或克隆仓库，用标准版 Godot 4.8 导入 [game/project.godot](game/project.godot)，等待资源导入完成后按 F5。

Windows 成品通过 [GitHub Releases](https://github.com/EndlessParadox/moonlit-banquet/releases) 分发。源码中不含 `dist/`、本地引擎、存档和独立设定集。以下根目录快捷脚本和离线预览链接需要对应的本地文件。

## 先看脸型和动作

- **面部表情.cmd** 直接打开瑟琳的面部近景。用 Q 和 E 查看左右 35°，也可以左右拖动。点击表情定格，按 P 轮播。方向键或滚轮换人，保持同一视角和表情。
- **动作演示.cmd** 从普攻开始自动连播。选择一段动作即可循环。拖时间轴或用逗号、句号逐帧查看。P 暂停，R 切换速率，B 切换 38° 棋盘视角。
- 游戏内按 **G** 打开图鉴，**Z** 查看表情，**X** 回到动作页。数字 1、2、3 分别观察正、侧、背面。按空格施法。Tab 切换实机模型、原画三视图和建模参考。
- 战斗中按 **C** 或点击下方统计中的己方头像，可在右侧跟随当前角色。点击特写切换面部与全身。该镜头直接观察场上的骨骼和动作，与游戏一起暂停。按 C 可回到施法记录。
- 完整目录下运行 **角色设定集.cmd** 或打开 [离线设定集](archive/index.html)。独立美术包请完整解压后打开 index.html。默认显示 06 瑟琳的修前与修后。方向键换人，0 查看脸型，9 播放动作，E 查看六种表情，1 至 8 查阅设计稿、头部与全身三视图、透明图、转台和特写。详见 [图版说明](source/art/阅读说明.txt)。

靴底为零点，下颏位于 Y = 2，颅顶位于 Y = 3。帽、角、发饰另计。角色通过调整下颌截面和侧面曲线保留饱满脸颊，收窄嘴角两侧并磨圆下巴，眼位和三头身比例不变。16 份同角度对照使用修订前留存的实机画面和最终网格渲染。

每份 GLB 含 28 到 31 根骨骼、蒙皮权重、静态五官贴图、顶点色和 8 段骨骼动作。Idle 为待机，Run 为原地步态，Attack 为普攻，Cast 为施法，Hit 为受击，Defeat 为倒下，Victory 为胜利，Entry 为登场。外部查看器需要选择动画片段。动作中的眼睑、表情、描边、法阵、弹道和武器轨迹由游戏控制，完整效果见 [48 秒实机动作集](archive/全员动作展示.mp4) 与个人 WebP。

## 运行

- 在完整工作目录双击 **开始游戏.cmd**，或直接运行 **dist/魔女夜宴.exe**。Windows 免安装包要先完整解压，保留同目录下同名的 .pck 文件。遇到显卡兼容问题可运行 **兼容模式.cmd**。
- 双击 **打开工程.cmd**，或用标准版 Godot 4.8 导入 **game/project.godot**，等待导入完成后按 F5。已在工作目录的 Godot 文件夹放置便携编辑器及 Windows x86_64 导出模板。
- 独立工程包包含代码、模型、原始图像、生成工具和导出配置。引擎、导出模板、导入缓存、存档、预览图和生成的发布文件单独存放。解压工程包后可用自己的 Godot 4.8 直接打开 game/project.godot，不需要先重新建模。
- 运行时无需联网。成品优先将存档写入可执行文件旁的 saves。编辑器运行时使用和 game 同级的 saves。若目录不可写，会尝试 %APPDATA%/MoonlitBanquet/saves。建议在非系统盘的可写目录运行。

## 玩法与羁绊

首次游玩建议选择星灯难度和灰烬小队。让蕾奥娜挡在前排，琥珀与星弦从后排输出。月辉格让魔女开场额外获得 25 点法力。手中有 3 张同名同星卡时自动合成，上限三星。只有上阵的不同魔女参与羁绊统计。

| 羁绊 | 生效人数 | 效果 |
| --- | --- | --- |
| 灰烬 | 2 / 3 / 4 | 阵营成员通过普攻点燃敌人 |
| 辉月 | 2 / 3 / 4 | 全队开场和每 4 秒获得法力 |
| 森语 | 2 / 3 / 4 | 每 3 秒治疗生命比例最低的两名友军 |
| 暮鸦 | 2 / 3 / 4 | 全队对生命低于一半的敌人造成额外伤害 |
| 守誓 | 2 / 4 | 开场获得护盾并保护邻近友军 |
| 咒术 | 2 / 4 | 施法时在目标周围触发回响 |
| 猎星 | 2 / 4 | 每第 3 次普攻追加追踪箭 |
| 灵药 | 2 / 4 | 每位友军首次降至 40% 生命以下时获得急救 |

按 F1 查看指南。空格开战或暂停，Tab 调节战速，V 切换战斗镜头，F11 全屏，M 切换音效。详见 [完整操作说明](source/windows/玩法说明.txt)。本版有程序生成的操作和战斗音效，无背景音乐。

## 工程结构

| 路径 | 内容 |
| --- | --- |
| game/scene/main.tscn | 入口场景 |
| game/code/codex.gd | 魔女、技能、费用、羁绊和遗物的共享数据 |
| game/code/run.gd、storage.gd | 招募、布阵、升星、经济、关卡和存档 |
| game/code/battle.gd | 每秒 20 次固定步进的格子寻路与战斗 |
| game/code/stage.gd、puppet.gd、figure.gd | 3D 相机、模型、材质与棋盘远景的细节等级 |
| game/code/motion.gd、spellwork.gd、follow.gd | 骨骼播放、命中同步、技能效果与战斗特写 |
| game/code/canvas.gd、session.gd、effects.gd、menu.gd、hud.gd、main.gd | 界面绘制、输入与游戏流程 |
| game/art、game/models、game/materials | 原画、图鉴、表情贴图、模型和着色器 |
| tools/face.mjs、detail.mjs、insignia.mjs、witches.mjs | 面部材质与轮廓、发型、衣装、配件及武器生成 |
| tools/shape.mjs、bake.mjs、polish.mjs | glTF 网格、材质标记与顶点遮蔽计算 |
| tools/heirloom.mjs、accessories.mjs | 武器、道具与职业配件 |
| tools/skeleton.mjs、motion.mjs、solvers.mjs | 骨骼、蒙皮、动作、关节和衣摆修正 |
| source/art、source/facial | 设计提示词、离线设定集模板和面部矢量源文件 |
| game/tools | 正交三视图、特写、表情、转台与实机动画渲染 |
| game/tests、game/code/verification.gd | 规则、平衡和游戏操作测试 |

## 重建美术

工程包直接包含可运行资源。若要再次输出图版，在工程根目录使用 PowerShell 7 和 Node.js 22 或更新版本。脚本不依赖 npm 包。渲染图版需要图形设备。完整工作目录可省略 -Godot 参数，独立工程包应传入自己的 Godot 控制台程序路径。重建会覆盖对应生成文件，请先保留手工修改。

```powershell
$engine = (Resolve-Path -LiteralPath '.\Godot\Godot_v4.8-stable_win64_console.exe').Path
.\tools\rebuild-art.ps1 -Godot $engine
```

传入 -RebuildModels 将重新绘制面部矢量材质，生成着色贴图并重建 16 份 GLB。完整渲染包括四个动态转台和 16 份个人动作 WebP。已有完整归档、仅修改静态图版时可传入 -SkipTurntables -SkipActions。工具按 00 至 15 编号，归档对应 01 至 16。

另加 -WithFilm -FFmpeg 'F:\路径\ffmpeg.exe' 可生成带四个阵营章节的无声 MP4。需要带 libx264 的 FFmpeg，本地工作目录下预留约 12 GiB 临时空间。脚本解码视频并核对 1,440 帧后清除本次的临时帧。编解码器不在工程包内。单独生成视频时运行 tools/film.ps1，再运行 node tools/catalog.mjs 更新网页入口。

source/art/jaw 保存本次收窄下颌前的等比例实机渲染。face_review.gd 使用 archived 参数可以将新模型与这组原始记录对照。

```powershell
# 只调试瑟琳的头部和面部图版
& $engine --path game --script res://tools/heads.gd -- 5
& $engine --path game --script res://tools/closeups.gd -- 5
& $engine --path game --script res://tools/face_review.gd -- archived 5
& $engine --path game --script res://tools/expressions.gd -- 5
& $engine --path game --fixed-fps 30 --script res://tools/actions.gd -- 5
```

## 测试与导出

在工程根目录执行下列命令。整局测试使用独立测试状态，截图输出到 previews。规则测试包含存档损坏恢复和 144 场模拟战斗。战斗统计脚本可接收试验次数和 simple 参数。

```powershell
& $engine --path game --headless --editor --import
& $engine --path game --headless --script res://tests/rules.gd
& $engine --path game --headless --script res://tests/rig.gd
node tools/motion_audit.mjs all
& $engine --path game --headless --script res://tests/balance.gd -- 20
& $engine --path game --audio-driver Dummy --disable-vsync --resolution 1600x900 -- --test-campaign
New-Item -ItemType Directory -Force -Path dist, dist/licenses | Out-Null
& $engine --path game --headless --export-release 'Windows Desktop' (Join-Path $PWD 'dist/魔女夜宴.exe')
Copy-Item -Path 'licenses/*.txt' -Destination dist/licenses
Copy-Item -Path 'source/windows/*' -Destination dist
```

安装 Python 3.10 或更高版本后，可运行 `python tools/package.py` 生成并逐文件校验 Windows 包、美术包与源码包，也可以指定单个目标 win、art 或 source。若已安装带有 WebP 支持的 Pillow，可用 `python tools/inspect_art.py` 逐帧解码所有转台、个人动作并检查 PNG 完整性。发布包校验值见 **发布校验_SHA256.txt**。

## 引擎与字体

- 编辑器使用 [Godot 4.8 标准版](https://godotengine.org/download/windows/)。引擎与所含组件的许可见 [Godot LICENSE](licenses/Godot-LICENSE.txt) 和 [Godot COPYRIGHT](licenses/Godot-COPYRIGHT.txt)。
- 标题使用 [马善政毛笔楷书](https://github.com/google/fonts/tree/main/ofl/mashanzheng)。[SIL Open Font License](licenses/MaShanZheng-OFL.txt) 随包附带。正文调用系统中文字体。
- 本项目的角色设定图、封面及远景使用图像生成工具创作。实机角色和敌方棋子由项目内的程序生成，实机三视图直接从 Godot 的正交相机输出。
