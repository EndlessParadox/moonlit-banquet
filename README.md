# 魔女夜宴 · 月蚀之塔

《魔女夜宴》是一款单人离线 3D 自走棋。招募 30 位魔女，在 7 × 6 棋盘上布阵，组合六大阵营与四种职业的羁绊，挑战 12 层月蚀之塔。

[**下载 Windows x64 免安装版（v1.2，约 288 MiB）**](https://github.com/EndlessParadox/moonlit-banquet/releases/download/v1.2/Moonlit-Banquet-Windows-x64.zip)　·　[版本说明与校验值](https://github.com/EndlessParadox/moonlit-banquet/releases/tag/v1.2)　·　[下载 Godot 工程源码](https://github.com/EndlessParadox/moonlit-banquet/archive/refs/heads/main.zip)

- **直接试玩**　完整解压 Windows 版，双击 `魔女夜宴.exe`。请将同名的 `.pck` 文件保留在旁边，无需安装 Godot。
- **编辑工程**　解压源码或克隆仓库，用标准版 Godot 4.8 导入 [game/project.godot](game/project.godot)，等待资源导入完成后按 F5。

Windows 成品通过 [GitHub Releases](https://github.com/EndlessParadox/moonlit-banquet/releases) 分发。公开链接可以直接分享。源码包含模型、原始图像、生成工具和导出配置。引擎、导出模板、本地存档、独立设定集和 `dist/` 在仓库之外。

[数值、角色出装与全部配方](数值与配装.md)　·　[操作说明](source/windows/玩法说明.txt)　·　[测试结果](验证记录.md)

![潮汐刺客鲛月在左翼，金圈标出开战后的落点](source/art/preview/board.png)

## 第一局怎么打

1. 选择星灯难度和灰烬契约。蕾奥娜挡在前排，琥珀在后排。首店买茜拉凑齐三灰烬，或先买刺梨组成双守誓。
2. 点选或拖动刺客，查看首跳落点和目标。把刺客放在左右两翼试试。月辉格能让站在上面的魔女多带 25 点初始法力。
3. 按 **B** 打开工坊。开局有两件随机散件，可以先穿着过渡。按 **空格** 开战，**Tab** 调整速度，**V** 换边，**C** 切换跟随特写。
4. 三张同名同星卡自动合成一张高星卡，最高三星。只有上阵的不同魔女提供羁绊。选择遗物，保住烛火，击败第 12 层的蚀月女皇。

## 推荐装备

每位魔女都有三件优先推荐的装备，共 90 条推荐理由。按 **G** 进入图鉴，悬停在装备上即可查看配方、属性，以及它和技能或被动的配合。招募前也能在卡牌提示里看出装顺序。

- **按人选装备**　备战时选中魔女，按 **B**，点顶部推荐卡或按 **1 / 2 / 3** 直达配方。卡片会显示缺少的散件、能否合成，以及已有成装和穿戴情况。
- **按装备选人**　选中配方，中栏会提示可穿戴的合适队员。点击只切换人选并保留配方。已有成装可以直接穿，散件会留在背包。
- **换装**　点击已穿戴的物品免费卸下。每人最多穿三件，同名成装限一件。两件散件可以合成一件进阶装备，合成后无法拆解。出售魔女返还全部装备，升星会把多余和重复的成装送回背包。

例如鲛月优先考虑 **无声匕首 → 穿影针 → 残月镰**。匕首强化落地首刀，穿影针在击杀后回蓝提速，残月镰放大低血量目标受到的伤害。全程最多合出七件进阶装备，主力和前排可以先各做一件。

![工坊示例，已穿无声匕首，可合成穿影针或残月镰](source/art/preview/workshop.png)

两张实机截图使用演示阵容，便于同时查看跳跃和合成。正常开局为两位魔女、两件散件。

## v1.2 阵容与战斗

六个阵营各 5 人，1 至 4 费各有 8、8、7、7 人。灰烬、辉月、森语、暮鸦各增加一人，新增潮汐与星砂。每个阵营都有守誓、咒术、猎星和灵药。

| 阵营 | 2 / 3 / 4 / 5 人 | 职业 | 2 / 4 / 6 人 |
| --- | --- | --- | --- |
| 灰烬 | 灰烬成员普攻点燃敌人 | 守誓 | 开场获得护盾，保护相邻友军 |
| 辉月 | 开场和每 4 秒回复法力 | 咒术 | 施法引发范围回响 |
| 森语 | 每 3 秒治疗两名虚弱友军 | 猎星 | 每第三次普攻追加一箭 |
| 暮鸦 | 增加对半血以下敌人的伤害 | 灵药 | 每名友军首次低于 40% 生命时急救 |
| 潮汐 | 开场 8 秒全队加攻速 | | |
| 星砂 | 每 3 秒增加全队伤害，最多 5 层 | | |

**妮克丝、茜拉、朔音、鲛月、莎莉** 是近战刺客，保留原职业羁绊。开局优先找同侧后排，多人跳跃会预留落点。3、4 费的 14 位魔女各有一个专属被动。战后可查看暴击、跳跃和被动触发次数。

<details>
<summary>展开全员图鉴，按阵营查看 30 位魔女</summary>

![30 位魔女的实机模型、阵营和职业](source/art/preview/roster.png)

</details>

## 模型与动作

- 在游戏里按 **G** 查看图鉴。按 **Z** 看面部表情，用 **Q / E** 切换左右 35°。按 **X** 看动作，**P** 暂停，逗号和句号逐帧查看。Windows 包也提供 `面部表情.cmd` 和 `动作演示.cmd`。
- 图鉴中用 **1 / 2 / 3** 看正面、侧面和背面，**Tab** 在实机模型、全身三视图和建模参考之间切换。原 16 位另有原画，新 14 位使用实机正交图。
- 每个 GLB 含骨骼、蒙皮、材质和八段动作，分别是待机、移动、普攻、施法、受击、倒下、胜利和登场。表情、描边、法阵、弹道和武器轨迹由游戏实时驱动。帽、角和发饰不计入三头身比例。
- 独立美术包解压后打开 `index.html`，默认查看 25 号鲛月。可查 30 人的模型、三视图、表情、战术资料、动作演示及 72 秒全员影片。原 16 人保留历史脸型对照。详见[图版说明](source/art/阅读说明.txt)。

## 运行与存档

成品离线运行。遇到显卡兼容问题可双击 `兼容模式.cmd`。**F1** 查看指南，**F11** 全屏，**M** 切换音效。游戏含操作与战斗音效，无背景音乐。

请在可写目录中完整解压。Windows 版优先使用可执行文件旁边的 `saves`，编辑器使用与 `game` 同级的 `saves`。若目录不可写，会尝试 `%APPDATA%/MoonlitBanquet/saves`。从 1.1 升级前请先备份整个存档文件夹，1.2 会按旅程进度补发散件，旧版程序无法读取升级后的存档。

## 工程结构

| 路径 | 内容 |
| --- | --- |
| game/scene/main.tscn | 入口场景 |
| game/code/codex.gd | 魔女、技能、费用、羁绊和遗物的共享数据 |
| game/code/run.gd、storage.gd | 招募、布阵、升星、经济、关卡和存档 |
| game/code/battle.gd、passives.gd | 每秒 20 次固定步进的格子寻路、刺客跳跃、战斗与被动 |
| game/code/equipment.gd、loadouts.gd、workshop.gd | 装备属性与配方、角色推荐与工坊界面 |
| tools/game_data.mjs、handbook.mjs | 从游戏数据生成图鉴资料和配装手册 |
| game/code/stage.gd、puppet.gd、figure.gd | 3D 相机、模型、材质与棋盘远景的细节等级 |
| game/code/motion.gd、spellwork.gd、follow.gd | 骨骼播放、命中同步、技能效果与战斗特写 |
| game/code/canvas.gd、session.gd、effects.gd、menu.gd、hud.gd、main.gd | 界面绘制、输入与游戏流程 |
| game/art、game/models、game/materials | 原画、图鉴、表情贴图、模型和着色器 |
| tools/face.mjs、expansion.mjs、detail.mjs、insignia.mjs、witches.mjs | 面部材质与轮廓、发型、衣装、配件及武器生成 |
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

传入 -RebuildModels 将重新绘制面部矢量材质，生成着色贴图并重建 30 份 GLB。完整渲染包括六个动态转台和 30 份个人动作 WebP。已有完整归档、仅修改静态图版时可传入 -SkipTurntables -SkipActions。工具按 00 至 29 编号，归档对应 01 至 30。

另加 -WithFilm -FFmpeg 'F:\路径\ffmpeg.exe' 可生成带六个阵营章节的无声 MP4。需要带 libx264 的 FFmpeg，本地工作目录下预留至少 18 GiB 临时空间。脚本解码视频并核对 2,160 帧后清除本次的临时帧。编解码器不在工程包内。单独生成视频时运行 tools/film.ps1，再运行 node tools/catalog.mjs 更新网页入口。

source/art/jaw 保存原 16 位魔女收窄下颌前的等比例实机渲染。face_review.gd 使用 archived 参数可以将新模型与这组原始记录对照。

```powershell
# 只调试瑟琳的头部和面部图版
& $engine --path game --script res://tools/heads.gd -- 5
& $engine --path game --script res://tools/closeups.gd -- 5
& $engine --path game --script res://tools/face_review.gd -- archived 5
& $engine --path game --script res://tools/expressions.gd -- 5
& $engine --path game --fixed-fps 30 --script res://tools/actions.gd -- 5
```

## 测试与导出

在工程根目录执行下列命令。整局测试使用独立测试状态，截图输出到 previews。规则测试覆盖存档损坏恢复和 216 场模拟战斗。配装测试另外运行 360 场战斗。战斗统计脚本支持 simple、picks、bare 等参数，详见[验证记录](验证记录.md)。Windows 导出需要安装匹配 Godot 4.8 的导出模板。

```powershell
& $engine --path game --headless --editor --import
& $engine --path game --headless --script res://tests/rules.gd
& $engine --path game --headless --script res://tests/expansion.gd
& $engine --path game --headless --script res://tests/loadouts.gd
& $engine --path game --headless --script res://tests/rig.gd
node tools/handbook.mjs
node tools/motion_audit.mjs all
& $engine --path game --headless --script res://tests/balance.gd -- 20 picks
& $engine --path game --audio-driver Dummy --disable-vsync --resolution 1600x900 -- --verify-build
New-Item -ItemType Directory -Force -Path dist, dist/licenses | Out-Null
& $engine --path game --headless --export-release 'Windows Desktop' (Join-Path $PWD 'dist/魔女夜宴.exe')
Copy-Item -Path 'licenses/*.txt' -Destination dist/licenses
Copy-Item -Path 'source/windows/*' -Destination dist
```

安装 Python 3.10 或更高版本后，可运行 `python tools/package.py` 生成并逐文件校验 Windows 包、美术包与源码包，也可以指定单个目标 win、art 或 source。若已安装带有 WebP 支持的 Pillow，可用 `python tools/inspect_art.py` 逐帧解码所有转台、个人动作并检查 PNG 完整性。仓库根目录的 [SHA-256 校验表](https://github.com/EndlessParadox/moonlit-banquet/blob/v1.2/发布校验_SHA256.txt) 对应本次本地生成的三个包。GitHub 自动生成的源码快照与本地工程包采用不同的压缩格式及目录结构。

## 引擎与字体

- 编辑器使用 [Godot 4.8 标准版](https://godotengine.org/download/windows/)。引擎与所含组件的许可见 [Godot LICENSE](licenses/Godot-LICENSE.txt) 和 [Godot COPYRIGHT](licenses/Godot-COPYRIGHT.txt)。
- 标题使用 [马善政毛笔楷书](https://github.com/google/fonts/tree/main/ofl/mashanzheng)。[SIL Open Font License](licenses/MaShanZheng-OFL.txt) 随包附带。正文调用系统中文字体。
- 本项目的角色设定图、封面及远景使用图像生成工具创作。实机角色和敌方棋子由项目内的程序生成，实机三视图直接从 Godot 的正交相机输出。
