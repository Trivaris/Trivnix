{
  flake.homeModules.apps-thunderbird =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      thunderbirdPreferences = config.user.preferences.thunderbird;
    in
    {
      options.user.preferences.thunderbird.enable = lib.mkEnableOption "Thunderbird configuration";
      config = lib.mkIf thunderbirdPreferences.enable {
        programs.thunderbird = {
          enable = true;
          package = pkgs.thunderbird-bin;
          profiles.${config.home.username}.isDefault = true;
        };
      };
    };
}
