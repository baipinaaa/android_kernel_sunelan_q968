# Q968 5.15 内核模块拆分清单

这两个文件由后续 LineageOS 20 device tree（`android_device_sunelan_q968`）引用，用于拆分 vendor_boot（首阶段 recovery/启动必需）与 vendor_dlkm（外设/服务类）模块。文件本身保持纯模块名、一行一个（无注释），便于直接作为 modules.load 文件复制。

## 来源与基线

- 基线：TCL OT5 5.15 `TCL_Reference/android_device_tcl_ot5/BoardConfig.mk` 的 `BOOT_KERNEL_MODULES` 与 `BOARD_VENDOR_KERNEL_MODULES_LOAD`。
- Q968 原厂参考：`twrp/extract/vendor_ramdisk/lib/modules/modules.load.recovery`（157 个模块，5.4 符号体系），仅用于核对硬件所需模块，不直接照搬旧模块名。

## q968-boot.modules（vendor_boot / 首阶段）

相对 TCL OT5 基线：

- 删除 `edt-ft5x06.ko`（TCL FT6336U 触摸）。
- 增加 `hynitron_ts.ko`（Q968 hynitron@15 触摸，源码见 `drivers/input/touchscreen/hynitron_tp/`）。
- 增加 `musb_hdrc.ko`、`musb_sprd.ko`（Q968 保留 MUSB 控制器；`q968_defconfig` 已开 `CONFIG_USB_MUSB_HDRC=m`、`CONFIG_USB_MUSB_SPRD=m`）。
- 其余与 TCL UMS9620 平台一致：时钟/PMIC/regulator/GPIO/pinctrl/SD/eMMC、mailbox/SIPC/spipe、Trusty/TEE、USB PHY/TYPEC/DWC3、sprd_keypad、pwm 背光、ADC/电量计/充电器、IOMMU、显示（DPU/DSI/GSP/DRM/Mali）、thermal 等。

说明：

- `sprd_keypad.ko` 保留（`CONFIG_KEYBOARD_SPRD=m`），Q968 需要键盘/LED 按键驱动。
- `q968_defconfig` 使用 5.15 的 `sprd-pmic-spi.ko`（`CONFIG_MFD_SC27XX_PMIC=m`），不是 5.4 的 `sprd-ump96xx-spi.ko`。
- 电量计使用 5.15 UMP9620 的 `ump96xx_fuel_gauge.ko`，对应 5.4 原厂 `sc27xx_fuel_gauge.ko` 的硬件角色。
- USB 控制器驱动同时保留 TCL 的 DWC3 模块（`dwc3-sprd-core.ko`、`dwc3-sprd.ko`）与 Q968 原厂 MUSB 模块。
- 设备树若启用 `BOARD_KERNEL_MODULES_LOAD_ALLOW_MISSING := true`，TCL 列表里未在当前配置编译出的模块（如 `sysdump.ko`）不会阻塞启动；后续以云端 CI 产出的实际 `.ko` 清单复核并收敛。

## q968-vendor.modules（vendor_dlkm）

相对 TCL OT5 基线：

- 增加 `seth.ko`（Q968 原厂加载；`CONFIG_UNISOC_SIPC_SETH=m`；TCL fragment 默认关闭该项）。
- 增加 `microarray_fp.ko`（Q968 AFS121 指纹；源码见 `drivers/misc/microarray_fp.c`）。
- 删除 `snd-soc-sprd-pa-aw87xxx.ko`（Q968 扬声器功放为 UCP1301，TCL T508N 用 AW87xxx；`q968_defconfig` 已关闭 `CONFIG_SND_SOC_UNISOC_PA_AW87XXX`）。
- 其余保持 TCL 的音频全栈、modem/SIPC/SIPA/IMS/SFP、WCN/BT、视频/Camera、充电管理（`flash_ic_ocp8137.ko` 等）、zram、CPU/DDR DVFS 等。

## 与 Q968 原厂 5.4 157 个模块的差异（后续 CI 后复核）

以下属于 5.4/硬件变体/外部模块命名差异，5.15 不直接对应，后续以云端构建产物和硬件实测为准：

- `hynitron_ts.ko`、`microarray_fp.ko`、`seth.ko` 已在上面的清单显式补入。
- TCL 5.15 命名不同：`sprd-pmic-spi.ko`（原 5.4 `sprd-ump96xx-spi.ko`）、`ump96xx_fuel_gauge.ko`（原 `sc27xx_fuel_gauge.ko`）、`ion`/`sprd-ion` 与 `sprd-dmabuf` 等随 5.15 平台配置变化。
- 原厂列表中的其他面板/触摸变体（`focaltech_ft8756_spi_ts.ko`、`nvt_nt36xxx_spi_ts.ko`、`synaptics_td4320_spi_ts.ko`）与 Q968 实际 ST7796S + hynitron 硬件不匹配，不在 Q968 启动/外设清单中。
- 原厂列表中的 `sprd_mipi.ko`、`mipi_driver.ko`、`sy65153_wireless_charger.ko`、`core.ko`/`gpio.ko`/`pinctrl.ko` 等在当前 TCL 5.15 树/配置中没有同名对应，列为后续 CI 静态核对（S5-3）的待确认项。
- 已知源码缺失（阻塞）：Camera sensor `gc05a2`/`gc02m1` 驱动、UCP1301 扬声器功放驱动，见 `Documentation/q968/5.15-port.md`。
