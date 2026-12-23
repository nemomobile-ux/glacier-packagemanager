#!/bin/bash
# Every theme icon the QML asks for (image://theme/NAME) exists in the Glacier theme; a missing one shows as an empty
# circle. Usage: theme-icons.sh SOURCE_DIR [ICON_DIR]
SOURCE=$1
ICONS=${2:-/usr/share/themes/glacier/fontawesome/icons}
FAILED=0
for name in $(grep -r -h -o -E 'image://theme/[A-Za-z0-9_-]+' --include=*.qml "$SOURCE" | sed 's|image://theme/||' | sort -u)
do
    if ! ls "$ICONS/$name".* > /dev/null 2>&1; then
        echo "FAIL  no icon $name in $ICONS"
        FAILED=1
    fi
done
exit $FAILED
