@echo off
color 0a
cd ..
@echo on
echo Installing dependencies...
echo This might take a few moments depending on your internet speed.
haxelib install openfl 9.3.3 --skip-dependencies
haxelib install flixel 5.6.1 --skip-dependencies
haxelib install flixel-addons 3.2.2 --skip-dependencies
haxelib install flixel-tools 1.5.1 --skip-dependencies
haxelib install hscript-iris 1.1.3
haxelib install tjson 1.4.0
haxelib install hxdiscord_rpc 1.2.4
haxelib install hxvlc 2.0.1 --skip-dependencies
haxelib install format
haxelib install hxp
haxelib install crossbyte
haxelib install lime
haxelib set openfl 9.3.3

echo Installing Nintendo Switch stack...
haxelib install libhxcpp
haxelib run libhxcpp setup
haxelib git hx-nx-runtime https://github.com/Slushi-Github/HxNXRuntime.git
haxelib git lime-switch https://github.com/Slushi-Github/lime-switch.git
haxelib git hx_libnx https://github.com/Slushi-Github/hx_libnx.git

haxelib git flxanimate https://github.com/Dot-Stuff/flxanimate 768740a56b26aa0c072720e0d1236b94afe68e3e
haxelib git linc_luajit https://github.com/superpowers04/linc_luajit 1906c4a96f6bb6df66562b3f24c62f4c5bba14a7
haxelib git funkin.vis https://github.com/FunkinCrew/funkVis 22b1ce089dd924f15cdc4632397ef3504d464e90
haxelib git grig.audio https://gitlab.com/haxe-grig/grig.audio.git cbf91e2180fd2e374924fe74844086aab7891666
echo Finished!
pause
