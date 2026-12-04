#!/system/bin/sh

# 1. Disable SELinux enforcing to ensure unrestricted mount propagation
setenforce 0

# 2. Wait until internal storage media directory is ready
while [ ! -d /data/media/0 ]; do
	sleep 1
done

# 3. Mount virtio-9p shared folder with 512KB msize for high-speed I/O
mkdir -p /mnt/horizon_host
mount -t 9p -o trans=virtio,version=9p2000.L,nosuid,nodev,rw,msize=524288 horizon_share /mnt/horizon_host

# 4. Bind mount into all storage namespaces for Java and C++ compatibility
mkdir -p /data/media/0/games/horizon
nsenter -t 1 -m -- mount --bind /mnt/horizon_host /data/media/0/games/horizon
nsenter -t 1 -m -- mount --bind /mnt/horizon_host /mnt/runtime/default/emulated/0/games/horizon
nsenter -t 1 -m -- mount --bind /mnt/horizon_host /mnt/runtime/read/emulated/0/games/horizon
nsenter -t 1 -m -- mount --bind /mnt/horizon_host /mnt/runtime/write/emulated/0/games/horizon
nsenter -t 1 -m -- mount --bind /mnt/horizon_host /storage/emulated/0/games/horizon

# 5. Grant required permissions to Horizon package
PKG="com.zhekasmirnov.horizon"
appops set $PKG MANAGE_EXTERNAL_STORAGE allow
pm grant $PKG android.permission.READ_EXTERNAL_STORAGE
pm grant $PKG android.permission.WRITE_EXTERNAL_STORAGE
pm grant $PKG android.permission.RECORD_AUDIO
