S32G399 ARDB3 board support (skeleton)
=====================================

This directory provides a minimal skeleton to add Buildroot support for
the S32G399 ARDB3 board. It does not include device trees, kernel patches
or U-Boot patches — add them under the corresponding subdirectories.

Suggested next steps:

- Add kernel device tree source under the kernel sources namespace referenced
  by `BR2_LINUX_KERNEL_INTREE_DTS_NAME` in `configs/s32g399ardb3_defconfig`.
- Kernel defconfig: `s32cc_defconfig`
- Recommended DTS: `s32g399a-rdb3.dts` (set as `nxp/s32g/s32g399a-rdb3` in defconfig)
- Add any required kernel/uboot patches to `patches/` (create subdirs `linux/`,
  `uboot/` as needed).
- Populate `rootfs_overlay/` with files to be copied into the target rootfs.
- Adjust CPU/machine settings in the defconfig if your SoC/microarchitecture
  differs from the defaults here.

How to use
----------
1. Configure Buildroot for this board:

   make s32g399ardb3_defconfig

2. Build:

   make

If you want, I can help generate a more complete board support package if you
provide: device tree source (.dts), required kernel version, U-Boot board name,
and any rootfs overlay files.
