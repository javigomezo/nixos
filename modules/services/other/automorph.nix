{
  flake.nixosModules.automorph = {config, ...}: let
    containerName = "automorph";
    directories = [
      "${config.my.vars.dockerVolumes}/${containerName}/data/morphe"
      "${config.my.vars.dockerVolumes}/${containerName}/data/automorph"
      "${config.my.vars.dockerVolumes}/${containerName}/data/apps"
    ];
  in {
    systemd.tmpfiles.rules = map (x: "d ${x} 0775 javier javier - -") directories;

    virtualisation.oci-containers = {
      containers = {
        ${containerName} = {
          image = "ghcr.io/holjab/${containerName}:latest";
          pull = "newer";
          autoStart = true;
          volumes = [
            "${config.my.vars.dockerVolumes}/${containerName}/data/apps:/automorph/apps"
            "${config.my.vars.dockerVolumes}/${containerName}/data/morphe:/automorph/tools/morphe-data"
            "${config.my.vars.dockerVolumes}/${containerName}/data/automorph:/automorph/tools/automorph-data"
            "/etc/localtime:/etc/localtime:ro"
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
            "traefik.http.services.${containerName}.loadbalancer.server.port" = "8080";
            "traefik.http.routers.${containerName}.middlewares" = "chain-oauth@file";
            "traefik.http.routers.${containerName}.priority" = "10";
            # "traefik.http.routers.${containerName}_obtainium.service" = "${containerName}";
            # "traefik.http.services.${containerName}_obtainium.loadbalancer.server.port" = "8080";
            # "traefik.http.routers.${containerName}_obtainium.middlewares" = "chain-no-oauth@file";
            # "traefik.http.routers.${containerName}_obtainium.priority" = "20";
            "glance.name" = "AutoMorph";
          };
        };
      };
    };
  };
}
