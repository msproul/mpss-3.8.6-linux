# Building and installing the MPSS 3.8.6 Linux driver

Intel Xeon Phi Knights Corner (KNC) PCIe coprocessors

Mark Sproul — https://github.com/msproul/mpss-3.8.6-linux-XeonPhi

Updated December 20, 2026

## 1. Tested configuration

This repository contains the host-side Linux kernel driver for Intel
Xeon Phi Knights Corner coprocessors. It is based on Intel MPSS 3.8.6
and the work of Julia Longtin and the other upstream contributors.

| Component | Tested configuration |
| --- | --- |
| Host operating system | Ubuntu 20.04 LTS, 64-bit x86 |
| Host kernel | `5.4.0-42-generic` (unmodified Ubuntu kernel) |
| Coprocessor | Intel Xeon Phi 7120P, Knights Corner (KNC) |
| Driver | MPSS 3.8.6, patched for Linux 5.4 |
| Host kernel module | `mic.ko` |
| Coprocessor architecture | K1OM |
| Coprocessor kernel | `2.6.38.8+mpss3.8.6` |

The driver was successfully compiled without errors or compiler warnings,
installed, and used with physical 7120P hardware in December 2026. The
coprocessor booted its own Linux operating system and was accessible via SSH.

The hardware test was on December 15, 2026. The published Makefile and
repository were reviewed on December 20, 2026 (main, commit
`1ff11471812e43d76d671ec53ffb7caec8e238e5`). Later revisions have not
necessarily been tested on hardware.

Other Knights Corner models and other kernel versions may work, but
they are not claimed as tested here. These instructions are not for
Knights Landing (KNL), which uses different software.

**Important:** The known-working host kernel is an old Ubuntu kernel.
Use it on an appropriately isolated development machine, not as a
recommendation for a current internet-facing production system.

## 2. What this repository provides

The repository builds the host kernel module and includes its kernel
development headers, device rules and configuration files.

It does not provide the entire Intel MPSS distribution. To actually
boot a Xeon Phi, the host also requires matching MPSS 3.8.6 userspace
software and the Knights Corner boot files.

Building the module does not require the Intel C compiler or the K1OM
cross-compiler. Those compilers are for writing applications that run
on the coprocessor, not for building this x86 host driver.

## 3. Hardware and BIOS preparation

Before installing the driver:

- Install the Xeon Phi PCIe card in a compatible host.
- Use the correct auxiliary power connections and sufficient PSU capacity.
- Supply adequate forced airflow through the 7120P's passive heatsink.
- Enable **Above 4G Decoding** in the host BIOS/UEFI.

The tested machine used Above 4G Decoding for PCIe memory allocation.

After booting Linux, confirm that the card is enumerated:

```sh
lspci -nn | grep -iE 'Xeon Phi|co-processor|coprocessor'
```

The output should include an Intel Xeon Phi coprocessor. A PCIe listing
is necessary but does not confirm that the driver is installed or that
the coprocessor has booted.

If the hardware does not appear in PCIe enumeration, resolve the
hardware or BIOS problem before attempting the driver build.

## 4. Select the host kernel

Check the running kernel and architecture:

```sh
uname -r
uname -m
```

The tested results are:

```text
5.4.0-42-generic
x86_64
```

Ubuntu 20.04 installations may boot kernels other than this one,
especially installations that use the HWE kernel series. Merely
installing Ubuntu 20.04 does not guarantee Linux 5.4.0-42 is running.

If the known-working kernel is already installed, reboot and select
**Advanced options for Ubuntu** in GRUB, then select
**Ubuntu, with Linux 5.4.0-42-generic**. Use the normal entry, not
recovery mode.

If it is not installed, check package availability:

```sh
apt-cache policy linux-image-5.4.0-42-generic
apt-cache policy linux-headers-5.4.0-42-generic
```

If the exact packages are available from a trusted Ubuntu archive,
install the matching kernel, modules and headers:

```sh
sudo apt install linux-image-5.4.0-42-generic \
    linux-modules-5.4.0-42-generic \
    linux-modules-extra-5.4.0-42-generic \
    linux-headers-5.4.0-42-generic
```

This is a suggested package installation command, conditional on
availability. The exact old packages may no longer be available from
normal Ubuntu package mirrors. Do not substitute unrelated headers
or an untrusted kernel download.

Keep the existing bootable kernel installed. If the system uses other
out-of-tree drivers, such as NVIDIA, make sure they support the selected
kernel. On the test host, NVIDIA DKMS required attention after the
kernel change; that was separate from the MPSS driver.

After selecting the kernel in GRUB, repeat `uname -r` before proceeding.

## 5. Install the build dependencies

Run these commands on the **host**, not on the Xeon Phi:

```sh
sudo apt update
sudo apt install git build-essential pciutils linux-headers-$(uname -r)
```

For a kernel module, the important package is the header package
matching the kernel returned by `uname -r`. The generic headers
metapackage by itself can install headers for a different kernel.

Verify that the headers are available:

```sh
ls -ld /lib/modules/$(uname -r)/build
test -f /lib/modules/$(uname -r)/build/Makefile && echo "Headers found"
```

If the second command prints nothing, stop and correct the missing
header installation.

## 6. Obtain the source code

From the directory where you normally keep source repositories:

```sh
git clone https://github.com/msproul/mpss-3.8.6-linux-XeonPhi.git
cd mpss-3.8.6-linux-XeonPhi
```

Confirm you are in the repository root:

```sh
ls -l Makefile Kbuild .mpss-metadata
git rev-parse HEAD
```

Record the Git commit ID along with your kernel version when reporting
a build or runtime problem.

This source already includes the Linux 5.4 driver corrections; no
separate patch application or Linux kernel source modification is needed.

## 7. Build the host driver

From the repository root, run:

```sh
make MIC_CARD_ARCH=k1om
```

Do not run the build as root. The Makefile uses the running kernel's
build directory:

```text
/lib/modules/<running-kernel>/build
```

The `MIC_CARD_ARCH=k1om` variable selects the host-side Knights Corner
driver. Do not omit it from the build command.

For the tested configuration, compilation completed successfully,
producing `mic.ko` with no errors or compiler warnings.

Check the resulting file and module information:

```sh
ls -lh mic.ko
modinfo ./mic.ko
```

The `vermagic` field must begin with the target kernel release,
`5.4.0-42-generic` in the tested configuration.

Do not install a module if compilation failed. If switching kernels,
use a fresh source checkout for the new build rather than reusing
compiled objects from a different kernel.

## 8. Install the host driver

Remain in the top-level directory of the same built source tree.

On an existing running MPSS installation, first arrange downtime and
stop applications using the coprocessor. Do not try to replace an active
kernel module while the card is performing work.

The tested installation command was:

```sh
sudo make install
```

The top-level Makefile runs three installation targets:

| Target | Purpose |
| --- | --- |
| `modules_install` | Installs the built kernel module using Linux Kbuild |
| `conf_install` | Installs device configuration/rules |
| `kdev_install` | Installs `scif.symvers` and kernel development headers |

The separate `dev_install` target is not part of the default install.

### Important Makefile detail

Use `MIC_CARD_ARCH=k1om` when **building**, but do not pass that setting
to the unmodified `install` target. The current Makefile's architecture
specific configuration branch references `mic.modules`, which is not
present in the published repository. Passing the variable to that
target can therefore cause installation to fail.

If `MIC_CARD_ARCH` is already present in your shell environment, use:

```sh
sudo make install MIC_CARD_ARCH=
```

The Makefile also defaults its configuration path to
`/usr/local/etc`. Its default installation copies the udev rules to
`/usr/local/etc/udev/rules.d/50-udev-mic.rules`, rather than Ubuntu's
normal local udev rules directory under `/etc/udev/rules.d`.

If the MPSS userspace package has not supplied the device rules,
review `udev-mic.rules` and your system's existing rules before
installing an additional copy under `/etc/udev/rules.d`. This legacy
file grants broad access to the SCIF and control devices and contains
a Red Hat-specific network action; do not blindly apply it on a
multi-user or production system. Automatic installation of the rules
under Ubuntu has not been separately tested.

Check the installed module:

```sh
sudo depmod -a
modinfo -n mic
```

The displayed path should be beneath
`/lib/modules/$(uname -r)/`. Kbuild chooses the precise module
installation directory.

Check that the installed module matches the running kernel:

```sh
modinfo -F vermagic mic
uname -r
```

## 9. Load and verify the driver

For a fresh installation:

```sh
sudo modprobe mic
lsmod | grep '^mic'
```

Check the kernel messages and the card's PCIe driver binding:

```sh
sudo dmesg | grep -iE 'mic|xeon phi' | tail -60
lspci -nnk | grep -iA3 'Xeon Phi'
```

The module should load without a kernel crash or PCIe resource errors.
Look for the MIC driver associated with the Xeon Phi PCIe device.

Inspect the MIC class devices:

```sh
ls -l /sys/class/mic
```

The first detected coprocessor is normally called `mic0`.

If there was already an older module loaded when installing, reboot
into the same kernel before testing the newly installed module.

At this point the kernel driver is installed. The next steps require
the MPSS userspace and boot files; the card does not boot simply
because `mic.ko` is loaded.

## 10. Install the matching MPSS userspace

This section records the separate components used in the successful
Ubuntu 20.04 installation. It is not yet a fully validated,
from-scratch package installation recipe.

Obtain the original Intel `mpss-3.8.6-linux.tar` distribution through
a trusted archive or a previously verified copy. A community archive
reference is listed at the end of this document.

The following components are relevant to booting and controlling KNC:

| Package or component | Purpose |
| --- | --- |
| `mpss-daemon` | `mpssd`, `micctrl`, configuration support |
| `libscif0` | Host SCIF communication library |
| `mpss-boot-files` | Coprocessor Linux kernel and initial filesystem |
| `mpss-core` | Additional MPSS base components |
| `mpss-sdk-k1om` | Optional application cross-development SDK |

Use MPSS **3.8.6**, not MPSS version 4.

Do not install the original prebuilt Intel kernel module RPM over
the patched `mic.ko`. The original module is for an older host
kernel and is replaced by the module built in Sections 6–8.

Unpack the original distribution to a separate working directory:

```sh
tar -tvf mpss-3.8.6-linux.tar | more
tar -xvf mpss-3.8.6-linux.tar
```

Inspect the resulting archive for the components listed above.
The original RPMs may be inside subdirectories.

### Staging the RPM payloads

The following is a reconstruction of the extraction step, not a new
validated clean installation. On Ubuntu, install the extraction tools:

```sh
sudo apt install rpm2cpio cpio
```

Create an empty working directory named `mpss-userspace` and copy only
the three matching 3.8.6 x86_64 RPMs (daemon, libscif0 and boot files)
into it. Enter that directory. Verify that each pattern below matches
exactly one RPM before extracting its payload:

```sh
ls -l mpss-daemon-3.8.6-*.x86_64.rpm libscif0-3.8.6-*.x86_64.rpm
ls -l mpss-boot-files-3.8.6-*.x86_64.rpm
```

Extract each RPM as an ordinary user; these commands stage files in the
working directory, not in the host system directories.

```sh
rpm2cpio mpss-daemon-3.8.6-*.x86_64.rpm | cpio -idmv
```

```sh
rpm2cpio libscif0-3.8.6-*.x86_64.rpm | cpio -idmv
```

```sh
rpm2cpio mpss-boot-files-3.8.6-*.x86_64.rpm | cpio -idmv
```

For trusted Intel package files, the dynamic linker dependencies can
be checked in the staged tree before installing anything:

```sh
LD_LIBRARY_PATH="$PWD/usr/lib64" ldd usr/sbin/micctrl
LD_LIBRARY_PATH="$PWD/usr/lib64" ldd usr/sbin/mpssd
```

On the tested Ubuntu machine, the MPSS userspace RPMs were extracted
rather than installing the original distribution's RPM kernel
packages. The files were staged in a directory named
`mpss-userspace`. The important verified locations were:

| File or directory | Location |
| --- | --- |
| MPSS daemon | `/usr/sbin/mpssd` |
| MPSS control tool | `/usr/sbin/micctrl` |
| Password helper | `/usr/sbin/micctrl_passwd` |
| MPSS per-card configuration | `/etc/mpss/` |
| Host SCIF and MPSS configuration libraries | `/usr/local/lib/` |
| Knights Corner boot files | `/usr/share/mpss/boot/` |

The extracted boot directory contained:

```text
bzImage-knightscorner
System.map-knightscorner
initramfs-knightscorner
```

After copying the libraries to the tested host's library directory,
the dynamic linker cache was updated.

Verify the required programs, dependencies and boot files:

```sh
command -v micctrl
command -v mpssd
```

```sh
ldd /usr/sbin/micctrl
ldd /usr/sbin/mpssd
```

No required library should be reported as `not found`. Check
`libmpssconfig.so.0` and `libscif` in particular.

```sh
ls -l /usr/share/mpss/boot/
ls -ld /etc/mpss
```

If gathering the Intel package payload manually, Ubuntu provides
`rpm2cpio` and `cpio` for staged extraction. That is preferable to
blindly installing a Red Hat RPM onto Ubuntu. Review package contents,
dependencies, ownership, configuration files and service scripts
before installing them into system directories.

A packaged or converted MPSS userspace installation is another
approach, but neither a clean conversion procedure nor a universal
systemd service file is being claimed as tested by this repository.

## 11. Initialize and boot the coprocessor

With the module loaded and the matching MPSS userspace installed,
inspect the card status:

```sh
sudo micctrl --status
```

Before the card is booted, the tested system reported:

```text
mic0: ready
```

For a **new** installation that has no existing card configuration,
initialize the defaults:

```sh
sudo micctrl --initdefaults
```

Review the resulting configuration files in `/etc/mpss` before
starting the card. Existing configured cards should not be
reinitialized unnecessarily.

For the tested installation, rebuilding the RAM filesystem for the
first card produced `/var/mpss/mic0.image.gz` (approximately 23 MB):

```sh
sudo micctrl --updateramfs -v mic0
```

This step depends on the MPSS boot image and root filesystem being
installed correctly. The first card is called `mic0`; adjust the
name for additional cards.

If the userspace installation provides a working MPSS service, start it:

```sh
sudo service mpss start
```

Check the status:

```sh
sudo micctrl --status
```

The successful state is:

```text
mic0: online
```

If the card remains in the ready state with the daemon running, the
MPSS boot command is:

```sh
sudo micctrl --boot mic0
```

Wait for the boot to complete, then check the status again.

Note that the driver-only repository does not install an MPSS
service unit or the daemon. If `service mpss start` cannot find the
service, the MPSS userspace installation is incomplete. Configure
the original MPSS 3.8.6 userspace service for your host distribution;
do not confuse a missing daemon with a failure of `mic.ko`.

The December 2026 single-card setup also encountered a legacy SSH
RSA1 key generation issue. The MPSS image and key setup had to be
adjusted to work with the newer host SSH tools. Do not weaken the
host's global SSH security settings. The exact key/setup commands
are not yet documented here.

## 12. Verify actual coprocessor operation

A functional test requires more than PCIe enumeration and a loaded
kernel module. After MPSS reports the card online, connect via SSH
using the configured account:

```sh
ssh mic0
```

On the coprocessor, perform these checks:

```sh
uname -r
uname -m
```

The tested Xeon Phi reported:

```text
2.6.38.8+mpss3.8.6
k1om
```

Additional useful checks on the card are:

```sh
grep -c '^processor' /proc/cpuinfo
free -m
```

Record the actual available logical processors and memory, rather
than assuming the maximum hardware configuration from the model
number.

The host and coprocessor run different Linux kernels. The
`5.4.0-42-generic` kernel is the Ubuntu x86 host kernel;
`2.6.38.8+mpss3.8.6` is the Linux kernel running on the K1OM
coprocessor itself.

Successful SSH access and correct K1OM kernel identification confirm
that the host driver, MPSS boot process and host-to-card network path
are functioning.

## 13. Troubleshooting

| Symptom | What to investigate |
| --- | --- |
| No device in `lspci` | Power, seating, BIOS, Above 4G Decoding and PCIe resources |
| Missing kernel build directory | Install headers for the exact running kernel |
| Compilation errors involving kernel APIs | Confirm Linux 5.4.0-42 and patched repository revision |
| `mic.modules` missing during install | Do not pass `MIC_CARD_ARCH=k1om` to the install target |
| `modprobe: Module mic not found` | Verify installation path and rerun `depmod` |
| Invalid module format | Compare module vermagic against `uname -r` |
| Module signature/key rejection | Check Secure Boot policy and arrange proper module signing |
| Loaded driver but no `mic0` | Inspect PCIe binding, kernel logs and resource allocation |
| `micctrl` not found | Install the separate MPSS 3.8.6 userspace |
| Missing `libscif` or `libmpssconfig` | Verify MPSS library installation and linker cache |
| `mic0: ready`, not online | Review boot files, MPSS configuration and daemon logs |
| `mic0: online` but SSH fails | Check MIC network configuration, user and SSH keys |
| NVIDIA stops working after changing kernels | Check NVIDIA DKMS status for the selected kernel |

For a DKMS problem, useful diagnostic commands are:

```sh
dkms status
uname -r
```

If Secure Boot rejects the module, see the
[Ubuntu Secure Boot documentation](https://wiki.ubuntu.com/UEFI/SecureBoot).
Do not assume a module-signature rejection means the source failed to
compile.

A separate kernel build is needed whenever the host kernel ABI changes.
This repository's manual installation is not an automatic DKMS
installation. Linux versions other than the tested one require
separate validation.

## 14. Driver changes and provenance

The Linux 5.4 compatibility corrections include:

- Updating calls to `get_user_pages()` in `micscif_api.c` and
  `tools_support.c` for the Linux 5.4 API.
- Restoring the correct start address, page count, and write-access flags
  in the page-pinning calls, including use of `FOLL_WRITE`.
- Correcting integer format specifiers in kernel logging.
- Correcting misleading indentation and conditional braces.
- Correcting declaration placement, fallthrough annotations, unused
  variables and variable-length array warnings.

See [editHistory.txt](editHistory.txt) and the repository's commit
history for the recorded edits. The source remains based on Intel's
original MPSS code and the community port maintained by Julia Longtin.

## 15. Reporting a problem

When opening a GitHub issue, include:

- Linux distribution and release.
- Host kernel release from `uname -r` and architecture.
- Xeon Phi model and the relevant `lspci -nnk` output.
- Git commit ID from `git rev-parse HEAD`.
- The command used for building and the complete relevant build error.
- Module information from `modinfo mic`, if installed.
- MIC-related kernel log messages.
- MPSS userspace version and output from `micctrl --status`, if available.

Do not include private SSH keys, passwords, or other credentials.

## References

- [MPSS 3.8.6 Linux driver repository](https://github.com/msproul/mpss-3.8.6-linux-XeonPhi)
- [Published Makefile](Makefile)
- [Original community source: Julia Longtin](https://github.com/julialongtin/mpss-modules)
- [Driver correction commit](https://github.com/msproul/mpss-3.8.6-linux-XeonPhi/commit/67bdf569137447bcd3a66fcad6fc941dae9e97b3)
- [Jan Just Keijser's MPSS notes](https://jjkeijser.github.io/mpss/)
- [Community MPSS archival reference](https://github.com/TheUnproductive/xeon-phi-mpss-mirror)
  (third-party archival reference; verify any archive before use).

See [COPYING](COPYING) and [LICENSE](LICENSE) for the repository license.
