#!/bin/sh
# Four fixed virtual desktops with Dvorak home-row shortcuts.
# Needs a running Plasma session: KGlobalAccel only accepts shortcuts over D-Bus.
set -eu

kwriteconfig6 --file kwinrc --group Desktops --key Number 4
kwriteconfig6 --file kwinrc --group Desktops --key Rows 1
kwriteconfig6 --file kwinrc --group Plugins --key slideEnabled --type bool false
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure

META=268435456 CTRL=67108864 F1=16777264 # Qt::MetaModifier, Qt::ControlModifier, Qt::Key_F1

# set_keys COMPONENT FRIENDLY ACTION KEYCODE...
set_keys() {
    comp=$1 friendly=$2 action=$3
    shift 3
    # setForeignShortcut reports success without effect for an action its owner has not registered.
    if ! busctl --user call org.kde.kglobalaccel "/component/$comp" \
        org.kde.kglobalaccel.Component shortcutNames s default | grep -qF "\"$action\""; then
        echo "$comp/$action is not registered" >&2
        exit 1
    fi
    busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel \
        setForeignShortcut asai 4 "$comp" "$action" "$friendly" "$action" $# "$@"
}

# Free keys whose KDE defaults collide with the workspace bindings.
set_keys kwin KWin "Edit Tiles"
set_keys kwin KWin Overview
set_keys plasmashell plasmashell show-on-mouse-pos

i=0
for key in H T N S; do
    code=$(printf '%d' "'$key")
    set_keys kwin KWin "Switch to Desktop $((i + 1))" $((META + code)) $((CTRL + F1 + i))
    i=$((i + 1))
done
i=0
for key in M W V Z; do
    code=$(printf '%d' "'$key")
    set_keys kwin KWin "Window to Desktop $((i + 1))" $((META + code))
    i=$((i + 1))
done
