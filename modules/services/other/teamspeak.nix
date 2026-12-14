{
  flake.nixosModules.teamSpeak = {
    config,
    pkgs,
    ...
  }: let
    containerName = "teamspeak";
    directories = [
      "${config.my.vars.dockerVolumes}/${containerName}/data/config"
    ];
  in {
    systemd.tmpfiles.rules = map (x: "d ${x} 0775 javier javier - -") directories;
    # systemd.services.ts-cgnat-teamspeak = {
    #   wantedBy = ["multi-user.target"];
    #   after = ["tailscaled.service"];
    #   partOf = ["tailscaled.service"];
    #   path = [pkgs.iptables];
    #   serviceConfig = {
    #     Type = "oneshot";
    #     RemainAfterExit = true;
    #   };
    #   script = ''
    #     until iptables -C INPUT -j ts-input 2>/dev/null; do sleep 1; done
    #     iptables -D INPUT -p udp --dport 9987 -s 100.64.0.0/10 -j ACCEPT 2>/dev/null || true
    #     iptables -I INPUT 1 -p udp --dport 9987 -s 100.64.0.0/10 -j ACCEPT
    #   '';
    # };
    virtualisation.oci-containers = {
      containers = {
        ${containerName} = {
          image = "${containerName}:latest";
          pull = "newer";
          autoStart = true;
          volumes = [
            "${config.my.vars.dockerVolumes}/${containerName}/data/:/var/ts3server"
            "/etc/localtime:/etc/localtime:ro"
          ];
          environment = {
            TZ = config.my.vars.timeZone;
            PUID = "1000";
            GUID = "1000";
            UMASK = "002";
            TS3SERVER_LICENSE = "accept";
          };
          labels = {
            "traefik.enable" = "true";
            "traefik.udp.routers.${containerName}.entrypoints" = "${containerName}";
            "traefik.udp.routers.${containerName}.service" = "${containerName}";
            "traefik.udp.services.${containerName}.loadbalancer.server.port" = "9987";
            "glance.name" = "TeamSpeak";
            "glance.icon" = "si:teamspeak";
            "glance.id" = "teamspeak";
          };
        };
      };
    };
  };
}
