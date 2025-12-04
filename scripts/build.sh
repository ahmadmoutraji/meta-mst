#! /bin/bash

# Source the Yocto environment setup script.
# All output is suppressed. If sourcing fails, print an error and exit.
. ../sources/poky/oe-init-build-env . >/dev/null 2>&1 || {
    echo "ERROR: can't execute oe-init-build-env"
    exit 1
}
	
# Execute the command passed to this script via "$@".
# If the command fails, print an error message and exit.
"$@" || {
    echo "ERROR: command failed: $*"
    exit 1
}

