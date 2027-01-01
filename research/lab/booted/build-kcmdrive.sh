#!/bin/bash
# build-kcmdrive.sh - (root, inside) needs gcc from the distribution
I=/usr/include; g++ -std=c++20 -fPIC -o /usr/local/bin/kcmdrive /repo/booted/kcmdrive.cpp -I$I/qt6 -I$I/qt6/QtCore -I$I/qt6/QtGui -I$I/qt6/QtWidgets -I$I/KF6/KCoreAddons -I$I/KF6 -lQt6Widgets -lQt6Gui -lQt6Core -lKF6CoreAddons
