bundle_id() {
  plutil -extract CFBundleIdentifier raw "$1/Contents/Info.plist" 2>/dev/null
}

find_target() {
  local folder app
  previous=''
  for folder in "${locations[@]}"; do
    for app in "$folder"/*.app(N/); do
      [[ ! -L $app && $(bundle_id "$app") == "$dual_id" ]] || continue
      [[ -z $previous ]] || fail '发现多个同标识分身，请先整理应用程序目录。'
      previous=$app
    done
  done
  folder=${locations[1]}
  if [[ -n $previous ]]; then
    folder=${previous:h}

  elif [[ ! -w $folder ]]; then
    folder=${locations[2]}
    mkdir -p "$folder"
  fi
  target="$folder/$title.app"
  [[ -w $folder ]] || fail "没有写入权限：$folder"
  check_target
}

check_target() {
  if [[ $previous != "$target" && -e $target ]]; then
    fail "同名文件已存在，未覆盖：$target"
  fi
  [[ ! -L $target ]] || fail '目标是链接，已停止。'
  if [[ -n $previous ]]; then
    [[ $(bundle_id "$previous") == "$dual_id" && ! -L $previous && -x "$previous/Contents/MacOS/WeChat" ]] ||
      fail '目标不是预期分身。'
    local processes
    processes=$(ps -axo comm=) || fail '无法确认分身是否退出。'
    if [[ $processes == *"$previous/Contents/"* ]]; then
      fail '请在分身里按 ⌘Q 完全退出，再双击重建。原版微信可以保持登录。'
    fi

  fi
}

install_clone() {
  check_target
  if [[ -n $previous ]]; then
    "$stage/install" "$candidate" "$previous" swap
    if [[ $previous != "$target" ]]; then
      if ! "$stage/install" "$previous" "$target" new; then
        "$stage/install" "$candidate" "$previous" swap
        fail '改名失败，已还原旧版。'
      fi
    fi
    print -r -- "上一版已保留在 $candidate"
  else
    "$stage/install" "$candidate" "$target" new
  fi
}
