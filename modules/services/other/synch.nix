{
  flake.nixosModules.synch = {config, ...}: let
    containerName = "synch";
    directories = [
      "${config.my.vars.dockerVolumes}/${containerName}/data/config"
    ];
  in {
    sops = {
      secrets = {
        "synch/client_secret" = {};
        "synch/auth_secret" = {};
        "synch/token_secret" = {};
        "synch/mail" = {};
      };
      templates."synch.env" = {
        content = ''
          PUBLIC_URL=https://synch.${config.sops.placeholder.fqdn}
          AUTH_EMAIL_PASSWORD=disabled
          AUTH_ALLOWED_EMAILS=https://synch.${config.sops.placeholder."synch/mail"}
          BETTER_AUTH_SECRET=${config.sops.placeholder."synch/auth_secret"}
          SYNC_TOKEN_SECRET=${config.sops.placeholder."synch/token_secret"}
          OIDC_DISCOVERY_URL=https://authelia.${config.sops.placeholder.fqdn}/.well-known/openid-configuration
          OIDC_CLIENT_ID=synchrun
          OIDC_CLIENT_SECRET=${config.sops.placeholder."synch/client_secret"}
        '';
      };
    };
    systemd.tmpfiles.rules = map (x: "d ${x} 0775 javier javier - -") directories;
    virtualisation.oci-containers = {
      containers = {
        ${containerName} = {
          image = "ghcr.io/hjinco/${containerName}-api:latest";
          pull = "newer";
          autoStart = true;
          volumes = [
            "${config.my.vars.dockerVolumes}/${containerName}/data/:/data"
            "/etc/localtime:/etc/localtime:ro"
          ];
          environmentFiles = [
            config.sops.templates."synch.env".path
          ];
          environment = {
            TZ = config.my.vars.timeZone;
            PUID = "1000";
            GUID = "1000";
            UMASK = "002";
          };
          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.${containerName}.service" = "${containerName}";
            "traefik.http.services.${containerName}.loadbalancer.server.port" = "8787";
            "traefik.http.routers.${containerName}.middlewares" = "chain-no-oauth@file";
            "glance.name" = "Synchrun";
          };
        };
      };
    };
  };
}
