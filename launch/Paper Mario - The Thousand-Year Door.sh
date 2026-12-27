#!/bin/sh
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
exec "$root/.papercut-native-pixel2/run.sh"
