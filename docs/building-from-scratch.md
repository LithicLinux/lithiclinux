# Lithic — A Linux Distribution

## About

What's Lithic? Lithic is a Linux distribution made from scratch focused to build a minimal and lighweight system. The main libc is musl, with a LLVM toolchain and with the [Knapp-manager.](https://github.com/LithicLinux/knapp-manager)

## Table of contents

- [1.0 Overview](#10-overview)
- [2.0 Required tools](#20-required-tools)
- [3.0 Disk Preparation](#30-disk-preparation)
    - [3.1 Partitioning](#31-partitioning)
    - [3.2 Recommended Tools](#32-recommended-tools)
    - [3.3 ext4 and btrfs](#33-ext4-and-btrfs)
    - [3.4 Mounting](#34-mounting)
- [4.0 rootfs (Root Filesystem)](#35-roots-root-filesystem)
- [5.0 Basic Software](#50-basic-software)
    - [5.1 musl](#51-musl)
    - [5.2 busybox](#52-busybox)
    - [5.3 kernel headers](#53-kernel-headers)
    - [5.4 libc++](#54-libc++)
    - [5.5 clang and lld](#55-clang-and-lld)
    - [5.6 make](#56-make)

## 1.0 Build Overview

```mermaid
flowchar TD
    A[Boot on the ISO] --> B[Partionate the disk]
    B --> C[Filesystem Formatting]
    C --> D[Mount the partition table]
    D --> E[Clone the Lithic repository]
    E --> F[Fetch all the required packages to install Knapp]
    F --> G[Install the basic software required to chroot]
    G --> H[Chroot and install every package required by Knapp]
    H --> I[Install Knapp]
    I --> J[Configure Knapp and install the base system]
    J --> K[Compile the init, kernel and bootloader]
    K --> L[Boot]
```
## 2.0 Required Tools

This guide assumes a musl libc system, so you must use ISO already shipped with a musl. You will also need a internet connection, as the packages are downloaded during the building process, and also the following tools on the host system:

- git (Used to clone the Lithic Github repository).
- curl (Used by the tarball fetching script).
- tar (Build)
- make (Build)
- cmake (Build)
- ninja (Build)

P.S. If desired, you can check for all the tools using the ```01-check-commands.sh``` present script in the Lithic repository.

## 3.0 Disk Preparation

### 3.1 Partitioning

#### Root Partition (/)

The root partition is recommended to be about 30GiB, the base system itself isn't large, but additional software is probably to be added along the operational system life.

#### Home Partition (/home)

The additionally home partition is recommended for a bare metal installation, I personally recommend to be the most part of your disk — Since this is where your personal files are going to be stored.

#### Swap Partition

Swap is never good, if you still want a swap partition I would suggest around 4GiB. But, if your disk space is limited, use around 2GiB or simple don't use it.

#### ESP Partition

The ESP — EFI System Partition — normally is located at ```/boot/efi```, and also has a recommeded size about 128MiB to 256MiB. Yet, if you don't have a limited disk storage, I recommend around 512MiB to 1GiB.

### 3.2 Recommended Tools

#### fdisk

fdisk is one of the most widely CLI partitionating tools. It has been part of a lot of operational systems, such as DOS, IBM OS/2, has as well ports to FreeBSD, NetBSD, OpenBSD and DragonFly BSD.

**Examples:**

Lists the avaliable disks and they partitions:

```sh
$ fdisk -l
Disk /dev/loop0: 958.46 MiB, 1005015040 bytes, 1962920 sectors
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes


Disk /dev/sda: 50 GiB, 53687091200 bytes, 104857600 sectors
Disk model: QEMU HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
$ 
```

Or `fdisk -x`:

```sh
$ fdisk -x
Disk /dev/loop0: 958.46 MiB, 1005015040 bytes, 1962920 sectors
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes


Disk /dev/sda: 50 GiB, 53687091200 bytes, 104857600 sectors
Disk model: QEMU HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
$ 
```

Opens a disk for partitionating:

```sh
$ fdisk /dev/sda 

Welcome to fdisk (util-linux 2.40.2).
Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table.
Created a new DOS (MBR) disklabel with disk identifier 0xc8a0fac9.

Command (m for help): 
```

Print the partition table:

```sh
Command (m for help): p
Disk /dev/sda: 50 GiB, 53687091200 bytes, 104857600 sectors
Disk model: QEMU HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0xc8a0fac92
```

Creates a GPT partition:

```sh
Command (m for help): g
Created a new GPT disklabel (GUID: 760C9485-7E0C-4781-825A-A82117B24999).

Command (m for help): 
```

Write the changes to the partition table and quit:

```sh
Command (m for help): w
The partition table has been altered.
Calling ioctl() to re-read partition table.
Syncing disks.

$ 
```

Discard the changes and quit:

```
Command (m for help): q

$ 
```

#### cfdisk

cfdisk is really similar to fdisk, the main difference is a ncurses-based TUI. If you prefer TUI over CLI or desire a begginer-friendly option, this is probably the best choice.

**Examples:**

Opens a disk for partitionating:

```sh
$ cfdisk /dev/sda 
```

#### parted

GNU Parted is one of the most flexible, versatible and advanced partitionating tool. It may be complicated when using for the first time, but after you learn how to use it, Parted becomes one of the most powerful tools for partitionating.

P.S. Parted automatically saves the partition table to the disk after every instruction.

**Examples:**

Opens a disk for partitionating:

```sh
$ parted /dev/sda 
GNU Parted 3.7
Using /dev/sda
Welcome to GNU Parted! Type 'help' to view a list of commands.
(parted)
```

Print the partition table:

```sh
(parted) print
print
Error: /dev/sda: unrecognised disk label
Model: ATA QEMU HARDDISK (scsi)
Disk /dev/sda: 53.7GB
Sector size (logical/physical): 512B/512B
Partition Table: unknown
Disk Flags: 
```

Creates a GPT label:

```sh
(parted) mklabel gpt
mklabel gpt
(parted)
```

Creates a partition with the name `esp`, with 1GiB (1023MiB to be precise):

```sh
(parted) mkpart esp 1MiB 1GiB                                             
mkpart esp 1MiB 1GiB
(parted)
```

Enables the `esp` flag on the partition 1:

```sh

(parted) set 1 esp on                                                     
set 1 esp on
(parted)                                                                  
```

Quit:

```sh
(parted) quit                                                             
quit
Information: You may need to update /etc/fstab.

$
```

### 3.3 ext4 and btrfs

After partitionating your disk, is time to format each partition to a filesystem. The most commons one are ext4 and btrfs.

#### ext4

The widely used and reliable journaling filesystem for Linux. If you don't like complexity, prefers a relatively simple and well documentated filesystem, this is probably your choice:

**Workflow**:

Create a FAT32 filesystem, initialize and activate the swap partition:

```sh
mkfs.fat -F32 /dev/sda1
mkswap /dev/sda2 && swapon /dev/sda2
```

Create a ext4 filesystem:

```sh
mkfs.ext4 /dev/sda3
mkfs.ext4 /dev/sda4 # if you created a home partition
```

#### btrfs

**Workflow**:

Create a FAT32 filesystem, initialize and activate the swap partition:

```sh
mkfs.fat -F32 /dev/sda1 
mkswap /dev/sda2 && swapon /dev/sda2
```

Create a btrfs filesystem and mount it temporarily:

```sh
mkfs.btrfs /dev/sda3
mount /dev/sda3 /mnt/
```

Create root and home subvolumes:

```sh
btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
umount /mnt
```

### 3.4. Mounting

Set the Lithic environment variable and create `$LIT`:

```sh
export LIT=/mnt/LIT
mkdir -p $LIT
```

#### ext4

Mount the root partition:

```sh
mount /dev/sda3 $LIT
```

For a separately home partition:

```sh
mkdir $LIT/home
mount /dev/sda4 $LIT/home
```

#### btrfs

Mount the root subvolume:

```sh
mount -o subvol=@ /dev/sda3 $LIT
```

For a separately home subvolume:

```sh
mkdir -p $LIT/home
mount -o subvol=@home /dev/sda3 $LIT/home
```

#### ESP (EFI System Partition)

Create the `/boot/efi` directory and mount the ESP on it:

```sh
mkdir -p $LIT/boot/efi
mount /dev/sda1 $LIT/boot/efi
```

## 4.0 rootfs (Root filesystem)

Lithic uses the usr-merged root filesystem convention with unified library directory. 

i.e., `/bin` and `/sbin` are respectively symlinks to `/usr/bin` and `/usr/sbin`, while `/lib`, `/lib64` and `/usr/lib64` are symlinks to `/usr/lib`. 

```sh
mkdir -pv $LIT/etc $LIT/root $LIT/home $LIT/var $LIT/usr $LIT/tmp $LIT/usr/bin $LIT/usr/sbin $LIT/usr/lib

ln -sfv usr/bin $LIT/bin
ln -sfv usr/lib $LIT/lib
ln -sfv usr/lib $LIT/lib64
ln -sfv lib $LIT/usr/lib64
ln -sfv usr/sbin $LIT/sbin
```

You may be asking youself why this guide uses relative symlinks instead of absolutes ones. Well, as we are going to first compile the basic software on the host and then install on `$LIT` using `DESTDIR`, some packages (such as musl) could install some files on the wrong destination.

e.g., if `$LIT/usr/lib` was a absolute symlink to `/usr/lib`, musl would install `ld-musl-x86_64.so.1` in the host `/usr/lib`, instead of `$LIT/usr/lib`

**Final Directory Structure**:

```text
/tmp/LIT
├── bin -> usr/bin
├── boot
│   └── efi
├── etc
├── home
├── lib -> usr/lib
├── lib64 -> usr/lib
├── lost+found
├── root
├── sbin -> usr/sbin
├── tmp
├── usr
│   ├── bin
│   ├── lib
│   ├── lib64 -> lib
│   └── sbin
└── var
```

## 5.0 Basic Software

### Fetch The Sources

```sh
cd
git clone https://github.com/hltloop
cd lithic-linux
scripts/01-check-commands.sh && scripts/02-fetch-sources.sh
```

P.S. You can also get the software by yourself if desired.

### Building

#### 5.1 musl

```sh
cd $LIT/tools
tar xvf musl-1.2.6.tar.gz 
cd musl-1.2.6/

./configure --prefix=/usr
make -j$(nproc)

make DESTDIR=$LIT install
```

#### 5.2 busybox

```sh
cd $LIT/tools
tar xvf busybox-1.38.0.tar.bz2
cd busybox-1.38.0/

make defconfig
sed -i 's|CONFIG_TC=y|CONFIG_TC=n|' .config
sed -i 's|# CONFIG_STATIC is not set|CONFIG_STATIC=y|' .config
make -j$(nproc)

cp busybox $LIT/usr/bin/busybox
ln -sf busybox $LIT/usr/bin/sh
```

- `sed -i 's|CONFIG_TC=y|CONFIG_TC=n|' .config`: Fixes the bug 15934 (TCA_CBS_MAX).
- `sed -i 's|# CONFIG_STATIC is not set|CONFIG_STATIC=y|' .config`: Even if this is optionally, I highly recommend to enable static, mostly because if the libc breaks, we still have a shell to fix everything.


#### 5.3 kernel headers

```sh
cd $LIT/tools
tar xvf linux-7.3.8.tar.xz
cd linux-7.3.8

make mrproper
make headers
find usr/include -type f ! -name '*.h' -delete

cp -rv usr/include $LIT/usr
```
#### 5.4 libc++

```sh
cd $LIT/tools/
tar xvf llvm-project-23.1.7.src.tar.xz 
cd llvm-project-23.1.7.src

cmake -S runtimes -B build -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX=/usr \
	-DLLVM_ENABLE_RUNTIMES="libcxx;libcxxabi;libunwind;compiler-rt" \
	-DLLVM_USE_LINKER=lld \
	-DCOMPILER_RT_BUILD_SANITIZERS=OFF \
	-DCOMPILER_RT_BUILD_LIBFUZZER=OFF  \
	-DCOMPILER_RT_BUILD_XRAY=OFF       \
	-DCOMPILER_RT_BUILD_PROFILE=OFF    \
	-DCOMPILER_RT_BUILD_CTX_PROFILE=OFF \
	-DCOMPILER_RT_BUILD_MEMPROF=OFF    \
	-DCOMPILER_RT_BUILD_ORC=OFF        \
	-DLIBCXX_HAS_MUSL_LIBC=ON
cd build
ninja -j$(nproc)

DESTDIR=$LIT ninja install-cxx install-cxxabi install-unwind install-compiler-rt
```

##### Why is `compiler-rt` necessary?

When the compiler turns the code into machine code, some instruction are **not** turned into a single CPU instruction, some instructions such dividing 128-bit integers, are turned into functions calls (like `__divi3`). And those calls must exist on a library. There's also `crtbegin.o` and `crtend.o`, that are linked together on the file at the end.

### 5.5 clang and lld

```sh
cd $LIT/tools/llvm-project-23.1.7.src
rm -rf build/

cmake -S llvm -B build -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX=/usr \
	-DLLVM_ENABLE_PROJECTS='clang;lld' \
	-DLLVM_DEFAULT_TARGET_TRIPLE=x86_64-unknown-linux-musl \
	-DCLANG_DEFAULT_RTLIB=compiler-rt \
	-DCLANG_DEFAULT_UNWINDLIB=libunwind \
	-DCLANG_DEFAULT_LINKER=lld \
	-DCMAKE_C_COMPILER=clang \
	-DCMAKE_CXX_COMPILER=clang++ \
	-DLLVM_LIBDIR_SUFFIX=64 \
	-DLLVM_ENABLE_ZLIB=OFF \
	-DLLVM_ENABLE_ZSTD=OFF \
	-DLLVM_USE_LINKER=lld \
	-DLLVM_TARGETS_TO_BUILD=X86
cd build

ninja -j$(nproc)
DESTDIR=$LIT ninja install
```

- `-DLLVM_ENABLE_ZLIB=OFF` and `-DLLVM_ENABLE_ZSTD=OFF`: Both prevent the clang to be linked against the host **zlib** annd **zstd**.

#### 5.6 make

```sh
cd $LIT/tools
tar xf make-4.4.tar.gz
cd make-4.4/
./configure --prefix=/usr
make -j$(nproc)
install -m 755 make $LIT/usr/bin/make
```

## 8.0 Chroot

### 8.1 Prepare and chroot

```sh
cd $LIT
mkdir proc sys run dev
mount --rbind /dev dev/
mount --make-rslave dev/
mount -t proc proc proc/
mount -t sysfs sysfs sys/
mount -t tmpfs tmpfs run/
chroot $LIT /bin/sh
```

### 8.2 Create clang and busybox symlinks

```sh
busybox --install /bin

ln -sfv clang /usr/bin/cc
ln -sfv clang++ /usr/bin/c++
ln -sfv clang-cpp /usr/bin/cpp

ln -sfv llvm-ar /usr/bin/ar
ln -sfv llvm-nm /usr/bin/nm
ln -sfv llvm-ranlib /usr/bin/ranlib
ln -sfv llvm-objdump /usr/bin/objdump
ln -sfv llvm-objcopy /usr/bin/objcopy
ln -sfv llvm-strip /usr/bin/strip
ln -sfv llvm-readelf /usr/bin/readelf
ln -sfv llvm-size /usr/bin/size
ln -sfv llvm-strings /usr/bin/strings
ln -sfv llvm-addr2line /usr/bin/addr2line
ln -sfv llvm-cxxfilt /usr/bin/c++filt
ln -sfv ld.lld /usr/bin/ld

d=/usr/lib64/clang/23/lib/x86_64-unknown-linux-musl
mkdir -p $d
ln -sfv /usr/lib/linux/libclang_rt.builtins-x86_64.a "$d/libclang_rt.builtins.a"
ln -sfv /usr/lib/linux/clang_rt.crtbegin-x86_64.o "$d/clang_rt.crtbegin.o"
ln -sfv /usr/lib/linux/clang_rt.crtend-x86_64.o "$d/clang_rt.crtend.o"
```

#### 8.3 DNS

```sh
cat > /etc/resolv.conf << 'EOF'
nameserver 1.1.1.1
nameserver 8.8.8.8
EOF
```

### 9 Zorn requisites

#### 9.1 zlib
```sh
cd /tools
tar xf zlib-1.4.tar.gz
cd zlib-1.4
./configure --prefix=/usr
make -j$(nproc)
make install
```
#### 9.2 gettext

```sh
cd /tools
tar xf gettext-1.0.tar.gz
cd gettext-1.0
./configure --prefix=/usr --disable-shared
make -j$(nproc)
make install
```

#### 9.4 perl
```sh
cd /tools
tar xf perl-5.44.0.tar.gz
cd perl-5.44.0/
./configure.gnu --prefix=/usr
sed -i 's|"$| -D_GNU_SOURCE"|' cflags
make -j$(nproc)
make install
```
#### 9.5 openssl

```sh
cd /tools
tar xf openssl-4.1.1.tar.gz
cd openssl-4.1.1
CC=clang ./Configure --prefix=/usr
make -j$(nproc)
make install
```
#### 9.6 curl

```sh
cd /tools
tar xf curl-8.21.0.tar.xz
cd curl-8.21.0
./configure --prefix=/usr --with-openssl --without-libpsl
make -j$(nproc)
make install
```
#### 9.7 cacert.pem
```sh
mkdir -p /etc/ssl/certs/
mv /tools/cacert.pem /etc/ssl/certs/cacert.pem
export CURL_CA_BUNDLE=/etc/ssl/certs/cacert.pem
```
#### 9.3 git

```sh
cd /tools
tar xf git-2.55.0.tar.xz
cd git-2.55.0
./configure --prefix=/usr --with-curl
make NO_RUST=1 -j$(nproc)
make NO_RUST=1 install
```
## 10. Zorn

```sh
cd
git clone https://github.com/hltloop/zorn-manager

```
