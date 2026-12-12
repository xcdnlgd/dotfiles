#!/bin/bash
set -ex

install -m 0755 ./vxe-mouse-reenumerate.sh /usr/local/bin/vxe-mouse-reenumerate
install -m 0644 ./vxe-mouse-reenumerate.service /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now vxe-mouse-reenumerate.service
