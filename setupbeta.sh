#!/bin/bash
ROOTFS_MARKER="rootsys/.done_debootstrap"
if [ ! -f "$ROOTFS_MARKER" ]; then
	debootstrap questing ./rootsys http://archive.ubuntu.com/ubuntu/
	cp ./finishbeta.sh rootsys/bin
	chmod +x rootsys/bin/finishbeta.sh
	echo "nameserver 8.8.8.8" > rootsys/etc/resolv.conf
	
	# Mount
	mount --rbind /dev rootsys/dev
	mount --make-rslave rootsys/dev
	mount --rbind /sys rootsys/sys
	mount --make-rslave rootsys/sys
	mount --rbind /proc rootsys/proc
	mount --make-rslave rootsys/proc
	chroot rootsys /bin/finishbeta.sh

	# rootsys
	mount --make-rprivate rootsys/dev
	mount --make-rprivate rootsys/sys
	mount --make-rprivate rootsys/proc
	umount -Rl rootsys/{dev,sys,proc}
fi
