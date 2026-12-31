#!/bin/zsh -f
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
root=${0:A:h}
original=/Applications/WeChat.app
dual_id=com.tencent.xinWeChat.dual
locations=(/Applications "$HOME/Applications")
fail() { print -u2 -r -- "未完成。$1"; exit 1; }
source "$root/src/config.zsh"
source "$root/src/target.zsh"
source "$root/src/build.zsh"

[[ $EUID != 0 ]] || fail '请用当前用户运行，无需 sudo。'
read_settings
print '1/3  检查微信签名和安装位置'
verify_source "$original"
find_target
xcode-select -p >/dev/null 2>&1 || fail '请在终端执行 xcode-select --install，安装完成后再试。'
stage=$(mktemp -d "${target:h}/.wechat-dual.XXXXXXXX")
candidate="$stage/上一版.app"
print -r -- "2/3  构建 $title  ·  $(plutil -extract CFBundleShortVersionString raw "$original/Contents/Info.plist")"
build_clone
print '3/3  安装已通过签名验证的分身'
install_clone
print -r -- "已完成：$target"
open -R "$target"
