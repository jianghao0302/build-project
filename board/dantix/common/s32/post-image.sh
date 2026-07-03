#!/usr/bin/env bash

set -e

board_dir()
{
	local overlay_dir

	overlay_dir="$(sed -n 's/^BR2_ROOTFS_OVERLAY="\([^"]*\)"$/\1/p' "${BR2_CONFIG}")"
	if [[ -n "${overlay_dir}" ]]; then
		dirname "${overlay_dir}"
		return 0
	fi

	echo "board/dantix/s32/s32g399ardb3"
}

boot_firmware()
{
    local bdir pfe_files pfe_file

    bdir="$(board_dir)"

    # copy required firmware into the binaries dir
    cp -f "${bdir}/firmware/ddr/ddr_fw_ecc_on.bin" "${BINARIES_DIR}/ddr_fw_ecc_on.bin"

    if compgen -G "${bdir}/firmware/pfe/*" > /dev/null; then
        cp -f ${bdir}/firmware/pfe/* "${BINARIES_DIR}/"
    fi

    # build a quoted, comma-separated files list for genimage use
    files_list=("\"ddr_fw_ecc_on.bin\"")
    if compgen -G "${bdir}/firmware/pfe/*" > /dev/null; then
        for pfe_file in "${bdir}"/firmware/pfe/*; do
            files_list+=("\"$(basename "${pfe_file}")\"")
        done
    fi

    # join array into comma-separated string without trailing comma
    local joined=""
    for item in "${files_list[@]}"; do
        if [ -z "${joined}" ]; then
            joined="${item}"
        else
            joined+=","${item}
        fi
    done

    echo "${joined}"
}

linux_image()
{
    if grep -Eq '^BR2_LINUX_KERNEL_IMAGE=y$' "${BR2_CONFIG}"; then
        echo "\"Image\""
    elif grep -Eq '^BR2_LINUX_KERNEL_IMAGEGZ=y$' "${BR2_CONFIG}"; then
        echo "\"Image.gz\""
    elif grep -Eq '^BR2_LINUX_KERNEL_UIMAGE=y$' "${BR2_CONFIG}"; then
        echo "\"uImage\""
    else
        echo "\"Image\""
    fi
}

dtb_list()
{
    local dtb_list

    dtb_list="$(sed -n 's/^BR2_LINUX_KERNEL_INTREE_DTS_NAME="\([\/a-zA-Z0-9_ .-]*\)"$/\1/p' "${BR2_CONFIG}")"

    for dt in ${dtb_list}; do
        echo -n "\"$(basename "${dt}").dtb\""
    done
}


fip_image()
{
    echo "fip.bin"
}

bl2_image2()
{
    dd if="${BINARIES_DIR}/bl2_w_dtb.s32" of="${BINARIES_DIR}/bl2_part2.bin" bs=512 skip=1 conv=notrunc

    echo "bl2_part2.bin"
}

bl2_image1()
{
    dd if="${BINARIES_DIR}/bl2_w_dtb.s32" of="${BINARIES_DIR}/bl2_part1.bin" bs=256 count=1 conv=notrunc

    echo "bl2_part1.bin"
}

main()
{
    local genimage_cfg genimage_tmp bl2_image1 bl2_image2 fip_image boot_files

    bl2_image1="$(bl2_image1)"
    bl2_image2="$(bl2_image2)"
    fip_image="$(fip_image)"
    boot_files="$(dtb_list),$(linux_image),$(boot_firmware)"

    genimage_cfg="$(mktemp --suffix=.cfg)"
    genimage_tmp="${BUILD_DIR}/genimage.tmp"

    sed -e "s|%BL2_IMAGE1%|${bl2_image1}|g" \
        -e "s|%BL2_IMAGE2%|${bl2_image2}|g" \
        -e "s|%FIP_IMAGE%|${fip_image}|g" \
        -e "s|%BOOT_FILES%|${boot_files}|g" \
        "board/dantix/common/s32/genimage.cfg.template" > "${genimage_cfg}"

    genimage \
            --rootpath "${TARGET_DIR}" \
            --tmppath "${genimage_tmp}" \
            --inputpath "${BINARIES_DIR}" \
            --outputpath "${BINARIES_DIR}" \
            --config "${genimage_cfg}"

    rm -rf "${genimage_tmp}"
    rm -rf "${genimage_cfg}"
    rm -rf "${bl2_image1}" "${bl2_image2}"
}

main "$@"
