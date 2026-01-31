# VMware DKMS Kernel Module Package

This repository contains a Debian package that automatically builds VMware kernel modules (`vmmon` and `vmnet`) using DKMS (Dynamic Kernel Module Support). Module sources are fetched from GitHub tags on each build.

## Directory Structure

```
vmware-dkms/
├── debian/                           # Debian package metadata and scripts
│   ├── control                       # Package metadata and dependencies
│   ├── changelog                     # Version history
│   ├── compat                        # Debhelper compatibility level
│   ├── copyright                     # License information
│   ├── rules                         # Build instructions
│   ├── vmware-dkms.dkms              # DKMS configuration template
│   ├── dirs                          # Declare package directories
│   ├── docs                          # Documentation files to include
│   └── source/format                 # Debian source package format
├── scripts/                          # Helper scripts
│   └── fetch-vmware-host-modules.sh  # Fetch upstream module sources from GitHub
└── README.md                         # This file
```

## Building the Package

### Prerequisites

```bash
sudo apt-get install build-essential debhelper-compat dh-dkms curl
```

### Build Steps

1. Clone the repository:
```bash
git clone https://github.com/orestiskor/vmware-dkms.git
cd vmware-dkms
```

2. Build the Debian package (sources are fetched automatically):
```bash
debuild -us -uc
```


The resulting `.deb` will be in the parent directory (e.g., `../vmware-dkms_25H2u1_amd64.deb`).

## Source Fetching

Module sources are automatically fetched from the GitHub repository during the `debuild` process. The build reads the version from `debian/changelog` and tries these GitHub tag patterns (in order):
- `w<version>` (e.g., `w25H2u1`)
- `workstation-<version>`
- `<version>`

You can also fetch sources manually before building:
```bash
./scripts/fetch-vmware-host-modules.sh
```

## Installation

```bash
sudo dpkg -i vmware-dkms_<version>_amd64.deb
```

The package will automatically:
1. Register the module with DKMS
2. Compile the module for the currently running kernel
3. Install the compiled module to `/lib/modules/<kernel>/extra/`
4. Run `depmod` to update module dependencies

## Verification

After installation, check module status:
```bash
dkms status
dkms status -m vmware-dkms -v <version>
modinfo vmmon
modinfo vmnet
ls -la /lib/modules/$(uname -r)/extra/vmmon.ko /lib/modules/$(uname -r)/extra/vmnet.ko
```

## Automatic Kernel Updates

When you install a new kernel, DKMS will automatically:
1. Detect the new kernel
2. Recompile the VMware modules
3. Reinstall them for the new kernel

This happens transparently without requiring any user intervention.
