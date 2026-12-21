#!/bin/sh

# create-appimage.sh
#
# Copyright 2026 Mission Center Developers
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
# SPDX-License-Identifier: GPL-3.0-or-later

set -eux

export SRC_PATH=${SRC_PATH:-"$(pwd)"}
export VERSION="${VERSION_STRING:-1.0.0}"

unset DISPLAY
unset WAYLAND_DISPLAY

ARCH="$(uname -m)"
SHARUN="https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/refs/heads/main/useful-tools/quick-sharun.sh"
EXTRA_PACKAGES="https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/refs/heads/main/useful-tools/get-debloated-pkgs.sh"

wget "$SHARUN" -O ./quick-sharun
chmod +x ./quick-sharun

wget "$EXTRA_PACKAGES" -O ./get-debloated-pkgs
chmod +x ./get-debloated-pkgs

export ICON="/usr/share/icons/hicolor/scalable/apps/io.github.zawarbaigofficial.InfinityTaskManager.svg"
export DESKTOP="/usr/share/applications/io.github.zawarbaigofficial.InfinityTaskManager.desktop"
export OUTPATH="$SRC_PATH/"
export OUTNAME="Infinity-Task-Manager-$ARCH.AppImage"
export UPINFO="gh-releases-zsync|zawarbaigofficial|Infinity-Task-Manager|latest|$OUTNAME.zsync"

./get-debloated-pkgs --add-common --prefer-nano

./quick-sharun /usr/bin/infinity-task-manager /usr/bin/infinity-task-manager-magpie
./quick-sharun --make-appimage

mv "$OUTPATH/$OUTNAME" "$OUTPATH/Infinity-Task-Manager-$ARCH.AppImage"
chmod +x "$OUTPATH/Infinity-Task-Manager-$ARCH.AppImage"
