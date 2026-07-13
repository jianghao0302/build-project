# 串口登录与提示符（login & PS1）

## 目的
记录为解决串口登录失败与改善登录提示符所做的诊断、修复与配置变更，便于日后参考。

## 症状
- 启动后串口显示 `login:` 提示，但输入用户名后无法进入交互式 shell（或登录后只有 `#` 提示）。
- 登录交互时出现 `id: command not found` 或 `[: : integer expression expected` 等错误。

## 关键诊断点
- 查看 systemd/getty 日志：
  - `systemctl status serial-getty@ttyLF0`
  - `journalctl -u serial-getty@ttyLF0 -b`
- 检查 rootfs 是否存在登录程序与基础工具：
  - `/bin/login` 或 `/sbin/login`（由 util-linux 提供）
  - BusyBox 的 `login`（备选）
  - `id`（由 coreutils 或 busybox 提供）
- 检查 Buildroot 配置：`.config` 中的相关项（`BR2_INIT_SYSTEMD`、`BR2_PACKAGE_UTIL_LINUX_AGETTY`、`BR2_PACKAGE_UTIL_LINUX_LOGIN`、`BR2_PACKAGE_COREUTILS`、`BR2_PACKAGE_BUSYBOX` 等）。

## 根本原因
- 系统只有 PAM 的配置（`/etc/pam.d/login`）但缺少 `login` 可执行程序，导致 `agetty` 启动后无法切换到登录程序。
- 缺少 `id` 等基础命令会使登录脚本或 profile 中基于数值比较的判断失败，抛出 `integer expression expected`。

## 我们做的修复（已提交）
- 在 Buildroot 中启用 `util-linux` 的 `login`：`.config` 中设置 `BR2_PACKAGE_UTIL_LINUX_LOGIN=y`，并重建包/镜像（或先编译单包）。
- 安装基础工具：启用 `coreutils`（推荐）或 BusyBox（体积小）以提供 `id` 等常用命令。
- 删除了不安全/非标准的 `serial-getty@.service` override（避免 autologin 的非标准行为）。
- 在 overlay 中添加交互式提示符脚本：
  - `board/dantix/s32/s32g399ardb3/rootfs_overlay/etc/profile.d/ps1.sh`（设置 `PS1` 为 `\u@\h:\w\$`，root 显示 `#`）。
- （可选）通过 overlay 在镜像中启用 getty 模板实例：
  - `board/dantix/s32/s32g399ardb3/rootfs_overlay/etc/systemd/system/getty.target.wants/serial-getty@ttyLF0.service`（通常为指向 `/usr/lib/systemd/system/serial-getty@.service` 的 symlink）。

## 具体命令参考
- 仅重建 util-linux（快速验证）：
```bash
make package/util-linux/clean
make package/util-linux/compile V=99
find output/target -type f -name login -exec ls -l {} \;
```
- 仅重建 coreutils（提供 `id`）：
```bash
make package/coreutils/clean
make package/coreutils/compile V=99
find output/target -type f -name id -exec ls -l {} \;
```
- 全量构建（最终镜像）：
```bash
make -j$(nproc)
```
- 临时验证（不重建镜像）：把 overlay 文件复制到已挂载的 rootfs（如 SD 卡挂载点）并重启设备。

## 验证项（在设备上）
- `which login` / `ls -l /bin/login /sbin/login` —— 确认登录程序存在且可执行。 
- `which id` / `id` —— 确认基础命令存在并返回 UID。 
- 登录后应看到 `user@host:cwd$` 或 `root@host:cwd#`。 
- 查看 getty 状态与日志：`systemctl status serial-getty@ttyLF0`，`journalctl -u serial-getty@ttyLF0 -b`。

## 注意事项与建议
- 优先使用 `util-linux` 的 `login`（支持 PAM、行为一致）。仅在确实需要减小镜像体积或不需要 PAM 时使用 BusyBox 的 `login`。 
- 所有持久化变更应放在 `rootfs_overlay`，不要依赖 `output/target` 的手动改动（会被重建覆盖）。
- 对 getty，首选 template + drop-in + enable symlink 的标准 systemd 工作流；只有在必须绑定特殊设备名时，才考虑写入单独的实例单元。

## 参考路径
- `.config`（Buildroot 配置）
- `board/dantix/s32/s32g399ardb3/rootfs_overlay/etc/profile.d/ps1.sh`
- `output/target/etc/pam.d/login`
- `output/target/etc/profile`

---
（此文档已保存到仓库 `board/dantix/s32/doc/login-and-ps1.md`。）
