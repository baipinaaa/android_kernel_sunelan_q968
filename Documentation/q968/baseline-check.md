# TCL 5.15 上游基线检查清单（S0-3）

- 项目根：`Lineageos_work/android_kernel_sunelan_q968/`
- 上游来源：`TCL_Reference/android_kernel_tcl_ums9620`（本地 clone，原参考目录未修改）
- 分支/基线：`main`，初始 commit `0ce7770e2dc1b4864a80a879f24dd5ab74edf502`（`arm64: dts: sprd: t508n: disable unsupported PSCI APSYS_PD idle state`，2026-12-10）
- `upstream` remote：`https://github.com/zjm54321/android_kernel_tcl_ums9620.git`；未设置 `origin`

## 版本与关键文件

- [x] `Makefile`：`VERSION=5`, `PATCHLEVEL=15`, `SUBLEVEL=227`（Linux 5.15.227）
- [x] `build_sprd.sh`（43 行）：`ARCH=arm64`、`LLVM=1`、`LLVM_IAS=1`、`BSP_BUILD_FAMILY=qogirn6l`、默认 `O=out_sprd`、`sprd_qogirn6l_defconfig`、目标 `Image modules dtbs`
- [x] `arch/arm64/configs/t508n_defconfig`（948 行）
- [x] `arch/arm64/configs/sprd_gki_qogirn6pro.fragment`（318 行）
- [x] `arch/arm64/configs/sprd_gki_qogirn6l.fragment` / `sprd_qogirn6l_defconfig`（TCL 默认构建参考）
- [x] `build.config/build.config.gki.aarch64.ums9620_user`（130 行）：`DEFCONFIG=ums9620_gki_defconfig`，由 `gki_defconfig` + `sprd_gki_qogirn6pro.fragment` 合并，列出 TCL 外部模块 `EXT_MODULES`（模块目录不在本仓库内）
- [x] `arch/arm64/boot/dts/sprd/ums9620-base.dts`、`ums9620-t508n.dts`（267 行）、`ums9620-t508n-overlay.dts`（683 行）
- [x] `arch/arm64/boot/dts/sprd/lcd/lcd_st7365p_sitronix_mipi_fhd.dtsi`（59 行）
- [x] `arch/arm64/boot/dts/sprd/Makefile` 末尾已包含 `ums9620-t508n.dtb` / `ums9620-t508n-overlay.dtbo` 及 `dtbo-base`、`DTC_FLAGS_ums9620-t508n += -@`
- [x] `artifacts_e5/fix_musb_hops.py`、`artifacts_e5/vendor_boot/build_vendor_boot_e5.py` 及 E5 参考脚本存在
- [x] TCL 5.15 已含 `drivers/media/platform/sprd/camera/flash/ocp8137/` 与 SPRD camera 框架；无 hynitron 触摸、microarray 指纹、gc05a2/gc02m1 sensor 专用源（外部模块不在树内）

## DTS 交叉参考（Q968 侧）

- Q968 5.4 overlay：`android_kernel_ums9157-master/arch/arm64/boot/dts/sprd/ums9157-YQ5-overlay.dts`（679 行）
- 原厂反编译 DTS：`recon/dtb/ov6-YQ5.dts`（1319 行）
- Q968 目标：`model = "Spreadtrum YQ5 Board"`、`compatible = "sprd,YQ5"`、`sprd,sc-id = "ums9620 YQ5 1000"`、`sprd,board_id = <0x2700>`

## 本地 Windows 检出限制

完整上游树有 77,282 个文件。由于 Windows 保留名和大小写不敏感，本地 sparse-checkout 排除了：

- `arch/arm64/boot/dts/sprd/aux/`（`aux` 为保留名）
- `drivers/gpu/drm/nouveau/nvkm/subdev/i2c/aux.c`、`aux.h`
- `include/soc/arc/aux.h`
- 13 组大小写冲突文件中被覆盖的一侧（`xt_connmark.h` 等小写 netfilter 文件、`xt_hl.c`、Z6.0+pooncelock 重复项）

工作树实际检出 77,252 个文件。Linux CI 使用完整 clone，不受此限制；本地不编译内核。
