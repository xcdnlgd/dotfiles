#!/bin/bash
# Re-enumerate the xHCI controller when the VXE V3 mouse failed to enumerate
# during a cold boot.
#
# The mouse needs longer to bring its USB interface up than the kernel's five
# enumeration retries allow, and the kernel never retries on its own.  If the
# device is still missing, unbind/rebind the controller to force a fresh
# enumeration (the software equivalent of re-plugging the cable).
set -u

VENDOR=373b
PRODUCT=1213
PCI_DEV=0000:0b:00.3
DRIVER=/sys/bus/pci/drivers/xhci_hcd

log() { logger -t vxe-mouse-reenumerate -- "$*"; }

mouse_present() {
    local f dev
    for f in /sys/bus/usb/devices/*/idVendor; do
        [ -e "$f" ] || continue
        [ "$(cat "$f" 2>/dev/null)" = "$VENDOR" ] || continue
        dev=${f%/idVendor}
        if [ "$(cat "$dev/idProduct" 2>/dev/null)" = "$PRODUCT" ]; then
            return 0
        fi
    done
    return 1
}

reenumerate() {
    log "mouse not enumerated, rebinding $PCI_DEV"
    echo "$PCI_DEV" >"$DRIVER/unbind" || return 1
    sleep 2
    echo "$PCI_DEV" >"$DRIVER/bind" || return 1
}

wait_for_mouse() {
    local deadline=$((SECONDS + $1))
    while [ "$SECONDS" -lt "$deadline" ]; do
        mouse_present && return 0
        sleep 5
    done
    return 1
}

[ -e "$DRIVER/$PCI_DEV" ] || { log "$PCI_DEV not present, nothing to do"; exit 0; }

# Give the mouse some time to finish its slow cold-boot initialisation first.
wait_for_mouse 15 && exit 0

for _ in 1 2 3; do
    reenumerate
    if wait_for_mouse 30; then
        log "mouse enumerated"
        exit 0
    fi
done

log "mouse still missing after 3 re-enumerations"
exit 1
