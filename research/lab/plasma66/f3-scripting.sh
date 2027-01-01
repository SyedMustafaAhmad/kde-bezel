#!/bin/bash
# Panel scripting on 6.6: the properties the plan uses, floatingApplets, --resetLayout.
. /repo/plasma66/lib66.sh
P='function dump(p){return "location="+p.location+" height="+p.height+" floating="+p.floating+" floatingApplets="+p.floatingApplets+" lengthMode="+p.lengthMode+" alignment="+p.alignment+" opacity="+p.opacity+" hiding="+p.hiding+" min="+p.minimumLength+" max="+p.maximumLength+" offset="+p.offset;}'
RC=$XDG_CONFIG_HOME/plasmashellrc
rc() { grep -v '^$' "$RC" | sed -n "/PlasmaViews/,/Updates/p" | grep -v "Updates\|performed" | tr '\n' ' '; echo; }
sleep 7
echo "== stock";  js "$P print(dump(panels()[0]))"; rc; /repo/plasma66/shot66.sh /lab/p0.png >/dev/null
echo "== set every property of the plan on the existing panel"
js "$P var p=panels()[0]; p.floating=false; p.height=40; p.lengthMode='custom'; p.minimumLength=900; p.maximumLength=900; p.alignment='left'; p.opacity='opaque'; p.hiding='none'; print(dump(p))"; sleep 2; rc; /repo/plasma66/shot66.sh /lab/p1.png >/dev/null
js "$P var p=panels()[0]; p.floating=true; p.height=52; p.lengthMode='fit'; p.alignment='center'; p.opacity='translucent'; p.hiding='dodgewindows'; print(dump(p))"; sleep 2; rc; /repo/plasma66/shot66.sh /lab/p2.png >/dev/null
js "$P var p=panels()[0]; p.hiding='autohide'; print(dump(p)); p.hiding='windowsgobelow'; print('\n'+dump(p)); p.hiding='none'; p.lengthMode='fill'; p.opacity='adaptive'; print('\n'+dump(p))"; sleep 2; rc
echo "== floatingApplets"
js "$P var p=panels()[0]; print('in p: '+('floatingApplets' in p)+', typeof: '+typeof p.floatingApplets); p.floatingApplets=true; print('\nafter =true: '+p.floatingApplets+' typeof '+typeof p.floatingApplets+'\n'+dump(p)+'\nscript went on');"; sleep 2; rc
js "'use strict'; var p=panels()[0]; p.floatingApplets=true; print('strict mode: '+p.floatingApplets)"; sleep 1
echo "   read back in a new script: $(js 'print(typeof panels()[0].floatingApplets)')"
echo "   writing the key by hand:"; kwriteconfig6 --file plasmashellrc --group PlasmaViews --group "Panel $(js 'print(panels()[0].id)')" --key floatingApplets 1; rc
echo "== --resetLayout with the theme's layout script"
plasma-apply-lookandfeel -a org.example.f66.dark --resetLayout >/dev/null 2>&1; sleep 9
js "$P print('panels='+panels().length+' '); panels().forEach(p=>print(dump(p)+' ['+p.widgets().map(w=>w.type.replace('org.kde.plasma.','')).join(',')+']\n'))"; rc; /repo/plasma66/shot66.sh /lab/p3.png >/dev/null
echo "== other scripting calls"
js 'print("gridUnit="+gridUnit+" screen="+screenGeometry(0).width+"x"+screenGeometry(0).height+" count="+screenCount+" applicationExists="+applicationExists("org.kde.konsole.desktop")+" immut="+immutability()+" ver="+(typeof applicationVersion!="undefined"?applicationVersion:"n/a"))'
js 'this is not javascript'
echo "== a layout script that sets floatingApplets (theme layout file edited)"
echo 'panel.floatingApplets = true; panel.addWidget("org.kde.plasma.showdesktop");' >> "$XDG_DATA_HOME/plasma/look-and-feel/org.example.f66.dark/contents/layouts/org.kde.plasma.desktop-layout.js"
plasma-apply-lookandfeel -a org.example.f66.dark --resetLayout >/dev/null 2>&1; sleep 9
js "$P panels().forEach(p=>print(dump(p)+' ['+p.widgets().map(w=>w.type.replace('org.kde.plasma.','')).join(',')+']\n'))"
