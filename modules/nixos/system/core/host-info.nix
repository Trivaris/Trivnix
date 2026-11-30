{
  flake.nixosModules.system-core =
    { lib, config, ... }:
    let
      mkStrOptionWithDefault =
        desc: def:
        lib.mkOption {
          type = lib.types.nonEmptyStr;
          default = def;
          description = desc;
        };
      mkStrOption =
        desc:
        lib.mkOption {
          type = lib.types.nonEmptyStr;
          description = desc;
        };
    in
    {
      options.host.info = {
        name = mkStrOption "Name assigned to the host.";
        configName = mkStrOption "Name of the host configuration.";
        wireguardName = mkStrOptionWithDefault "Name of the WireGuard peer for this host." config.host.info.configName;
        stateVersion = mkStrOption "NixOS state version used by this host.";
        architecture = mkStrOption "System architecture of this host.";
      };
    };
}
