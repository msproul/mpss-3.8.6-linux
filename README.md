
# MPSS 3.8.6 Linux Driver — Xeon Phi Knights Corner
# Xeon Phi series PCIe Driver

Tested on a Xeon Phi 7120P with:

- Ubuntu 24.04, Linux kernel 7.0.0-44-generic
- Ubuntu 20.04, Linux kernel 5.4.0-42-generic

The current release should compile for both Kernel version 7.0.0 and Kernel version 5.4.0.
The 7.0.0 version has been tested with a 7120P runnng Ubuntu 24.04.

This release also compiles for Kernel version 5.4.0, testing it on actual hardware is pending.

Testing on other boards in the series is planned as I acquire them.

Feel free to contact me with issues or questions.

**Mark Sproul**  
**Email:** msproul@skychariot.com

This project continues the development of the Intel MPSS 3.8.6 kernel
modules for the Intel Xeon Phi Knights Corner coprocessor.

The driver has been updated for Linux 7.0 while retaining Linux 5.4
compatibility in the same source tree. The earlier 5.4 work included
corrections to `get_user_pages()`, memory write protection flags, kernel
logging format specifiers, and compiler warnings. The kernel 7 port has
been tested with card boot, networking, SCIF, and a Mandelbrot workload.

The source is based on Julia Longtin's mpss-modules repository:
https://github.com/julialongtin/mpss-modules

The tar file (mpss-3.8.6-linux.tar) referrenced in the install instructions
can be found in the resources section of this repository

**Current documentation:** See [BUILD_INSTALL.md](BUILD_INSTALL.md) 
for the kernel 7 build and installation status, and [DEVELOPMENT_HISTORY.md](DEVELOPMENT_HISTORY.md) 
for the port history and test coverage. The 20.04 description above and the original README below 
describe the earlier baseline.

The previous 5.4 version produced approximately 100 compiler warnings.
Investigating those warnings revealed bugs caused by the addition of debug statements. (ironic isn't it)

The original README is reproduced unchanged below.

---
# Original readme file

Intel MPSS 3.8.6 for Ubuntu 20.04 LTS
======================================

This repository contains Intel MPSS 3.8.6 modules. The source is patched to work
with Linux Kernel 5.4.0, it was only tested on Ubuntu 20.04, but should work
on any distro with the same kernel.

Requirements
------------

Before building the kernel modules, make sure you have all tools necessary to
build the Linux Kernel (e.g., GCC, Make, etc.) and the kernel source or
headers. On Ubuntu 20.04, should be enough to have the following packages
installed:

* build-essential
* linux-headers-generic

Building and Installing
-----------------------

To build, simply run make:

`$ make MIC_CARD_ARCH=k1om`

To install, you must be logged in as root or use sudo:

`# make install`

`$ sudo make install`
