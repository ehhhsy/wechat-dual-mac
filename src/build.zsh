verify_source() {
  [[ -d $original && ! -L $original ]] || fail '请先安装官网版微信到 /Applications/WeChat.app。'
  codesign --verify -R='anchor apple generic and identifier "com.tencent.xinWeChat" and certificate leaf[subject.OU] = "5A4RE8SF68"' "$1" ||
    fail '原版微信签名或发行方不匹配，已停止。'
}

prepare_rights() {
  local file="$stage/rights.plist" buddy=/usr/libexec/PlistBuddy
  codesign -d --entitlements - --xml "$candidate" > "$file"
  [[ $("$buddy" -c 'Print :com.apple.security.app-sandbox' "$file") == true ]] ||
    fail '此版本的应用沙盒配置不兼容。'
  "$buddy" -c 'Delete :com.apple.application-identifier' -c 'Delete :com.apple.security.application-groups' "$file"
  local key=com.apple.security.temporary-exception.sbpl
  "$buddy" -c "Print :$key" "$file" >/dev/null 2>&1 || "$buddy" -c "Add :$key array" "$file"
  # PlistBuddy 的字符串语法需要保留内层双引号。
  "$buddy" -c "Add :$key: string \"(allow mach-register mach-lookup (global-name-prefix \\\"5A4RE8SF68.$dual_id.\\\"))\"" "$file"
  "$buddy" -c "Print :$key" "$file" | grep -Fq "(allow mach-register mach-lookup (global-name-prefix \"5A4RE8SF68.$dual_id.\"))" ||
    fail '分身通信规则生成失败。'
}

build_clone() {
  local info="$candidate/Contents/Info.plist" strings field
  clang -framework AppKit "$root/src/Icon.m" -o "$stage/icon"
  clang "$root/src/install.c" -o "$stage/install"
  cp -cR "$original" "$candidate"
  verify_source "$candidate"
  prepare_rights
  plutil -replace CFBundleIdentifier -string "$dual_id" "$info"
  for strings in "$info" "$candidate"/Contents/Resources/*.lproj/InfoPlist.strings(N); do
    [[ $strings == "$info" ]] || plutil -convert binary1 "$strings"
    for field in CFBundleName CFBundleDisplayName; do
      plutil -replace "$field" -string "$title" "$strings"
    done
  done
  codesign --force --sign - --entitlements "$stage/rights.plist" "$candidate"
  if [[ -z $icon ]]; then
    sips -s format png "$candidate/Contents/Resources/AppIcon.icns" --out "$stage/base.png" >/dev/null
    icon="$stage/base.png"
  fi
  "$stage/icon" "$candidate" "$icon" "$color"
  codesign --verify "$candidate"
  [[ $(bundle_id "$candidate") == "$dual_id" ]] || fail '标识校验失败。'
}
