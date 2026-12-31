# SD Card Write protection

Most SD cards have a physical write protection switch. This switch is read by the reader instead of being enforced by the card. Of course, many readers ignore this signal and will happily write to a write protected card. Furthermore, Micro SD cards do not have a mechanical switch.

It is relatively unknown that SD/MMC cards also have an electronic write protection system. Every card has two programmable flags, one for temporary write protection and one to lock the card forever. Writing these flags is not supported by most SD host devices. To remedy this, this page presents a program that allows a Linux host to configure the protection register. 

Usage is simple:
```
$ ./sdtool device command
```
where device is the raw MMC block device (eg. /dev/mmcblk0) and command is one of the following:
 * status: Show current write protection setting.
 * unlock: Disable write protection.
 * lock: Enable temporary write protection.

> **Note on removed commands (`permlock`, `reset`):**
> * **`permlock`:** Permanent write protection still exists at the SD/MMC hardware level (the `PERM_WRITE_PROTECT` bit in the card's CSD register, which `status` still reports if already set), but the `permlock` option was intentionally removed from this version to avoid triggering it by mistake.
> * **`reset`:** Sending raw `CMD0` (`GO_IDLE_STATE`) to a live/mounted card (especially a system root SD card) can hang the OS or disrupt the kernel MMC driver, so the `reset` option was also removed. Unmount and re-insert the card or reboot instead.
>
> If you need either command, refer to the original project: [BertoldVdb/sdtool](https://github.com/BertoldVdb/sdtool).

Note that you must be able to access the MMC device directly. Some SD card readers connect over USB and export a Mass
Storage Device (ex. /dev/sda), which cannot be used. Preferably, you need an SD card reader that is connected directly to the CPU bus. This is commonly the case on embedded systems and laptops. You can check this by doing:
```
$ ls /dev/mmcblk*
```
If you see some devices you are good to go.

Compile from source on the target Linux system with `make`.

## Building for `linux/arm64` from macOS (or any Docker host)

Using Docker (e.g. via Colima or Docker Desktop on macOS), you can build a statically linked 64-bit `linux/arm64` (`aarch64`) binary that runs on any 64-bit ARM64 Linux system (including Raspberry Pi Zero 2 W, Pi 3, Pi 4, and Pi 5 running a 64-bit OS):

```
$ colima start   # if using Colima and not already running
$ make linux-arm64
```

This compiles `dist/sdtool-linux-arm64` inside an ephemeral `alpine:3.21` (`linux/arm64`) container (`docker run --rm`, no `buildx` required and no leftover images) with musl libc static linking so it has no glibc version dependencies. Copy it to the target device and run with `sudo`:

```
$ scp dist/sdtool-linux-arm64 pi@<host>:~/sdtool
$ ssh pi@<host> 'sudo ./sdtool /dev/mmcblk0 status'
```
