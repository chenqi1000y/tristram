# Tristram Post Jam — 逆向源码

致敬暗黑破坏神 1（Diablo 1）的像素 Roguelite 地牢爬行游戏 **Tristram**（Ludum Dare 55 参赛作品，bippinbits 团队）的逆向恢复源码。

- 引擎：**Godot 4.3.0-stable**（Forward Plus）
- 源码：114 个 `.gd` 脚本（9388 行 GDScript）+ 104 个 `.tscn` 场景 + 42 个 `.tres` 资源
- 原始作品：https://bippinbits.itch.io/tristram

## 打开方式

用 Godot 4.3 打开本目录，导入后直接运行 `project.godot`。

## 目录结构

```
content/    # 游戏内容（英雄、怪物、地下城、城镇、战斗特效）
game/       # 入口与全局世界状态（Game.gd / GameWorld.gd）
gui/        # UI 组件
stages/     # 关卡（标题 / 村庄 / 地下城 / 结局）
systems/    # 系统（音频 / 数据 / 输入 / 关卡管理 / 本地化）
test/       # 战斗测试
```

## 逆向说明

原始发布包（`Tristram.pck` + `Tristram.exe`）中的脚本为 Godot 4.3 加密 `.gdc`，使用 GDRE Tools (gdsdecomp) v2.7.4 全量恢复，113 个脚本 0 失败反编译。

> 本仓库仅用于学习与技术研究。
