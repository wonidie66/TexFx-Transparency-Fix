# TexFx 透明材质渲染修复

[English](README.md) | **v1.0.0-beta.1**（O2-A4 / BASELINE-02）

适用于使用 TexFx 的原神 Mod 的独立兼容性补丁。只包含三个经过修改的 INI/HLSL 源文件，不包含 EXE、DLL、安装器、游戏素材或网络组件。

## 修复内容

- 透明、半透明服饰与场景物体、传送门光晕、护盾及部分半透明 UI 的遮挡顺序异常。
- 特定距离或角度下衣物颜色变深、偏色、透明度降低。
- 改变游戏分辨率或渲染精度后，已修复的问题重新出现。
- 部分场景使用不同像素着色器时无法触发提前合成。

以上为 A1 至 A4 的累计研发成果。用户实测 A4 使此前异常护盾及其他部分场景恢复正常；A3/A4 成功帧日志仍待补充，A1/A2 已有运行日志支持。此版本为公开测试版，并非所有地图、画质或设备均已通过验证。

## 安装

1. 确保已安装兼容且正常工作的 XXMI/GIMI 与完整 TexFx。本补丁不替代完整 TexFx。
2. 退出游戏，找到现有 TexFx 的三个同名文件（上游源码位于 `hic_sunt_dracones/`），在加载目录之外备份。
3. 下载仓库 ZIP（Code > Download ZIP）或已提供的发布包，解压至临时目录。
4. 按原有路径分别替换 `TransparencyAnchors.ini`、`TransparencyDriver.ini` 和 `DebugShaderOutput.hlsl`。不要同时加载两份配置，也不要把整个仓库解压到 Mods 内当作另一套 Mod 使用。
5. 启动游戏测试。卸载时退出游戏并恢复三个备份文件。

支持的 TexFx 渲染路径无需逐个修改角色 Mod；不使用 TexFx 的材质问题不一定适用。不同 TexFx 版本或后续自动更新可能影响兼容性。

## 技术原理与边界

- 保留原 TexFx B/F 透明捕获与混合算法，在 HDR 场景缓冲阶段提前合成，并刷新场景深度。
- 记录捕获宽高，匹配实际渲染目标尺寸；通过资源描述符匹配降低固定资源 Hash 的限制。
- 保留原 PS 入口，新增共同 VS 入口，两者调用同一公共合成命令；联合检查资源、尺寸、捕获状态及单 RT 条件，保存恢复绑定，控制重复合成。
- 不包含国家、地图、护盾或角色的专项匹配规则，但仍依赖已知的 Shader 入口和特定资源布局，不是完整 OIT。
- 多相机、多角色重叠、多渲染目标、MSAA、其他资源格式及跨电脑兼容性尚未完整验证。保留了原实验版的 FrameAnalysis 诊断命令，F8 可能产生较大的 DDS 文件。

遇到异常请提供游戏版本、TexFx 版本、显卡、分辨率、渲染精度、复现地点、现象与截图；上传日志前请检查私人路径等信息。

本次公开包仅删除三个运行文件的注释，所有非注释行及其顺序、换行符均保持不变；未针对去注释包单独进行游戏实测。

## 开源许可与致谢

基于 [SinsOfSeven 的 TexFx](https://github.com/SinsOfSeven/TexFx) 修改，原 HLSL 署名 Unicornshell、SinsOfSeven，沿用 [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) 许可。项目非官方，与原作者和游戏开发商无授权背书关系。参见 [NOTICE.md](NOTICE.md)、[CHANGELOG.md](CHANGELOG.md)、[LICENSE](LICENSE) 和 [SHA256SUMS.txt](SHA256SUMS.txt)。
