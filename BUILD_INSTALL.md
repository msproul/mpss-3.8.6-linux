# Building and installing the Xeon Phi host driver

This guide covers the MPSS 3.8.6 Knights Corner host driver in this repository. The tested card is the Intel Xeon Phi 7120P. It is not a guide for Knights Landing.

## Current status

- Ubuntu 24.04, `7.0.0-44-generic`: the driver was built and tested on a 7120P. Card boot, network connectivity, a SCIF-based Mandelbrot workload, and startup after two reboots were reported successful.
- Ubuntu 20.04, `5.4.0-42-generic`: the previous driver was tested on hardware; the ported source also compiled for this kernel. The modified 5.4 build has not been revalidated on hardware.
- Ubuntu 26.04 and other kernels have not yet been validated for this port. A matching kernel release string alone does not establish that two kernel builds are identical.

A clean-machine installation using this guide has not yet been verified. In particular, the MPSS userspace installation described below depends on separately obtained files and an existing configuration. See [Development history](DEVELOPMENT_HISTORY.md) for the work and remaining testing.

## What you need

- An x86-64 Linux host, build tools including GCC and Make, and headers for the **running** kernel. The headers must match `uname -r`; install the appropriate `linux-headers-$(uname -r)` package and `build-essential` through your distribution's package manager.
- For card operation: compatible Xeon Phi hardware, adequate power and forced cooling, and suitable PCIe/firmware configuration. The previously tested host used Above 4G Decoding.
- MPSS 3.8.6 host userspace, libraries, configuration and Knights Corner card boot files. **A clone of this driver repository alone is not enough to boot the card.** The earlier 20.04 installation guide, [xeon_phi_driver_install.md](xeon_phi_driver_install.md), describes the original setup; its kernel-specific instructions predate the 7.0 port.

The host driver is compiled with the host compiler. The separate K1OM SDK cross-compiler is needed to build applications for the card, not to build `mic.ko`.

## Get the source and check the kernel

```bash
git clone https://github.com/msproul/mpss-3.8.6-linux-XeonPhi.git
cd mpss-3.8.6-linux-XeonPhi
uname -r
uname -m
ls -ld /lib/modules/$(uname -r)/build
```

The clone will contain only changes that have been committed and pushed. Check out the revision containing the kernel 7 port. The build directory link must resolve to headers for the running kernel. On a machine with a card, check PCIe enumeration with `lspci -nn` before attempting to start it.

## Build

From the repository root:

```bash
make MIC_CARD_ARCH=k1om -j4
modinfo -F vermagic ./mic.ko
```

The Makefile chooses `/lib/modules/$(uname -r)/build`; the source selects kernel compatibility paths at compile time. `MIC_CARD_ARCH=k1om` selects the host build for the Knights Corner card. The resulting `mic.ko` is for the selected kernel build. Rebuild for a different kernel rather than assuming a previously built module will load.

To retain a build under the project directory:

```bash
KERNEL_RELEASE=$(uname -r)
mkdir -p builds/$KERNEL_RELEASE
cp mic.ko builds/$KERNEL_RELEASE/mic.ko
modinfo -F vermagic builds/$KERNEL_RELEASE/mic.ko
```

Check that the release in the vermagic matches the intended kernel. A successful compile does not prove correct operation on hardware.

## Install the module

Run the installer from the repository root after saving the build in `builds/$(uname -r)`:

```bash
./installDriver.sh
```

The script selects the running kernel, checks for the retained module, installs it under `/lib/modules/<kernel-release>/extra`, runs `depmod`, and shows the module path with `modinfo`. `depmod` normally produces no output on success. Installation and `depmod` do not themselves load the module. Review any existing MIC module and configuration before installation. Secure Boot and module-signing requirements depend on the host configuration; the tested system reported Secure Boot disabled.

The updated installer has not yet been validated as part of a fresh-clone installation.

## MPSS userspace and manual startup

The working Ubuntu 24.04 system used MPSS files copied from the working 20.04 installation, including host tools such as `micctrl` and `mpssd`, libraries including `libscif` and `libmpssconfig`, `/etc/mpss`, `/usr/share/mpss`, and `/var/mpss` with its card boot image. Device rules and modprobe configuration were also present. Preserve ownership, permissions and symbolic links when transferring an authorized installation. If libraries are installed under `/usr/local/lib`, the tested system required `sudo ldconfig` before its tools could resolve them.

The precise complete procedure for obtaining and installing MPSS userspace on a fresh machine has not yet been verified. Do not assume the driver build supplies the card image, userspace tools, network configuration, or the optional K1OM SDK.

On the tested system, Mark's separate `startXeonPhi.sh` manually loads `mic` with `modprobe`, starts MPSS, configures the host-side `mic0` network interface and checks connectivity. That machine-specific script and the card's application startup script are not supplied by this driver repository. Configure networking and startup for your own installation; do not assume the tested IP addresses or startup paths apply elsewhere.

After startup, check `micctrl --status`, the card interface and connectivity, then exercise the intended applications. A separate reboot test confirms the installed module and startup configuration can be used again. Automatic startup is not required by this procedure.

## Remaining limitations

SCIF registration caching is disabled on Linux 7.0 while its invalidation race is unresolved; ordinary SCIF operations used by the tested application worked. Diagnostic reads, virtual block I/O, recovery and other optional paths need additional review and testing. See [Development history](DEVELOPMENT_HISTORY.md).
