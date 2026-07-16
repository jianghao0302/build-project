**以太网与 PTP 配置 总结**

概述
- 本文档汇总了为板子 `s32g399ardb3` 在 overlay 中添加的以太网与 PTP 相关配置，说明目的、冲突注意事项、验证步骤和后续建议，便于维护与复现。

已添加的文件（位于 overlay）
- `etc/systemd/network/10-pfe0.network`：为接口 `pfe0` 提供 DHCP 配置（自动获取 IPv4）。
- `etc/systemd/network/10-pfe1.network`：为接口 `pfe1` 提供 DHCP 配置（自动获取 IPv4）。
- `usr/lib/systemd/system/ptp4l@.service`：`ptp4l` 的 systemd 模板单元，支持按接口运行多个实例，且设置为依赖 `network-online.target`。
- `etc/systemd/system/multi-user.target.wants/ptp4l@pfe0.service`：在 multi-user 启动目标中启用 `ptp4l@pfe0` 实例（通过 overlay）。
- `etc/systemd/system/multi-user.target.wants/ptp4l@pfe1.service`：在 multi-user 启动目标中启用 `ptp4l@pfe1` 实例（通过 overlay）。

设计目的与说明
- 多网口支持：为每个需要自动获取地址的以太网口使用独立的 `.network` 文件（匹配 `Name=`），可以同时为多口配置 DHCP 或静态地址。当前 overlay 为 `pfe0` 与 `pfe1` 提供 DHCP 示例，并保留了其他静态示例文件以供参考。
- 避免冲突：不要让同一物理接口同时被多个 `.network` 文件重复匹配（会产生覆盖行为）。建议对同一接口仅保留一个匹配文件，或使用更精确的匹配（例如 `MACAddress=` 或 `Driver=`）。
- PTP 实例化：由于自动检测 PTP 接口在部分环境不可用（日志中显示 `PTP device not specified and automatic determination is not supported`），采用 `ptp4l@.service` 模板为每个需要 PTP 的接口运行独立实例，明确指定 `-i <iface>`，并将启动顺序设置为在网络就绪之后。

如何验证（设备上）
1. 重新载入 systemd 单元并查看 networkd 状态：
```bash
systemctl daemon-reload
systemctl restart systemd-networkd
networkctl list
networkctl status pfe0
networkctl status pfe1
journalctl -u systemd-networkd -b --no-pager
```
2. 启动并检查 `ptp4l` 实例：
```bash
systemctl enable --now ptp4l@pfe0.service ptp4l@pfe1.service
systemctl status ptp4l@pfe0 -l
journalctl -u ptp4l@pfe0 -b --no-pager
ptp4l -i pfe0 -m   # 手动运行查看实时输出
```
3. 验证网口时间戳能力与 PHC：
```bash
ethtool -T pfe0
ls -l /dev/ptp*
```

注意与建议
- 若你决定使用 `systemd-networkd`，建议在 overlay 中禁用 `dhcpcd`（否则可能与 dhcpcd 竞争），可以通过 overlay 创建 mask symlink 来持久化禁用。
- 在 Buildroot 层面建议同时开启：`BR2_PACKAGE_LINUXPTP`（提供 `ptp4l`）与 `BR2_PACKAGE_IPROUTE2`（提供 `ip` 工具），以便完整支持网络与调试工具。
- 对于示例文件：如需保留 DHCP 与 static 两种示例，建议将非生效示例移到 `doc/` 目录或 README 中，而不要放在 overlay 的 active 路径里，以免被 systemd-networkd 自动读取并产生覆盖冲突。

后续工作建议
- 若需要把更多接口加入 PTP，同样为每个接口启用 `ptp4l@<iface>` 实例或创建合适的 systemd 模板 drop-in（指定正确的 `-i` 参数）。
- 如果需要更复杂的网络策略（VLAN、bonding、TSN），在 overlay 中添加相应的 `.network` 与 `.netdev` 文件，并在 Buildroot 中确认所需内核配置和用户空间包已启用。

维护记录
- 2026-07-15：首次在 overlay 中添加 `pfe0/pfe1` DHCP 与 `ptp4l@` 模板并启用实例。

如需我：
- 把 `dhcpcd` mask、或把 `.config` 的 `BR2_PACKAGE_LINUXPTP` / `BR2_PACKAGE_IPROUTE2` 修改也一并做成 patch 并提交到仓库。
