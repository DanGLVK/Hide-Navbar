#!/system/bin/sh

# ---------------------------------------------------------
# 1. KEYBOARD PROPERTY CHECK
# If none of the specific Rboard/Gboard modules are installed,
# adjust the Google Keyboard padding property.
# ---------------------------------------------------------
MOD_DIR="/data/adb/modules"

if [ ! -f "$MOD_DIR/rboard-themes_addon/system.prop" ] && \
   [ ! -f "$MOD_DIR/gboardnavbar/system.prop" ] && \
   [ ! -f "$MOD_DIR/rboard-themes/system.prop" ]; then

    # Apply the property only when the above files do NOT exist
    resetprop ro.com.google.ime.kb_pad_port_b 1.0

fi

# ---------------------------------------------------------
# 2. BOOT COMPLETION CHECK
# Wait in a loop until Android signals that booting is 100% finished.
# ---------------------------------------------------------
while [ "$(getprop sys.boot_completed | tr -d '\r')" != "1" ]; do
    sleep 1
done

# Give the system an extra 4 seconds to stabilize before applying overlays
sleep 4

# ---------------------------------------------------------
# 3. ENABLE OVERLAYS
# Loop through a predefined list of overlays to enable them
# one by one, pausing for 1 second between each.
# ---------------------------------------------------------
OVERLAYS="
com.android.internal.systemui.navobar.gestural
dan.overlaya
dan.overlayb
dan.overlayd
dan.overlaye
dan.aosp
dan.overlayf
dan.overlayg
dan.overlay17hp
dan.overlay17ph
dan.overlay17hl
dan.overlay17tb
dan.overlay17tbs
dan.overlay17tbl
dan.sonymobile
dan.oneplus
dan.nothing
com.dan.overlayi
dan.transsion
"

for overlay in $OVERLAYS; do
    cmd overlay enable "$overlay"
    sleep 1
done

# ---------------------------------------------------------
# 4. XIAOMI NAVIGATION MODE WATCHER
# Only on Xiaomi/Redmi/POCO/HyperOS devices: keep navigation_mode
# set to 2 (gesture navigation) whenever it is changed away from 2.
# ---------------------------------------------------------
MANUFACTURER=$(getprop ro.product.manufacturer | tr '[:upper:]' '[:lower:]')
BRAND=$(getprop ro.product.brand | tr '[:upper:]' '[:lower:]')
MODEL=$(getprop ro.product.model | tr '[:upper:]' '[:lower:]')

IS_XIAOMI=false
if echo "$MANUFACTURER $BRAND $MODEL" | grep -qiE 'xiaomi|redmi|poco' || \
   [ -n "$(getprop ro.miui.ui.version.name)" ] || \
   [ -n "$(getprop ro.miui.ui.version.code)" ]; then
    IS_XIAOMI=true
fi

if [ "$IS_XIAOMI" = true ]; then
    while true; do
        if [ "$(settings get secure navigation_mode 2>/dev/null)" != "2" ]; then
            settings put secure navigation_mode 2
        fi
        sleep 5
    done
fi
