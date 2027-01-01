# Xeon Phi driver development history

## Starting point

This project continues work on Intel MPSS 3.8.6 Knights Corner host modules, based on the repository by Julia Longtin and other contributors. Mark Sproul and ChatGPT adapted the driver for Ubuntu 20.04 and Linux `5.4.0-42-generic`; Mark tested that baseline on a Xeon Phi 7120P in December 2026. Existing programmer history comments identify earlier changes.

## Kernel 7 port — December 2026

Mark and Codex continued development with the goal of retaining one source tree for the existing 5.4 system and the newer kernel. Compatibility branches select interfaces at compile time. Changes include:

- Updated procfs, sysfs, class, TTY, network, timer, time and virtual host interfaces for newer kernels.
- Adapted PCI DMA and SCIF mapping and unmapping, including descriptor-ring mapping lengths and page-mapping cleanup.
- Updated SCIF page pinning, release and MMU notifier interfaces. SCIF registration caching is disabled on the Linux 7.0 host pending resolution of a cached-window insertion and invalidation race. Ordinary SCIF operations remain available.
- Added a boot-image staging path that reads into ordinary memory before copying to the PCI aperture. The Linux 7 virtual block path similarly stages transfers and checks aperture bounds.
- Changed Linux 7 diagnostic and vmcore reads to bounded aperture copies, avoiding release of a DMA target after an unconfirmed timeout. Corrected a card-memory read error path.

These changes preserve the older implementation where compatibility branches require it. API adaptation and successful compilation alone do not establish correct DMA, memory lifetime, error handling or recovery.

## Builds and hardware testing

The ported source built for both `5.4.0-42-generic` and `7.0.0-44-generic`. The 5.4 build was a compile check; it has not replaced the previously tested 5.4 driver in a hardware regression test.

On Ubuntu 24.04 with kernel `7.0.0-44-generic`, Mark loaded the new module on a host containing a Xeon Phi 7120P. The driver detected the card, MPSS booted it, and the card became reachable over the network. Mark reported successful operation of his SCIF-based Mandelbrot compute-farm application, continued monitoring and several hours of operation. The card's manual startup and primary processes were subsequently reported to work after two reboots.

Mark's monitoring reports rapid cooldown following activity. The tested card uses a 3D-printed air duct and a high-volume 80 mm fan. These observations do not establish continuous full-load duration or coverage of every driver path.

## Further work

- Validate a fresh clone, build and installation using the public instructions, including the separately supplied MPSS userspace and card files.
- Revalidate the modified 5.4 build on hardware when practical; test newer kernel builds separately.
- Review SCIF page lifetime, registration, invalidation and cleanup before enabling caching on Linux 7.
- Review DMA error handling, including peer-to-peer scatter-gather mappings, and test optional virtual block and diagnostic paths where needed.
- Exercise shutdown, reset, recovery and longer workloads; confirm results as well as continued responsiveness.
