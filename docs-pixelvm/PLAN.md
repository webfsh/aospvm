# PixelVM — AOSP / Pixel 固件专用第二系统

目标（用户 2026-12-27 定）：只支持 AOSP 和 Pixel 固件，不做通用 ROM 市场。
宿主：Pixel 8 优先（arm64、Android 17）。Guest：AOSP GSI 先行，Pixel 工厂固件随后。

## 路线
基于开源 Wayondroid（GPL-3.0，tawcroot seccomp 容器 + 用户态 binderd + gfxstream），
已验证 LineageOS 20 在 S24/Android 17 免 root 启动到桌面。Fork 保留 GPL 与署名。

为什么不用 gVisor 路线（AndVM）：隔离和快照更强，但 Android 适配层是其私有魔改，
从零追赶成本远高于在 Wayondroid 上只适配 AOSP/Pixel 两种 Guest。
代价：Guest 与宿主共享内核、同一 uid，快照暂无（只有文件级备份）。

## 里程碑
1. 构建 debug APK（arm64 only），Pixel 8 装机，用官方 LineageOS 20 .vrom 验证引擎在 Tensor/Android 17 上能启动。
2. AOSP GSI 打包为 .vrom（system.img = GSI，vendor.img = Waydroid vendor），修启动差异（init/VINTF/APEX/SELinux 假环境）。
3. Pixel 工厂固件：提取 system/product/system_ext，换虚拟 vendor，剥离 Tensor 专属 HAL 服务，修 fstab/init/props。
4. 加固：权限默认关、Guest 出站可控、ROM SHA256 校验、文件级快照。

## 当前状态（2026-12-27）
- 源码已 fork 到本目录，abiFilters 收窄为 arm64-v8a，应用名 PixelVM。
- 本地构建被本机 Gradle daemon 故障挡住（已知问题，daemon 启动即断），改走 GitHub Actions（.github/workflows/build.yml）。
- 未验证：Pixel 8 真机启动、AOSP GSI 启动、Pixel 固件启动。以上均为待测，不宣称已通。
