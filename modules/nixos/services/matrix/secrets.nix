{
  flake.nixosModules.services-matrix =
    {
      lib,
      config,
      ...
    }:
    let
      matrixPreferences = config.host.preferences.matrix;
    in
    {
      sops = lib.mkIf matrixPreferences.enable {
        secrets = {
          "matrix-conduit/turn-secret" = {
            sopsFile = config.host.secrets.hostSecretsFile;
            owner = "root";
            group = "root";
          };
          "matrix-conduit/jwt-secret" = {
            sopsFile = config.host.secrets.hostSecretsFile;
            owner = "root";
            group = "root";
          };
        };
        templates.matrix-secrets = {
          restartUnits = [ "matrix-conduit.service" ];
          content = ''
            CONDUIT_TURN_SECRET=${config.sops.placeholder."matrix-conduit/turn-secret"}
            CONDUIT_JWT_SECRET=${config.sops.placeholder."matrix-conduit/jwt-secret"}
          '';
        };
      };
    };
}
