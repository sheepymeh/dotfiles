#!/bin/bash
set -euo pipefail

# Swap left/right Option and Command keys.
SWAP_JSON='{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0x7000000E2,"HIDKeyboardModifierMappingDst":0x7000000E3},
  {"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E2},
  {"HIDKeyboardModifierMappingSrc":0x7000000E6,"HIDKeyboardModifierMappingDst":0x7000000E7},
  {"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E6}
]}'

MODE="${1:-"apply"}"

# Match only external physical non-Apple keyboards (`--matching keyboard` filters
# to UsagePage=1, Usage=6; awk checks Transport=USB/Bluetooth* and Built-In=0).
# Exclude all Apple / internal Vendor IDs:
#   0x0000 = Apple Silicon aggregate / virtual HID
#   0x004C = Apple Bluetooth SIG
#   0x05AC = Apple USB-IF
DEVICES=$(hidutil list --matching keyboard | awk '
  /VendorID/ && /Built-In/ {
    for (i = 1; i <= NF; i++) c[$i] = i
    ready = c["VendorID"] && c["ProductID"] && c["Transport"] && $NF == "Built-In"
    next
  }

  ready &&
  $c["VendorID"]  ~ /^0x[0-9a-fA-F]+$/ &&
  $c["ProductID"] ~ /^0x[0-9a-fA-F]+$/ &&
  tolower($c["VendorID"]) !~ /^0x0*(0|4c|5ac)$/ &&
  $c["Transport"] ~ /^(USB|Bluetooth)/ &&
  $NF == "0" &&
  !seen[$c["VendorID"], $c["ProductID"]]++ {
    print $c["VendorID"], $c["ProductID"]
  }

  END {
    if (NR > 0 && !ready) {
      print "Error: Could not identify hidutil list columns." > "/dev/stderr"
      exit 2
    }
  }
')
if [[ -z "$DEVICES" ]]; then
  echo "No external non-Apple keyboards detected."
  exit 0
fi

while read -r vid pid; do
  pref_key="com.apple.keyboard.modifiermapping.$(( vid ))-$(( pid ))-0"

  case "$MODE" in
    apply)
      # Apply immediately via hidutil only on first setup; if defaults already
      # existed, WindowServer loaded it at login/attach and hidutil would double-swap.
      if ! defaults -currentHost read -g "$pref_key" >/dev/null 2>&1; then
        hidutil property --matching "{\"VendorID\":$vid,\"ProductID\":$pid}" --set "$SWAP_JSON"
      fi

      defaults -currentHost write -g "$pref_key" -array \
        '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771298</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771299</integer></dict>' \
        '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771299</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771298</integer></dict>' \
        '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771302</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771303</integer></dict>' \
        '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771303</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771302</integer></dict>'
      ;;
    reset)
      defaults -currentHost delete -g "$pref_key" || true
      hidutil property --matching "{\"VendorID\":$vid,\"ProductID\":$pid}" --set '{"UserKeyMapping":[]}'
      ;;
    *)
      echo "Error: Invalid mode '$MODE'. Use 'apply' or 'reset'." >&2
      exit 1
      ;;
  esac
  printf "Processed VendorID=%s ProductID=%s (%s)\n\n" "$vid" "$pid" "$pref_key"
done <<< "$DEVICES"
