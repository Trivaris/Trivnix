{
  main_mod,
  mkKeyBind,
  mkLua,
}:
[
  # mouseAction
  (mkKeyBind [
    "${main_mod} + mouse:272"
    (mkLua "hl.dsp.window.drag()")
  ])
  (mkKeyBind [
    "${main_mod} + mouse:273"
    (mkLua "hl.dsp.window.resize()")
  ])
  (mkKeyBind [
    "${main_mod} + SHIFT + mouse:272"
    (mkLua ''hl.dsp.window.float({ action = "set" })'')
  ])
]
