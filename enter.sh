# Mount
mount --rbind /dev rootsys/dev
mount --make-rslave rootsys/dev
mount --rbind /sys rootsys/sys
mount --make-rslave rootsys/sys
mount --rbind /proc rootsys/proc
mount --make-rslave rootsys/proc
unshare --uts chroot rootsys /bin/bash

# rootsys
mount --make-rprivate rootsys/dev
mount --make-rprivate rootsys/sys
mount --make-rprivate rootsys/proc
umount -Rl rootsys/{dev,sys,proc}
