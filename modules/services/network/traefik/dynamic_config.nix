{
  flake.nixosModules.traefikDynamicConfig = {config, ...}: {
    sops.templates."dynamic_config.yaml" = {
      owner = "traefik";
      path = "/var/lib/traefik/dynamic_config.yaml";
      content = ''
        tls:
          options:
            default:
              minVersion: VersionTLS12
              sniStrict: true
              curvePreferences:
                - X25519MLKEM768
                - SecP384r1MLKEM1024
                - CurveP384
                - CurveP521
              cipherSuites:
                - TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256
                - TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384
        http:
          routers:
            traefik:
              rule: "Host(`traefik.${config.sops.placeholder.fqdn}`)"
              service: "api@internal"
              middlewares:
              - chain-oauth
            authelia:
              rule: "Host(`authelia.${config.sops.placeholder.fqdn}`)"
              service: "authelia"
              middlewares:
              - chain-no-oauth
            adguardhome:
              rule: "Host(`adguard.${config.sops.placeholder.fqdn}`)"
              service: "adguardhome"
              middlewares:
                - chain-oauth
            scrutiny:
              rule: "Host(`scrutiny.${config.sops.placeholder.fqdn}`)"
              service: "scrutiny"
              middlewares:
                - chain-oauth
            truenas:
              rule: "Host(`truenas.${config.sops.placeholder.fqdn}`)"
              service: "truenas"
              middlewares:
                - chain-oauth
            audiobookshelf:
              rule: "Host(`audiobookshelf.${config.sops.placeholder.fqdn}`)"
              service: "audiobookshelf"
              middlewares:
                - chain-no-oauth
            glance:
              rule: "Host(`glance.${config.sops.placeholder.fqdn}`)"
              service: "glance"
              middlewares:
                - chain-oauth
            paperless:
              rule: "Host(`paperless.${config.sops.placeholder.fqdn}`)"
              service: "paperless"
              middlewares:
                - chain-no-oauth
            plex:
              rule: "Host(`plex.${config.sops.placeholder.fqdn}`)"
              service: "plex"
              middlewares:
                - chain-no-oauth
            jellyfin:
              rule: "Host(`jellyfin.${config.sops.placeholder.fqdn}`)"
              service: "jellyfin"
              middlewares:
                - chain-no-oauth
            seerr:
              rule: "Host(`seerr.${config.sops.placeholder.fqdn}`)"
              service: "seerr"
              middlewares:
                - chain-no-oauth
            tautulli:
              rule: "Host(`tautulli.${config.sops.placeholder.fqdn}`)"
              service: "tautulli"
              middlewares:
                - chain-oauth
            esphome:
              rule: "Host(`esphome.${config.sops.placeholder.fqdn}`)"
              service: "esphome"
              middlewares:
                - chain-oauth
            homeassistant:
              rule: "Host(`homeassistant.${config.sops.placeholder.fqdn}`)"
              service: "homeassistant"
              middlewares:
                - chain-no-oauth
            slskd:
              rule: "Host(`slskd.${config.sops.placeholder.fqdn}`)"
              service: "slskd"
              middlewares:
                - chain-oauth
            syncthing:
              rule: "Host(`syncthing.${config.sops.placeholder.fqdn}`)"
              service: "syncthing"
              middlewares:
                - chain-oauth
            automorph_obtainium:
              rule: "Host(`automorph.${config.sops.placeholder.fqdn}`) && PathPrefix(`/repo/`)"
              service: "automorph@docker"
              middlewares:
                - chain-no-oauth
              priority: 20
            wizarr:
              rule: >-
                Host(`wizarr.${config.sops.placeholder.fqdn}`) && (
                PathRegexp(`^/j(/.*)?$`) ||
                PathRegexp(`^/join(/.*)?$`) ||
                PathRegexp(`^/invitation/process(/.*)?$`) ||
                PathRegexp(`^/plex/callback(/.*)?$`) ||
                PathRegexp(`^/wizard(/.*)?$`) ||
                PathRegexp(`^/reset/.+$`) ||
                PathRegexp(`^/setup(/.*)?$`) ||
                PathRegexp(`^/static(/.*)?$`) ||
                PathRegexp(`^/image-proxy(/.*)?$`) ||
                PathRegexp(`^/cinema-posters(/.*)?$`) ||
                Path(`/favicon.ico`)
                )
              service: "wizarr@docker"
              middlewares:
                - chain-no-oauth
              priority: 20
          services:
            authelia:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:9091"
            adguardhome:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:3000"
            scrutiny:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:8080"
            truenas:
              loadBalancer:
                servers:
                - url: "http://11.0.0.1:80"
            audiobookshelf:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:8000"
            glance:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:3333"
            paperless:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:${toString config.services.paperless.port}"
            plex:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:32400"
            jellyfin:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:8096"
            seerr:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:${toString config.services.seerr.port}"
            tautulli:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:${toString config.services.tautulli.port}"
            esphome:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:${toString config.services.esphome.port}"
            homeassistant:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:8123"
            slskd:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:5030"
            syncthing:
              loadBalancer:
                servers:
                - url: "http://127.0.0.1:8384"
          middlewares:
            ratelimit:
              rateLimit:
                average: 100
                burst: 100
            compress:
              compress: true
            secure-headers:
              headers:
                frameDeny: true
                browserXssFilter: true
                accessControlAllowMethods:
                  - GET
                  - OPTIONS
                  - PUT
                accessControlMaxAge: 100
                addVaryHeader: true
                hostsProxyHeaders:
                  - X-Forwarded-Host
                stsSeconds: 31536000
                stsIncludeSubdomains: true
                stsPreload: true
                forceSTSHeader: true
                customFrameOptionsValue: "allow-from https://${config.sops.placeholder.fqdn}"
                contentTypeNosniff: true
                referrerPolicy: "same-origin"
                permissionsPolicy: "geolocation=(),camera=(),microphone=(),payment=()"
                customResponseHeaders:
                  X-Robots-Tag: "none,noarchive,nosnippet,notranslate,noimageindex"
            authelia:
              forwardAuth:
                address: "http://127.0.0.1:9091/api/authz/forward-auth?rd=https://authelia.${config.sops.placeholder.fqdn}"
                maxResponseBodySize: 1048576
                trustForwardHeader: true
                authResponseHeaders:
                  - "Remote-User"
                  - "Remote-Groups"
                  - "Remote-Name"
                  - "Remote-Email"
            chain-oauth:
              chain:
                middlewares:
                  - ratelimit
                  - compress
                  - secure-headers
                  - authelia
            chain-no-oauth:
              chain:
                middlewares:
                  - ratelimit
                  - compress
                  - secure-headers
      '';
    };
  };
}
