#!/bin/bash
sleep 12
mkdir -p /lab/shots
time spectacle -b -n -f -o /lab/shots/first.png; sleep 1
ls -l /lab/shots
qdbus6 org.kde.KWin /KWin supportInformation | grep -iE 'compositing|opengl|renderer|scale|geometry' 
