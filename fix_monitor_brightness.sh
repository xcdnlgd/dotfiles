#!/bin/bash
set -ex

mkdir -p ~/.local/bin ~/.config/systemd/user
ln -sf "$PWD/.local/bin/monitor-brightness" ~/.local/bin/monitor-brightness
ln -sf "$PWD/.config/systemd/user/monitor-brightness.service" ~/.config/systemd/user/monitor-brightness.service

systemctl --user daemon-reload
systemctl --user enable --now monitor-brightness.service
