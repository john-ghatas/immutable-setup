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
  --append-if-missing='xe.force_probe=9a49'
```

## Post-Sleep Input Fix (Touchpad & Pen)
If multi-touch gestures or the Wacom pen stop working after sleep or tablet-mode switches, run the installation script to deploy the automated fix:
1. `./install-touchpad-fix.sh`

**Note:** You can trigger a manual reset via GNOME shortcuts using:
`systemctl start touchpad-resume-fix.service`
