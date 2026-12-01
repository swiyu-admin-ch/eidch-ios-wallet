#!/bin/bash

# SwiftUI previews link every static library of a module into one image. These three upstream libraries
# each embed their own Rust runtime, so that link fails on duplicate symbols. Re-linking each of them as a
# dynamic framework keeps its symbols to itself.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
RUST_FFI_PACKAGE="$ROOT/Modules/Platforms/BITRustFFI"
KMP_PACKAGE="$ROOT/Modules/Platforms/BITSwiyuSharedKMP"
APP_TARGET="$ROOT/.config/Projects/swiyu/app.yml"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

main() {
  MINIMUM_IOS_VERSION="$(app_deployment_target)"

  echo "⚙️ Building didresolver-swift..."
  build_rust_package didresolver-swift "$(manifest_version "$RUST_FFI_PACKAGE" didResolverVersion)" \
    didresolver DidResolver DidResolverFFI

  echo "⚙️ Building JsonSchemaValidator..."
  build_rust_package jsonschema-swift "$(manifest_version "$RUST_FFI_PACKAGE" jsonSchemaValidatorVersion)" \
    jsonschemavalidator JsonSchemaValidator jsonschemavalidatorFFI

  echo "⚙️ Building BITSwiyuSharedKMP..."
  build_kmp_package "$(manifest_version "$KMP_PACKAGE" kmpVersion)" "$(manifest_version "$KMP_PACKAGE" kmpChecksum)"

  replace_directory "$RUST_FFI_PACKAGE/Upstream" "$WORK/output/rust"
  replace_directory "$KMP_PACKAGE/Upstream" "$WORK/output/kmp"
}

build_rust_package() {
  local repository=$1 version=$2 library=$3 swift_module=$4 framework=$5
  local checkout="$WORK/$repository"

  git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$version" \
    "https://github.com/swiyu-admin-ch/$repository.git" "$checkout"
  local checksum
  checksum="$(sed -n 's/^let checksum = "\(.*\)"$/\1/p' "$checkout/Package.swift")"
  download "https://github.com/swiyu-admin-ch/$repository/releases/download/$version/$library-$version.xcframework.zip" \
    "$checksum" "$WORK/$library"

  mkdir -p "$WORK/output/rust/$swift_module"
  cp "$checkout/Sources/$swift_module/"*.swift "$WORK/output/rust/$swift_module/"

  for slice in "$WORK/$library/$library.xcframework/"ios-*/; do
    make_rust_framework "$framework" "$slice"
  done
  make_xcframework "$framework" "$WORK/output/rust"
}

build_kmp_package() {
  local version=$1 checksum=$2
  download "https://github.com/swiyu-admin-ch/swiyu-wallet-shared-kmp/releases/download/$version/BITSwiyuSharedKMP.xcframework.zip" \
    "$checksum" "$WORK/kmp"

  for slice in "$WORK/kmp/BITSwiyuSharedKMP.xcframework/"ios-*/; do
    make_kmp_framework "$slice"
  done
  make_xcframework BITSwiyuSharedKMP "$WORK/output/kmp"
}

make_rust_framework() {
  local name=$1 slice=$2
  local framework
  framework="$(framework_path "$name" "$slice")"
  mkdir -p "$framework/Headers" "$framework/Modules"

  if compgen -G "$slice*.dylib" > /dev/null; then
    cp "$slice"*.dylib "$framework/$name"
    if [[ "$(lipo -archs "$framework/$name")" != arm64 ]]; then
      lipo -thin arm64 "$framework/$name" -output "$framework/$name.thin"
      mv "$framework/$name.thin" "$framework/$name"
    fi
    install_name_tool -id "@rpath/$name.framework/$name" "$framework/$name"
  else
    link "$slice" "$framework/$name" -Wl,-all_load "$slice"*.a
  fi
  cp "$slice"Headers/*/*.h "$framework/Headers/"
  write_module_map "$name" "$framework"
  write_info_plist "$name" "$slice" "$framework/Info.plist"
}

# The KMP archive holds two builds of the same Rust crates, so -all_load would fail. Instead it is linked
# lazily, starting from the Objective-C classes and Swift symbols the app can call.
make_kmp_framework() {
  local slice=$1
  local static_framework="${slice}BITSwiyuSharedKMP.framework"
  local framework
  framework="$(framework_path BITSwiyuSharedKMP "$slice")"
  mkdir -p "$(dirname "$framework")"
  cp -R "$static_framework" "$framework"
  chmod -R u+w "$framework"

  # The device slice contains Rust bitcode that Apple's nm cannot read; it holds none of these symbols.
  { nm -g -U "$static_framework/BITSwiyuSharedKMP" 2> /dev/null || true; } \
    | awk '$2 ~ /^[TDSB]$/ && $3 ~ /^_(OBJC_CLASS_\$_|OBJC_METACLASS_\$_|\$s17BITSwiyuSharedKMP)/ { print "-Wl,-u," $3 }' \
    | sort -u > "$WORK/kmp_entry_points.args"

  link "$slice" "$framework/BITSwiyuSharedKMP" "@$WORK/kmp_entry_points.args" \
    -Wl,-dead_strip -Wl,-allow_dead_duplicates "$static_framework/BITSwiyuSharedKMP" \
    -framework Foundation -framework UIKit -lz -lsqlite3 -L"$(swift_library_path "$slice")" -Wl,-rpath,/usr/lib/swift
  plutil -replace MinimumOSVersion -string "$MINIMUM_IOS_VERSION" "$framework/Info.plist"
}

# MARK: - Helpers

app_deployment_target() {
  local version
  version="$(sed -n 's/^ *deploymentTarget: "\(.*\)"$/\1/p' "$APP_TARGET")"
  if [[ -z $version ]]; then
    echo "No deploymentTarget in $APP_TARGET" >&2
    exit 1
  fi
  echo "$version"
}

manifest_version() {
  local package=$1 constant=$2
  local version
  version="$(sed -n "s/^let $constant = \"\(.*\)\"$/\1/p" "$package/Package.swift")"
  if [[ -z $version ]]; then
    echo "No $constant in $package/Package.swift" >&2
    exit 1
  fi
  echo "$version"
}

download() {
  local url=$1 checksum=$2 destination=$3
  curl --fail --silent --show-error --location --output "$WORK/download.zip" "$url"
  if ! echo "$checksum  $WORK/download.zip" | shasum --algorithm 256 --check --status; then
    echo "Checksum mismatch for $url" >&2
    exit 1
  fi
  unzip -q "$WORK/download.zip" -d "$destination"
  rm "$WORK/download.zip"
}

link() {
  local slice=$1 output=$2
  shift 2
  local name
  name="$(basename "$output")"
  xcrun --sdk "$(sdk "$slice")" clang -target "$(target "$slice")" -dynamiclib "$@" \
    -install_name "@rpath/$name.framework/$name" \
    -framework Security -framework SystemConfiguration -framework CoreFoundation -liconv -lresolv -lc++ \
    -o "$output"
}

make_xcframework() {
  local name=$1 output=$2
  mkdir -p "$output"
  xcodebuild -create-xcframework \
    -framework "$WORK/iphoneos/$name.framework" \
    -framework "$WORK/iphonesimulator/$name.framework" \
    -output "$output/$name.xcframework" > /dev/null
}

write_module_map() {
  local name=$1 framework=$2
  {
    echo "framework module $name {"
    for header in "$framework"/Headers/*.h; do
      echo "  header \"$(basename "$header")\""
    done
    echo "  export *"
    echo "}"
  } > "$framework/Modules/module.modulemap"
}

write_info_plist() {
  local name=$1 slice=$2 path=$3
  cat > "$path" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>$name</string>
  <key>CFBundleIdentifier</key><string>ch.admin.foitt.swiyu.$name</string>
  <key>CFBundleName</key><string>$name</string>
  <key>CFBundlePackageType</key><string>FMWK</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleSupportedPlatforms</key><array><string>$(platform "$slice")</string></array>
  <key>MinimumOSVersion</key><string>$MINIMUM_IOS_VERSION</string>
</dict>
</plist>
EOF
}

replace_directory() {
  local destination=$1 source=$2
  rm -rf "$destination"
  mv "$source" "$destination"
}

is_simulator() { [[ $1 == *simulator* ]]; }
sdk() { if is_simulator "$1"; then echo iphonesimulator; else echo iphoneos; fi; }
platform() { if is_simulator "$1"; then echo iPhoneSimulator; else echo iPhoneOS; fi; }
target() { if is_simulator "$1"; then echo "arm64-apple-ios$MINIMUM_IOS_VERSION-simulator"; else echo "arm64-apple-ios$MINIMUM_IOS_VERSION"; fi; }
framework_path() { echo "$WORK/$(sdk "$2")/$1.framework"; }
swift_library_path() { echo "$(xcode-select -p)/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/$(sdk "$1")"; }

main
