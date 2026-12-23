## Kernel Arguments (Quirks)
For the Yoga 7 14ITL5, append the following kargs to fix sleep and performance issues:

## Kargs
Add these kargs to your system to stabilize the Yoga 7i 14ITL5 on Linux.

### Legacy [Stable]
```bash
rpm-ostree kargs \
  --append-if-missing='pci=nocrs' \
  --append-if-missing='intel_pstate=passive' \
  --append-if-missing='intel_pstate=no_hwp' \
  --append-if-missing='i8042.nopnp=1' \
  --append-if-missing='i2c_designware.timeout=5000' \
  --append-if-missing='processor.max_cstate=1' \
  --append-if-missing='pcie_aspm=off'
```

### Modern
```bash
rpm-ostree kargs \
  --append-if-missing='mem_sleep_default=deep' \
  --append-if-missing='i915.force_probe=!9a49' \
  --append-if-missing='xe.force_probe=9a49' \
  --append-if-missing='pcie_aspm=force'
```

## Quirks

`quirks.sh` applies the laptop-specific fixes. Run it once after a fresh install, then reboot:

    ./quirks.sh
    systemctl reboot

It sets up:

- **Touchpad and Wacom pen:** reloads the drivers about 3 seconds after each wake-up, because multi-touch gestures can stop working after sleep. A polkit rule lets you start the fix without sudo.
- **Power profiles:** replaces `tuned` and `tuned-ppd` with `power-profiles-daemon`.
- **Sleep:** defaults to deep sleep (`mem_sleep_default=deep`).
- **Graphics:** uses the `xe` driver instead of `i915` for the Intel GPU (`9a49`).
- **SSD power saving:** forces PCIe ASPM on (`pcie_aspm=force`), because the firmware wrongly reports it as unsupported.

If gestures still don't work, or they stop after switching to tablet mode, run the touchpad fix by hand:

    systemctl start touchpad-resume-fix.service

To undo the power profiles swap, run these and reboot:

    rpm-ostree uninstall power-profiles-daemon
    rpm-ostree override reset tuned tuned-ppd

**Note:** You can trigger a manual reset via GNOME shortcuts using:
`systemctl start touchpad-resume-fix.service`
