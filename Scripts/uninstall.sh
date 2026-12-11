#!/bin/bash
#
# Removes AppealingCompose. Run with: sudo Scripts/uninstall.sh
# Your custom combinations and imported XCompose file are kept, delete
# ~/Library/Containers/Wincohax.inputmethod.AppealingCompose to remove them too.
#

set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "Run it with sudo: sudo $0" >&2
    exit 1
fi

pkill -x AppealingCompose || true

rm -rf "/Library/Input Methods/AppealingCompose.app"

CONSOLE_USER=$(stat -f %Su /dev/console)
if [ -n "$CONSOLE_USER" ] && [ "$CONSOLE_USER" != "root" ]; then
    USER_HOME=$(dscl . -read "/Users/$CONSOLE_USER" NFSHomeDirectory | awk '{print $2}')
    rm -rf "$USER_HOME/Library/Input Methods/AppealingCompose.app"
fi

pkgutil --forget Wincohax.inputmethod.AppealingCompose >/dev/null 2>&1 || true

echo "AppealingCompose was removed. Log out and back in to clear it from the input menu."
