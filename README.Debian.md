# VMware DKMS Kernel Module Package

## New stuff
scripts/git_sources has a (non-comprehensive) list of git repos
that have vmware-modules. Look for "branches" in the repos to
see what vmwre versions are covered.

scripts/make_index.sh reads the git_sources and creates a file
scripts/vmware-sources-index.txt of the urls to retrieve vmware
module repos, listed in terms of the vmware version.
NOTE: vmware vesions like 12.5.x are ignored. The versions must
be in the standard (digits).(digits).(digits) form to be
included

DoBuild is a shell script that either takes the vmware version
and repo as parameters, OR checks vmware for a version. If
a <author/repo> string isn't given, will search the vmware-sources-index
file to find a repo (giving an interactive choice), then
alters the debian/control file to have a package name of
the form:  vmwre-dkms-17.6.2  (for example, vmware 17.6.2)
and does the debuild with parameters that sets the vmware version
and repo, so that the scripts/fetch-vmware-host-modules.sh will
fetch the repo.

Also note that fetch-vmware-host-modules.sh has been modified to
fetch 'branch' sources (https://www.github.com/AUTHOR/REPO/archive/refs/head/TAG.zip ) as well as the ones that are referenced by 'tags'.
Since not all vmware-modules repos bother with defining tags. 

## Previous information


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
debuild -us -uc -e VMVERSION=<version> -e REPO=<owner/repo>
```


The resulting `.deb` will be in the parent directory (e.g., `../vmware-dkms-<version>_1.0.1_amd64.deb`).

## Source Fetching

Module sources are automatically fetched from the GitHub repository during the `debuild` process. The build has a default version in debian/rules, which is overriden by the -e VMVERSION=<version> option, above. The
repository has a default in debian/rules, overriden by
-e REPO=<owner/reo>  (all are http://www.github.com/<owner>/<repo>/
terns (in order):
- `w<version>` (e.g., `w26H1`)
- `workstation-<version>`
- `<version>`
First tried by github 'tags', and if that doesn't work, by
github 'branches'. 


## Installation

```bash
sudo dpkg -i vmware-dkms-<vmversion>_<version>_amd64.deb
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
