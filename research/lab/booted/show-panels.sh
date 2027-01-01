#!/bin/bash
busctl --user --timeout=10 call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s 'panels().forEach(p => print([p.id,p.location,p.height,p.floating,p.opacity,p.lengthMode,p.hiding,p.alignment,p.screen].join(" ") + " | "))'
