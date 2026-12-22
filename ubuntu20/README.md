# Herdr App 0.1.21 for Ubuntu 20.04 LTS

Community build for **Ubuntu 20.04 x86_64**. Based on [herdrdev/herdr-app v0.1.21](https://github.com/herdrdev/herdr-app/tree/v0.1.21) at `4e6c8b3b3a146925aeae9069d4c06d328c2c44a1`. This fork adds X11 window icons, desktop integration and build scripts. Apache-2.0 and third-party notices are included.

## 支持范围

在 Ubuntu 20.04.6 LTS、x86_64、glibc 2.31、X11 和 Herdr Core 0.1.23 上实测窗口渲染、Core 连接及终端输出。需要支持 GPU 渲染的桌面环境。本机 Xvfb 虚拟显示测试无法初始化图形后端。未验证 ARM、Wayland 或其他系统版本。上游 0.1.21 的 Linux x86_64 预编译包需要 GLIBC_2.35，本包在 Ubuntu 20.04 本机编译，无需升级系统 glibc。

## 下载和使用 / Install

从 [GitHub Releases](https://github.com/lyj090/herdr-app-ubuntu20/releases/latest) 将压缩包和 `SHA256SUMS` 下载到同一目录。请先安装 [Herdr Core](https://herdr.dev/core/) 并让 `herdr-core` 位于 PATH。上游要求 Core ≥ 0.1.11，本包不含 Core。需要可用的桌面显示和图形驱动。

Download both release assets, install Herdr Core separately, then run the following commands from the download directory.

```bash
sha256sum -c SHA256SUMS &&
tar -xzf herdr-app-0.1.21-ubuntu20.04-x86_64.tar.gz &&
cd herdr-app-0.1.21-ubuntu20.04-x86_64 &&
./herdr-app
```

在解压目录执行 `./install.sh` 可安装到当前用户的应用菜单，并为 Ubuntu Dock 和 Alt+Tab 设置图标。脚本会备份已有文件。已打开的窗口请在方便时重新启动。

Run `./install.sh` in the extracted folder for a per-user desktop entry and PNG icon. Existing files are backed up before replacement.

使用 `./herdr-app --version` 查看版本，窗口打开后可用 `./herdr-app status` 检查错误。本包沿用上游用户配置。源码构建版关闭自动更新，请手动下载新版本。上游通用安装脚本会下载不同的二进制文件。

Source builds share the normal app configuration and require manual updates. Keep the included license and notices with the executable.

## 从源码构建 / Build from source

在 Ubuntu 20.04 x86_64 上安装 rustup 和下列开发依赖。在 Git 仓库根目录运行脚本，GitHub 自动生成的源码压缩包不含 Ghostty 子模块。

```bash
sudo apt-get install build-essential git curl ca-certificates xz-utils pkg-config clang libclang-dev libxcb1-dev libxkbcommon-dev libxkbcommon-x11-dev libwayland-dev libvulkan-dev libfontconfig1-dev libfreetype6-dev
rustup toolchain install 1.95 --profile minimal
git clone --branch ubuntu-20.04 https://github.com/lyj090/herdr-app-ubuntu20.git
cd herdr-app-ubuntu20
./ubuntu20/build.sh
./ubuntu20/package.sh
(cd dist && sha256sum -c SHA256SUMS)
```

The build uses Rust 1.95.0, Zig 0.16.0 and Cargo.lock. It downloads and verifies Zig if absent. Set `ZIG` to the absolute path of an existing Zig 0.16.0 executable or set `JOBS` to limit parallelism. Git, Cargo and Zig need network access on a clean machine. The package script checks dynamic dependencies, the glibc symbol requirement and local home paths before writing to `dist/`.

若 Zig 下载依赖报 HTTP 错误，可进入 `vendor/ghostty`，用 curl 下载报错的归档，再执行 `zig fetch /绝对路径/文件.tar.gz`，核对输出与对应 `build.zig.zon` 的 hash 后重试。不要修改锁定的依赖版本。
