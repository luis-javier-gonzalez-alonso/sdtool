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
 * reset: Send go_idle_state command to all cards on the MMC bus (usually only one). This can sometime restart a stuck card without power cycling the card and host. Make sure it is unmounted first.

> **Note on permanent write protection (`permlock`):** Although permanent write protection exists at the SD/MMC hardware level (the `PERM_WRITE_PROTECT` bit in the card's CSD register, which `status` still reports if already set), the `permlock` option has been intentionally removed from this version to avoid triggering it by mistake. If you need permanent write protection, refer to the original project: [BertoldVdb/sdtool](https://github.com/BertoldVdb/sdtool).

Note that you must be able to access the MMC device directly. Some SD card readers connect over USB and export a Mass
Storage Device (ex. /dev/sda), which cannot be used. Preferably, you need an SD card reader that is connected directly to the CPU bus. This is commonly the case on embedded systems and laptops. You can check this by doing:
```
$ ls /dev/mmcblk*
```
If you see some devices you are good to go.

Compile from source on the target Linux system with `make`.
