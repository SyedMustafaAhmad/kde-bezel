#!/bin/bash
# an account created before cachyos-kde-settings 5.0 (2026-12-09), when /etc/skel carried a complete Plasma configuration; package since upgraded
rm -rf "$HOME/.config"; cp -rT /lab/oldskel "$HOME"
