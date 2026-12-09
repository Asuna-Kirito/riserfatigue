# RiserFatigue

深海立管环焊缝缺口应力疲劳分析软件

[![Release](https://img.shields.io/github/v/release/Asuna-Kirito/riserfatigue)](../../releases/latest)
![Platform](https://img.shields.io/badge/platform-Windows%20x64%20%7C%20Linux%20x64-informational)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

按 IIW 有效缺口应力法（焊趾 1 mm 虚拟圆角）计算深海立管环焊缝每个焊趾节点的疲劳寿命。
输入是 ANSYS 局部模型的单位载荷应力和 OrcaFlex 的焊缝截面内力时程，输出是危险位置、寿命和逐步计算书。

Fatigue life of deep-sea riser girth welds by the IIW effective notch stress method, from ANSYS unit-load stresses and OrcaFlex section forces. Chinese and English UI.

本仓库只发布编译好的程序和文档，不含源代码。

## 下载

| 平台 | 文件 |
|---|---|
| Windows 10 / 11，64 位 | `RiserFatigue_v1.3.1_win-x64_setup.exe` |
| Linux x86-64，Ubuntu 22.04、Debian 12 及以后 | 用下面的安装脚本，或下载 `RiserFatigue_v1.3.1_linux-x64.tar.gz` |

在 [Releases](../../releases/latest) 中下载。不需要安装 Python 或运行库，不写注册表。

### Windows

双击安装包，选择安装位置，解出程序文件夹后运行其中的 `深海立管环焊缝缺口应力疲劳分析软件.exe`。
不要选 `C:\Program Files` 等不能写入的位置。卸载时删除程序文件夹即可。仓库中的 [`Windows-x64`](Windows-x64) 文件夹与安装包内容相同。

### Linux

```sh
curl -fsSL https://raw.githubusercontent.com/Asuna-Kirito/riserfatigue/main/install.sh | sh
```

脚本从 Releases 下载最新的 Linux 包，装到 `~/.local/opt/riserfatigue`，不需要 root。装好后：

- `riserfatigue` 打开界面，应用菜单中也有 RiserFatigue
- `riserfatigue run --model 模型.npz --load 载荷.csv --env sea --out 结果` 不开界面计算，没有图形桌面的服务器也能用
- 升级时再运行一次脚本，项目、结果和设置会复制到新版本
- 卸载：`sh install.sh --uninstall`

指定版本或用已下载的包：`sh install.sh --version 1.3.1`、`sh install.sh --file RiserFatigue_v1.3.1_linux-x64.tar.gz`。
界面缺 Qt 运行库时脚本会提示，Ubuntu、Debian 上运行：

```sh
sudo apt install libxcb-cursor0 libegl1 libgl1 libxkbcommon-x11-0
```

## 功能

- **模型**：向导输入管道与焊缝尺寸，按比例画出截面；生成 ANSYS Mechanical 导出脚本；管段、快速接头焊缝和五种试件模型；未建进有限元模型的错边、不圆度、管轴夹角按公式修正
- **载荷**：读取 CSV、TXT、Excel，自动识别列、单位、截面和海况号；自动跳过 OrcaFlex 建立阶段和其后的过渡段
- **评定**：逐节点判别单轴、剪切、比例多轴、非比例多轴状态并选用 IIW 对应方法；缺口屈服时用应变寿命校核
- **S-N 曲线**：内置 IIW、DNV-RP-C203 空气、海水、阴极保护、自由腐蚀曲线；自定义曲线可填参数或直接输入公式
- **全海况**：按海况散布表合成年寿命，多随机种子平均，未计算海况可保守归并；失效概率与可靠指标
- **结果**：寿命圆周分布、危险节点、单节点计算书、三维着色、工况对比、试验对比、裂纹扩展
- **报告**：Excel 全部节点表，Word 计算报告和全海况合成报告
- **项目**：模型、队列、结果、海况表和设置保存为 `.rfproj` 项目文件和同名数据文件夹，可归档为一个 `.rfz` 文件；每个工况的结果是一个 `.rftask` 文件
- **命令行**：不开界面计算单个工况或按海况表合成全海况年寿命，适合服务器批量运行

## 快速开始

1. 安装后运行 `深海立管环焊缝缺口应力疲劳分析软件.exe`（Linux 为 `riserfatigue`），模型页已载入示例模型。
2. 把 [`示例数据/示例载荷_焊缝截面.csv`](示例数据) 拖进窗口，核对列后加入计算队列。
3. 计算页点“开始计算”。
4. 结果页查看最短寿命和危险节点，双击节点看逐步计算。

详细步骤见 [快速开始](docs/快速开始.md)。

## 文档

- [快速开始](docs/快速开始.md)
- [用户手册](docs/用户手册.md)
- [输入文件格式](docs/输入文件格式.md)
- [ANSYS 脚本说明](docs/ANSYS脚本说明.md)
- [计算方法简介](docs/计算方法简介.md)
- [常见问题](docs/常见问题.md)
- [平台支持](docs/平台支持.md)
- [更新记录](CHANGELOG.md)

软件内按 F1 打开完整的技术手册。

## 系统要求

- Windows 10 1809 及以后，或 Linux x86-64（glibc 2.35 及以后，需要图形桌面）
- 4 GB 内存，1 GB 硬盘空间
- 三维页需要 OpenGL 2.1

## 许可

本软件按 [Apache License 2.0](LICENSE) 发布，任何人都可以免费使用、修改和再发布，包括商业用途；再发布时需保留 [LICENSE](LICENSE) 和 [NOTICE](NOTICE)，并注明所做的修改。
源代码将在软件著作权登记完成后公开。
第三方组件按各自的许可证授权，见 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。

计算结果是否适用于工程，取决于有限元模型、载荷来源、S-N 曲线和安全系数的选择，由使用者按规范判断。
