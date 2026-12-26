# 蓝色大军 · Crowd Sprint

![Godot 4.8](https://img.shields.io/badge/Godot-4.8-478cbf) ![License MIT](https://img.shields.io/badge/License-MIT-green)

从一个蓝色小人开始，带领千人大军冲过终点！《蓝色大军》是一款用 Godot + GDScript 开发的 3D 单机竖屏数字增殖跑酷小游戏，目前处于试玩开发阶段。

A portrait-mode, offline 3D crowd-multiplication runner built with Godot and GDScript.

## 🎮 试玩

**[下载 Android 试玩包 v0.3](https://github.com/Liang660/CrowdSprint/releases/tag/v0.3.0)**

- Android 7.0+（ARM 32/64 位）。
- 此版本为调试签名测试包，非应用商店正式版本；手机真机兼容性仍待反馈。
- Windows 可安装 Godot 4.8，导入本仓库的 `project.godot` 后按 F5 试玩。
- 单指横向拖动、鼠标左键拖动，或键盘 A/D、方向键控制队伍横移。

## 玩法

- 比较动态生成、显示后固定的算式门；加减乘除与复合运算改变队伍人数。
- 红蓝逐人抵消，固定尖刺、移动陷阱只扣实际接触的角色。
- 救援绿色小人，躲避巡逻红军；幸存者平滑重组队形。
- 五个关卡。通过终点后自动攻击 Boss，左右滑动躲避三种预警攻击。
- 暂停、重开、离线最高纪录；游戏不申请联网权限。

## 实际试玩截图

| 算式门与跑酷 | Boss 战 |
|:---:|:---:|
| <img src="docs/screenshots/runner.png" width="270" alt="跑酷玩法实机截图"> | <img src="docs/screenshots/boss.png" width="270" alt="Boss 战实机截图"> |

## 开发

1. 安装 [Godot Engine 4.8](https://godotengine.org/download/)。
2. `git clone https://github.com/Liang660/CrowdSprint.git`
3. 在 Godot 项目管理器导入 `project.godot`，使用 Compatibility 渲染器。
4. 按 F5 运行。

| 文件 | 用途 |
| --- | --- |
| `project.godot` | 竖屏、输入、渲染配置 |
| `main.tscn` / `main.gd` | 游戏入口、关卡数据、碰撞、Boss、界面 |
| `export_presets.cfg` | Android APK 导出配置（不含凭据） |
| `docs/screenshots/` | 实际游戏截图 |

关卡与机关定义见 `main.gd` 中的 `GATE_Z`、`ENEMIES`、`TRAPS`、`RESCUES`；算式规则见 `_gate_pair`、`_apply_equation`；逐人判定见 `_red_contacts`、`_trap_contacts`。

### 自动测试

```sh
godot --headless --editor --path . --import --quit
godot --headless --path . -- --verify
```

已在 Windows Godot 4.8 上验证五关、五次 Boss 战、队形重组、锁门、复合算式、逐人抵消、陷阱、救援和失败重开。Android APK 已通过签名及包结构检查，尚未完成 Android 真机测试。

### Android 导出

安装对应版本的 Godot 导出模板及 Android SDK/JDK，参考 [Godot 官方安卓导出说明](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)。配置本机路径后：

```sh
mkdir build
godot --headless --path . --export-debug Android build/CrowdSprint.apk
```

请勿提交本地签名密钥或 Android SDK。

## 参与贡献

欢迎提交 Issue 和 Pull Request，尤其是移动端兼容性、性能、关卡设计与手感反馈。报 Bug 时请附上系统、Godot/游戏版本、重现步骤以及截图。

## 许可证

项目原创代码和资产采用 [MIT License](LICENSE)。Godot Engine 本身及其第三方组件遵循各自的许可证，详见 [Godot 许可](https://godotengine.org/license/) 和 [第三方声明](THIRD_PARTY_NOTICES.md)。
