{
  flake.nixosModules.wizarr = {config, ...}: let
    containerName = "wizarr";
    directories = [
      "${config.my.vars.dockerVolumes}/${containerName}/data/"
    ];
  in {
    systemd.tmpfiles.rules = map (x: "d ${x} 0775 javier javier - -") directories;
    virtualisation.oci-containers = {
      containers = {
        ${containerName} = {
          image = "ghcr.io/wizarrrr/wizarr";
          pull = "newer";
          autoStart = true;
          volumes = [
            "${config.my.vars.dockerVolumes}/${containerName}/data/:/data"
          ];
          environment = {
            TZ = config.my.vars.timeZone;
            PUID = "1000";
            GUID = "1000";
            UMASK = "002";
            DISABLE_BUILTIN_AUTH = "false";
            TRUST_PROXY_HEADERS = "true";
          };
          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.${containerName}.service" = "${containerName}";
            "traefik.http.services.${containerName}.loadbalancer.server.port" = "5690";
            "traefik.http.routers.${containerName}.middlewares" = "chain-oauth@file";
            "traefik.http.routers.${containerName}.priority" = "10";
            "glance.name" = "Wizarr";
            "glance.parent" = "arr";
          };
        };
      };
    };
  };
}
