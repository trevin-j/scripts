#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(realpath "$0")")"
SCRIPT="$SCRIPT_DIR/screen-record-android.bash"

PREFIX="\033[0;35m[test-screen-record-android]\033[0m"

echo -e "$PREFIX Testing script: $SCRIPT"
echo -e "$PREFIX \033[0;33mNOTE\033[0m: This script doesn't programmatically verify the script behavior. It only runs the script in a mocked environment and prints the steps along the way. Verify output yourself to ensure correctness."

# --- Mock environment setup ---
# Create mock commands in PATH
TMPDIR="$(mktemp -d)"
PATH="$TMPDIR:$PATH"

# Mock adb command
cat <<'EOF' > "$TMPDIR/adb"
#!/usr/bin/env bash
prefix="\033[0;34m[mock adb]\033[0m"
if [[ "$1" == "shell" && "$2" == "settings" && "$3" == "get" ]]; then
    value=$((RANDOM % 256))
    # Log to stderr so the script only gets the raw value
    >&2 echo -e "$prefix ${*} -> $value"
    echo "$value"
elif [[ "$1" == "devices" ]]; then
    >&2 echo -e "$prefix Requested devices"
    echo "device"
else
    >&2 echo -e "$prefix ${*}"
fi
EOF
chmod +x "$TMPDIR/adb"

# Mock scrcpy command
cat <<'EOF' > "$TMPDIR/scrcpy"
#!/usr/bin/env bash
prefix="\033[0;33m[mock scrcpy]\033[0m"
echo -e "$prefix Pretending to run..."
sleep 1
echo -e "$prefix Done."
EOF
chmod +x "$TMPDIR/scrcpy"

# --- Test the script behavior ---

run_script() {
    echo -e "$PREFIX Running script with arguments: $*"
    bash "$SCRIPT" "$@"
}

run_script

echo -e "$PREFIX Finished blank run. Check the mock adb outputs and ensure the get and put commands are correct."

run_script --restore

echo -e "$PREFIX Finished restore run. Check that the adb put commands are putting the same values as with the previous run."

