#!/usr/bin/env bash

# ------------------------------------------------------------
# Yocto Build Setup Script
# ------------------------------------------------------------

# --- Variables -----------------------------------------------------------
CONFIG_PATH="$(pwd)/sources/meta-mst/conf/templates/default"
MST_META_SCRIPTS="$(pwd)/sources/meta-mst/scripts"
# --- Usage function -----------------------------------------------------------
usage() {
    echo "Usage: $0 [build-directory]"
    echo "  -h, --help      Show this help and exit"
}

# --- Parameter handling -------------------------------------------------------
if [[ $# -gt 1 ]]; then
    echo "Error: Too many parameters."
    usage
    return 1
fi

build_dir=""

if [[ $# -eq 1 ]]; then
    case "$1" in
        -h|--help)
            usage
            return 0
            ;;
        *)
            build_dir="$1"
            ;;
    esac
fi

# --- Check MACHINE environment variable --------------------------------------
if [[ -z "$MACHINE" ]]; then
    echo "Error: MACHINE environment variable is not set!"
    return 1
fi

# If no parameter was given → build_dir=build-$MACHINE
if [[ -z "$build_dir" ]]; then
    build_dir="build-$MACHINE"
fi

# --- Check if build_dir already exists ---------------------------------------
if [[ -d "$build_dir" ]]; then
    build_dir_needed=false
else
    build_dir_needed=true
fi

# --- Create build_dir if needed ----------------------------------------------
if [[ "$build_dir_needed" == true ]]; then
    echo "Creating build directory: $build_dir"
    mkdir -p "$build_dir" || { echo "Failed to create $build_dir"; return 1; }
fi

# --- Case statement for config_file -------------------------------------
case "$MACHINE" in
    raspberrypi4-64)
        config_file="$CONFIG_PATH/bblayers.conf.raspberrypi"
        ;;
    *)
        echo "Error: No config defined for MACHINE='$MACHINE'"
        return 1
        ;;
esac

# --- Case statement for config_file related to Distro -------------------------------------
case "$DISTRO" in
    mst-b2qt)
        add_config_file="$CONFIG_PATH/bblayers.conf.boot2qt"
        ;;
    *)
        echo "Default Distro is poky"
        
        ;;
esac

# --- Create conf directory inside build_dir ----------------------------------
mkdir -p "$build_dir/conf"

# --- Copy config file ---------------------------------------------------------
if [[ ! -f "$config_file" ]]; then
    echo "Error: Config file not found: $config_file"
    return 1
fi

cp "$config_file" "$build_dir/conf/bblayers.conf" || {
    echo "Failed to copy bblayer file."
    return 1
}

# --- Check if ditro is selected---------------------------------------------------------
if [ -v add_config_file ]; then
    echo "Selected Distro: $DISTRO"
    
    cat $add_config_file >> "$build_dir/conf/bblayers.conf" || {
    echo "Failed to add bblayer extensions."
    return 1
    }

fi

cp "$CONFIG_PATH/local.conf.sample" "$build_dir/conf/local.conf" || {
    echo "Failed to copy local config file."
    return 1
}

cat <<EOF >> $build_dir/conf/local.conf
MACHINE = "$MACHINE"
DL_DIR ="\${BSPDIR}/../downloads"
SSTATE_DIR = "\${BSPDIR}/../sstate-cache"
EOF

if [ "$MACHINE" = "raspberrypi4-64" ] && [ "$DISTRO" = "mst-b2qt" ]; then
    cat $CONFIG_PATH/local.conf.rpi.boot2qt >> "$build_dir/conf/local.conf" || {
    echo "Failed to add local.conf extensions."
    return 1
    }

elif [ "$MACHINE" = "raspberrypi4-64" ]; then
    cat <<EOF >> $build_dir/conf/local.conf
LICENSE_FLAGS_ACCEPTED:append:rpi = "\
    synaptics-killswitch \
    commercial_gstreamer1.0-omx \
"
EOF
fi


cp "$MST_META_SCRIPTS/build.sh" "$build_dir/" || {
    echo "Failed to copy build file."
    return 1
}

source sources/poky/oe-init-build-env ${1} > /dev/null

echo "Yocto build setup completed successfully."
echo "Build directory: $build_dir"

