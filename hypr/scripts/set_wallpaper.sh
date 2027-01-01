#!/bin/bash
set -eu

if [[ $# != 1 || -z $1 ]]; then
  echo "Usage: ${0##*/} <image-path>" >&2
  exit 2
fi

if [[ ! -f $1 || ! -r $1 ]]; then
  echo "Cannot read wallpaper file: $1" >&2
  exit 1
fi

# Hyprpaper resolves relative paths from its own working directory.
wallpaper=$(realpath -- "$1")
exec hyprctl hyprpaper wallpaper ",$wallpaper,cover"
