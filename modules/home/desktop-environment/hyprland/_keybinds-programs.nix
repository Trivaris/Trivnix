{
  main_mod,
  alt_mod,
  term,
  mkKeyBind,
  mkLua,
  lib,
  pkgs,
}:
[
  # Start Programs
  (mkKeyBind [
    "${main_mod} + Q"
    (mkLua "hl.dsp.window.close()")
  ])
  (mkKeyBind [
    "${main_mod} + RETURN"
    (mkLua ''hl.dsp.exec_cmd("${term}")'')
  ])
  (mkKeyBind [
    "${main_mod} + M"
    (mkLua ''hl.dsp.exec_cmd("${lib.getExe pkgs.rofi} -show drun")'')
  ])
  (mkKeyBind [
    "${main_mod} + ${alt_mod} + F"
    (mkLua ''hl.dsp.exec_cmd("${lib.getExe pkgs.rofi-rbw-wayland}")'')
  ])
  (mkKeyBind [
    "${main_mod} + E"
    (mkLua ''hl.dsp.exec_cmd("nautilus")'')
  ])
  (mkKeyBind [
    "${main_mod} + CTRL + L"
    (mkLua ''hl.dsp.exec_cmd("qs ipc call lock lock")'')
  ])
  (mkKeyBind [
    "${main_mod} + ${alt_mod} + A"
    (mkLua ''hl.dsp.exec_cmd("code")'')
  ])
  (mkKeyBind [
    "${main_mod} + ${alt_mod} + D"
    (mkLua ''hl.dsp.exec_cmd("vesktop")'')
  ])
  (mkKeyBind [
    "${main_mod} + ${alt_mod} + S"
    (mkLua ''hl.dsp.exec_cmd("spotify")'')
  ])
  (mkKeyBind [
    "${main_mod} + ${alt_mod} + Z"
    (mkLua ''hl.dsp.exec_cmd("thunderbird")'')
  ])
  (mkKeyBind [
    "${main_mod} + ${alt_mod} + W"
    (mkLua ''hl.dsp.exec_cmd("librewolf")'')
  ])

  # Focus Programs Programs
  (mkKeyBind [
    "${main_mod} + ${alt_mod} + RETURN"
    (mkLua ''hl.dsp.focus({ window = "class:${term}"})'')
  ])
  (mkKeyBind [
    "${main_mod} + A"
    (mkLua ''hl.dsp.focus({ window = "class:code"})'')
  ])
  (mkKeyBind [
    "${main_mod} + D"
    (mkLua ''hl.dsp.focus({ window = "class:vesktop"})'')
  ])
  (mkKeyBind [
    "${main_mod} + S"
    (mkLua ''hl.dsp.focus({ window = "class:spotify"})'')
  ])
  (mkKeyBind [
    "${main_mod} + Z"
    (mkLua ''hl.dsp.focus({ window = "class:thunderbird"})'')
  ])
  (mkKeyBind [
    "${main_mod} + W"
    (mkLua ''hl.dsp.focus({ window = "class:librewolf"})'')
  ])
]
