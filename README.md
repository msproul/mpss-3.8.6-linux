# MPSS 3.8.6 Linux Driver — Ubuntu 20.04
# Xeon Phi 7100 series PCIe Driver

**Mark Sproul**  
**Email:** msproul@skychariot.com

This project continues the development of the Intel MPSS 3.8.6 kernel
modules for the Intel Xeon Phi Knights Corner coprocessor.

Several fixes have been made to the existing driver, including corrections
to the Linux 5.4 `get_user_pages()` interface, memory write protection
flags, kernel logging format specifiers, and compiler warnings.

The modified driver builds successfully and is working perfectly on
Ubuntu 20.04 LTS with Linux kernel 5.4.0-42-generic. It has been tested
on actual Intel Xeon Phi 7120P hardware.

The source is based on Julia Longtin's mpss-modules repository:
https://github.com/julialongtin/mpss-modules

The tar file (mpss-3.8.6-linux.tar) referrenced in the install instructions
can be found in the resources section of this repository

The original README is reproduced unchanged below.

---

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
