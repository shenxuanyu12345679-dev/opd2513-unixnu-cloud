# opd2513-unixnu-cloud

Cloud (GitHub Actions, macOS runner) build for UniXNU macOS 27.3 (`26C5035r`) on
OnePlus Pad 3 Pro (OPD2513, SM8850P, 16 GB).

- `device/` - UniXNU-iceland working tree with local compatibility patches
- `soc-sm8850/` - SM8850 SoC feed (copied to checkouts/UniXNU-sm8850-common)
- `inputs/` - firmware blobs extracted from the device (GPU/touch/extra/wifi)
- `overlays/unixnu-local.patch` - local UniXNU changes applied over upstream fed8ee0
- `overlays/uefi-local.patch` + `overlays/uefi-extra-OpdWdtProbe/` - local uefi-iceland changes
- `unixnu.local.toml` - build configuration installed at checkouts/UniXNU/unixnu.local.toml
- `scripts/prepare-workspace.sh`, `scripts/cloud-build.sh` - pipeline steps
- `.github/workflows/cloud-build.yml` - workflow (push to main or Run workflow)

Pipeline: `defconfig -> fetch -> build all -j8 --os macos-27 --init-data -> bootimg -> userdata`.
Outputs are uploaded as the `iceland-macos-27.3-images` artifact (boot.img, payload.img,
kernel.macho, data.dbr, userdata-root.img.zst, SILICIUM_UEFI.fd, logs).

Optional repository secrets (public repo defaults in the workflow if unset):
- `UNIXNU_LAB_PASSWORD` - macOS account password created in the Data seed (default `unixnu`)
- `UNIXNU_UNIQUE_CHIP_ID` - 8 hex digits (default `0f091303`)
