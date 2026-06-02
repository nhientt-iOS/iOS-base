#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ── Load & validate config ──────────────────────────────────

if [ ! -f "config.env" ]; then
    if [ -f "config.env.example" ]; then
        echo "config.env not found — creating from config.env.example..."
        cp config.env.example config.env
        echo "  Created config.env (edit it to customize, then re-run ./generate.sh)"
        echo ""
    else
        echo "Error: config.env not found and no config.env.example to copy from."
        exit 1
    fi
fi

# Export all variables from config.env automatically
set -a
source config.env
set +a

# Default optional settings
: "${APP_STORE_ENABLED:=true}"

# Validate required variables
missing=false
for var in APP_NAME BUNDLE_ID MARKETING_VERSION BUILD_NUMBER; do
    if [ -z "${!var}" ]; then
        echo "Error: $var is not set in config.env"
        missing=true
    fi
done
$missing && exit 1

# Derive bundle ID prefix (e.g., com.example.myapp -> com.example)
export BUNDLE_ID_PREFIX=$(echo "$BUNDLE_ID" | rev | cut -d'.' -f2- | rev)

if [ "$APP_STORE_ENABLED" = "true" ]; then
    export APP_STORE_INFO_KEYS='	<key>ITSAppUsesNonExemptEncryption</key>
	<false/>'
else
    export APP_STORE_INFO_KEYS=""
fi

echo "APP_NAME:           $APP_NAME"
echo "BUNDLE_ID:          $BUNDLE_ID"
echo "MARKETING_VERSION:  $MARKETING_VERSION"
echo "BUILD_NUMBER:       $BUILD_NUMBER"
echo "APP_STORE_ENABLED:  $APP_STORE_ENABLED"
echo ""

# ── Check prerequisites ─────────────────────────────────────

if ! command -v xcodegen &> /dev/null; then
    echo "Error: xcodegen is not installed. Run: brew install xcodegen"
    exit 1
fi

if ! command -v envsubst &> /dev/null; then
    echo "Error: envsubst is not installed. Run: brew install gettext"
    exit 1
fi

# ── Clean old artifacts ──────────────────────────────────────

echo "Cleaning old generated files..."
find . -maxdepth 1 -name "*.xcworkspace" -type d -exec rm -rf {} + 2>/dev/null || true
find . -maxdepth 2 -name "*.xcodeproj" -type d -exec rm -rf {} + 2>/dev/null || true
find . -maxdepth 3 -name ".swiftpm" -type d -exec rm -rf {} + 2>/dev/null || true
find . -maxdepth 3 -name "Package.resolved" -not -path "*/Features/*" -exec rm -f {} + 2>/dev/null || true
rm -rf DerivedData
echo "  Done."
echo ""

# ── Find and rename project directory ────────────────────────

CURRENT_PROJECT_DIR=""
for dir in */; do
    if [ -f "${dir}project.base.yml" ]; then
        CURRENT_PROJECT_DIR="${dir%/}"
        break
    fi
done

if [ -z "$CURRENT_PROJECT_DIR" ]; then
    echo "Error: project.base.yml not found in any subdirectory"
    exit 1
fi

# Rename outer project directory to match APP_NAME
if [ "$CURRENT_PROJECT_DIR" != "$APP_NAME" ]; then
    echo "Renaming $CURRENT_PROJECT_DIR/ -> $APP_NAME/"
    mv "$CURRENT_PROJECT_DIR" "$APP_NAME"
fi

# Find and rename inner source directory (the one with App/ subfolder)
for dir in "$APP_NAME"/*/; do
    dirname="$(basename "${dir%/}")"
    if [ -d "${dir}App" ] && [ "$dirname" != "$APP_NAME" ]; then
        echo "Renaming $APP_NAME/$dirname/ -> $APP_NAME/$APP_NAME/"
        if [ -f "${dir}${dirname}.entitlements.template" ]; then
            mv "${dir}${dirname}.entitlements.template" "${dir}${APP_NAME}.entitlements.template"
        fi
        if [ -f "${dir}${dirname}.entitlements" ]; then
            mv "${dir}${dirname}.entitlements" "${dir}${APP_NAME}.entitlements"
        fi
        mv "$dir" "$APP_NAME/$APP_NAME"
        break
    fi
done
echo ""

# ── Process all .template files ──────────────────────────────
#
# Whitelist of variables allowed to be substituted. Anything NOT in
# this list (e.g. Xcode build vars like $SRCROOT, $BUILD_DIR, or
# ad-hoc script locals like $SCRIPT) is preserved verbatim.

TEMPLATE_VARS='${APP_NAME} ${BUNDLE_ID_PREFIX} ${BUNDLE_ID} ${MARKETING_VERSION} ${BUILD_NUMBER} ${DEVELOPMENT_TEAM} ${DEV_PROVISIONING_PROFILE_SPECIFIER} ${DISPLAY_NAME} ${APP_STORE_INFO_KEYS}'

echo "Processing templates..."
while IFS= read -r -d '' tmpl; do
    output="${tmpl%.template}"
    envsubst "$TEMPLATE_VARS" < "$tmpl" > "$output"
    echo "  ${tmpl}"
done < <(find "$APP_NAME" -name "*.template" -print0 2>/dev/null)
echo "  Done."
echo ""

# ── Detect extension targets ────────────────────────────────

echo "Detecting targets..."
EXTENSION_TARGETS=()
for target_yml in "$APP_NAME"/*/target.yml; do
    [ -f "$target_yml" ] || continue
    target_dir="$(dirname "$target_yml")"
    target_name="$(basename "$target_dir")"
    # Skip the app source directory
    [ "$target_name" = "$APP_NAME" ] && continue
    EXTENSION_TARGETS+=("$target_name")
    echo "  Found: $target_name"
done

if [ ${#EXTENSION_TARGETS[@]} -eq 0 ]; then
    echo "  No extension targets (app-only build)"
fi
echo ""

# ── Generate project.yml from base + detected targets ────────

echo "Assembling project.yml..."

# Start with base template
cp "$APP_NAME/project.base.yml" "$APP_NAME/project.yml"

# Write replacement content to temp files
APP_DEPS_FILE=$(mktemp)
SCHEME_TARGETS_FILE=$(mktemp)
EXTENSION_TARGETS_FILE=$(mktemp)
EXTENSION_SCHEMES_FILE=$(mktemp)
trap 'rm -f "$APP_DEPS_FILE" "$SCHEME_TARGETS_FILE" "$EXTENSION_TARGETS_FILE" "$EXTENSION_SCHEMES_FILE"' EXIT

for target_name in "${EXTENSION_TARGETS[@]}"; do
    target_yml="$APP_NAME/$target_name/target.yml"

    # App target dependency (6-space indent)
    echo "      - target: ${target_name}" >> "$APP_DEPS_FILE"

    # Scheme build target (8-space indent)
    echo "        ${target_name}: all" >> "$SCHEME_TARGETS_FILE"

    # Target definition
    sed -n '/^scheme:/q;p' "$target_yml" | sed 's/^/  /' >> "$EXTENSION_TARGETS_FILE"

    # Scheme block if present
    if grep -q '^scheme:' "$target_yml"; then
        sed -n '/^scheme:/,$ p' "$target_yml" | tail -n +2 >> "$EXTENSION_SCHEMES_FILE"
    fi
done

# Replace markers in project.yml
replace_marker() {
    local marker="$1"
    local content_file="$2"
    local input="$APP_NAME/project.yml"
    local tmp="$APP_NAME/project.yml.tmp"

    if [ -s "$content_file" ]; then
        while IFS= read -r line; do
            if [[ "$line" == *"$marker"* ]]; then
                cat "$content_file"
            else
                printf '%s\n' "$line"
            fi
        done < "$input" > "$tmp"
    else
        grep -v "$marker" "$input" > "$tmp" || true
    fi
    mv "$tmp" "$input"
}

replace_marker "# __APP_DEPS__" "$APP_DEPS_FILE"
replace_marker "# __EXTENSION_TARGETS__" "$EXTENSION_TARGETS_FILE"
replace_marker "# __SCHEME_BUILD_TARGETS__" "$SCHEME_TARGETS_FILE"
replace_marker "# __EXTENSION_SCHEMES__" "$EXTENSION_SCHEMES_FILE"

# Substitute environment variables in project.yml using the same
# whitelist, so Xcode build-time vars (e.g. $SRCROOT) are preserved.
envsubst "$TEMPLATE_VARS" < "$APP_NAME/project.yml" > "$APP_NAME/project.yml.tmp"
mv "$APP_NAME/project.yml.tmp" "$APP_NAME/project.yml"

echo "  Done."
echo ""

# ── Run XcodeGen ─────────────────────────────────────────────

echo "Generating Xcode project..."
cd "$APP_NAME"
xcodegen generate
cd "$SCRIPT_DIR"
echo ""

# ── WasmClient/FlowKit auto-detect ───────────────────────────
if command -v wasm-autoconfig >/dev/null 2>&1; then
    wasm-autoconfig "$APP_NAME/project.base.yml" || true
fi

# ── Create workspace ─────────────────────────────────────────

echo "Creating workspace..."
mkdir -p "$APP_NAME.xcworkspace"

cat > "$APP_NAME.xcworkspace/contents.xcworkspacedata" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<Workspace
   version = "1.0">
   <FileRef
      location = "group:$APP_NAME/$APP_NAME.xcodeproj">
   </FileRef>
   <FileRef
      location = "group:Features">
   </FileRef>
</Workspace>
EOF

# Clean Package.resolved after generation
find . -name "Package.resolved" -not -path "*/Features/*" -exec rm -f {} + 2>/dev/null || true

echo "  Done."
echo ""

# ── Verify build ─────────────────────────────────────────────

if command -v swift-build &> /dev/null; then
    echo "Verifying build..."
    # Note: the pipeline's exit status is tail's (always 0), so gate on
    # swift-build's real status via PIPESTATUS instead of the `if` directly.
    swift-build "$SCRIPT_DIR" 2>&1 | tail -5
    if [ "${PIPESTATUS[0]}" -eq 0 ]; then
        echo "  Build verified."
    else
        echo "  Build verification failed (project may still work in Xcode)."
    fi
    echo ""
fi

echo "Open with: open $APP_NAME.xcworkspace"
