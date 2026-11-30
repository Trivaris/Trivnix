{
  main_mod,
  alt_mod,
  mkKeyBind,
  mkLua,
}:
let
  # [ key  direction  workspace-step ]
  sideKeys = [
    [
      "left"
      "l"
      "m-1"
    ]
    [
      "mouse:275"
      "l"
      "m-1"
    ] # back side button
    [
      "right"
      "r"
      "m+1"
    ]
    [
      "mouse:276"
      "r"
      "m+1"
    ] # forward side button
  ];
in
[
  # windowMove
  (mkKeyBind [
    "${main_mod} + Y"
    (mkLua ''hl.dsp.layout("togglesplit")'')
  ])
  (mkKeyBind [
    "F11"
    (mkLua "hl.dsp.window.fullscreen()")
  ])
  (mkKeyBind [
    "${main_mod} + CTRL + M"
    (mkLua ''hl.dsp.exec_cmd("hyprctl output remove SUNSHINE; hyprctl reload")'')
  ])

  # screenshot
  (mkKeyBind [
    "Print"
    (mkLua ''hl.dsp.exec_cmd("HYPRSHOT_DIR=~/Pictures/Screenshots/ hyprshot -m region")'')
  ])

  # volume
  (mkKeyBind [
    "XF86AudioRaiseVolume"
    (mkLua ''hl.dsp.exec_cmd("wpctl set-volume -l 1.1 @DEFAULT_AUDIO_SINK@ 5%+")'')
  ])
  (mkKeyBind [
    "XF86AudioLowerVolume"
    (mkLua ''hl.dsp.exec_cmd("wpctl set-volume -l 1.1 @DEFAULT_AUDIO_SINK@ 5%-")'')
  ])
  (mkKeyBind [
    "XF86AudioMute"
    (mkLua ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'')
  ])

  # backlight
  (mkKeyBind [
    "XF86MonBrightnessUp"
    (mkLua ''hl.dsp.exec_cmd("brightnessctl s +5%")'')
  ])
  (mkKeyBind [
    "XF86MonBrightnessDown"
    (mkLua ''hl.dsp.exec_cmd("brightnessctl s 5%-")'')
  ])
]
# monitor focus (mod + key) / workspace prev-next (mod + alt + key)
++ builtins.concatMap (
  s:
  let
    key = builtins.elemAt s 0;
    dir = builtins.elemAt s 1;
    ws = builtins.elemAt s 2;
  in
  [
    (mkKeyBind [
      "${main_mod} + ${key}"
      (mkLua ''
        function()
          hl.dispatch(hl.dsp.focus({ monitor = "${dir}" }))
          local p = hl.get_cursor_pos()
          if p then hl.dispatch(hl.dsp.cursor.move({ x = p.x, y = p.y })) end
        end
      '')
    ])
    (mkKeyBind [
      "${main_mod} + ${alt_mod} + ${key}"
      (mkLua ''hl.dsp.focus({ workspace = "${ws}" })'')
    ])
  ]
) sideKeys
