read_settings() {
  local line value
  title=微信双开
  color=black
  icon=''
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line%$'\r'}
    value=${line#*=}
    case $line in
      ''|'#'*) continue ;;
      名称=*) title=$value ;;
      颜色=*) color=${value:l} ;;
      图标=*) icon=$value ;;
      *) fail "无法识别的配置行：$line" ;;
    esac
  done < "$root/配置.txt"
  [[ -n ${title//[[:space:]]/} && $title != .* && $title != *[/:]* &&
     ${title:l} != *.app && ${title:l} != wechat && $title != 微信 && ${#title} -le 60 ]] ||
    fail '请填写 1 至 60 字的分身名称，避开原版名称、路径符号和 .app 后缀。'
  if [[ -n $icon ]]; then
    [[ $icon == /* ]] || icon="$root/$icon"
    [[ -f $icon && -r $icon ]] || fail "找不到自定义图片：$icon"
    color=''
  else
    [[ $color == black || $color =~ '^#[0-9a-f]{6}$' ]] || fail '颜色请使用 black 或 #RRGGBB。'
  fi
}
