# Sunelan Q968 (YQ5 / UMS9620 qogirn6pro) LineageOS 20 5.15 内核

本仓库是 Q968 的独立 Linux 5.15.227 内核项目，基于 TCL T508N/OT5 5.15 内核树（`android_kernel_tcl_ums9620`，分支 `lineage-20`，基线 commit `0ce7770e2dc1b4864a80a879f24dd5ab74edf502`）适配。

## 目录边界

- 本仓库只存放 5.15 内核源码与构建配置。
- 后续 LineageOS 20 的 `android_device_sunelan_q968/`、`android_vendor_sunelan_q968/`、`android_hardware_*` 将作为 `Lineageos_work/` 下的兄弟目录建立，不混入本仓库。
- 现有 `baseline/kernel-5.4.210-gki/`（5.4.210 GKI 交付树，供 BakaSU/TWRP 使用）与 `TCL_Reference/` 参考目录保持原样，不在本仓库修改。

## 上游与分支

- 当前唯一开发分支：`main`，初始 commit 与 `upstream/lineage-20` 一致（`0ce7770e2`）。
- `upstream` 指向 `https://github.com/zjm54321/android_kernel_tcl_ums9620.git`，仅用于后续同步参考。
- 按计划在源码适配完成前不设置 `origin`、不推送；后续用户提供远程仓库链接后再接入并触发云端 CI。
- 编译只在 GitHub Actions（Linux）进行；本地 Windows 只做编辑、静态检查和 `dtc` 校验。

## 本地 Windows 工作树说明

GitHub 上游树包含 Windows 无法检出的路径（保留名 `aux` 目录/文件）及大小写冲突文件（netfilter 头文件/源文件等）。因此本地使用了 `.git/info/sparse-checkout` 排除这些在 Windows 上不可用或会互相覆盖的路径；Linux clone/CI 会获取完整上游树。本地排除项不影响源码修改与提交。

## 参考位置

- Q968 5.4 vendor 源码（驱动/DTS/defconfig 参考）：`../../android_kernel_ums9157-master/`
- Q968 5.4.210 GKI 交付树：`../../baseline/kernel-5.4.210-gki/`
- Q968 原厂取证/解包：`../../recon/`、`../../twrp/extract/`
- TCL 参考仓库（不修改）：`../../TCL_Reference/`

## 基线检查与适配记录

- 基线检查清单：`Documentation/q968/baseline-check.md`
- 完整适配记录（后续维护）：`Documentation/q968/5.15-port.md`

## 编译与输出

- 云端 CI：`.github/workflows/build-kernel.yml`，仅在 `main` 分支由 push / `workflow_dispatch` 触发；Runner 为 `ubuntu-24.04`，使用系统 clang/lld/LLVM 工具链。
- 本地/CI 统一构建入口：

```bash
bash tools/build_q968.sh --defconfig
```

- 默认输出目录：`out_sprd/`；主要产物：
  - `out_sprd/arch/arm64/boot/Image`
  - `out_sprd/arch/arm64/boot/dts/sprd/ums9620-q968.dtb`
  - `out_sprd/arch/arm64/boot/dts/sprd/ums9620-q968-overlay.dtbo`
  - 全部模块 `out_sprd/**/*.ko`
  - `out_sprd/.config`、`out_sprd/System.map`
- 模块拆分清单（供后续 device tree 使用）：`tools/modules/q968-boot.modules`（vendor_boot 首阶段）、`tools/modules/q968-vendor.modules`（vendor_dlkm），差异说明见 `tools/modules/README.md`。
- DTBO 打包配置：`tools/dtb.cfg`（base id `0x0`）、`tools/dtbo.cfg`（overlay id `0x2700`，page_size 2048，version 0），由后续 LineageOS 20 device tree 引用。

## 已知阻塞

- Camera sensor `gc05a2`/`gc02m1` 驱动源码当前不在 TCL 5.15 树中，需后续从厂商/TCL 外部模块获取后按 5.15 API 补齐（Q968 DTS 与 camera 框架已保留）。
- UCP1301 扬声器功放驱动在 TCL 5.15 树中无独立源码，需后续从厂商/外部模块补齐。
- 其余功能（显示/触摸/指纹/充电/音频基础/Modem/SIPC 等）需待云端 CI 首次构建、静态校验及后续真机验证确认。

## 上游同步

```bash
git fetch upstream lineage-20
git log --oneline upstream/lineage-20 ^main
```

当前本地唯一分支为 `main`；上游参考为 `upstream/lineage-20`（TCL 仓库）。在用户提供远程仓库前不配置 `origin`、不推送、不创建其他分支。
