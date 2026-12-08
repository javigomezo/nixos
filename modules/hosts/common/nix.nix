{inputs, ...}: {
  flake.nixosModules.nix = {lib, ...}: {
    nix = {
      # This will add each flake input as a registry
      # To make nix3 commands consistent with your flake
      registry = lib.mapAttrs (_: value: {flake = value;}) inputs;

      # This will additionally add your inputs to the system's legacy channels
      # Making legacy nix commands consistent as well, awesome!
      # nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;

      settings = {
        nix-path = ["nixpkgs=${inputs.nixpkgs}"];
        download-buffer-size = 524288000;
        trusted-users = ["javier"];
        experimental-features = ["nix-command" "flakes"];
        auto-optimise-store = true;
        warn-dirty = false;
        substituters = [
          #"https://hyprland.cachix.org"
          #"https://raspberry-pi-nix.cachix.org"
          "https://cache.nixos.org/"
          "https://noctalia.cachix.org"
          #"https://nixos-raspberrypi.cachix.org"
        ];
        trusted-public-keys = [
          #"hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
          #"raspberry-pi-nix.cachix.org-1:WmV2rdSangxW0rZjY/tBvBDSaNFQ3DyEQsVw8EvHn9o="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          #"nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
        ];
      };
      #gc = {
      #  automatic = true;
      #  dates = "weekly";
      #  options = "--delete-older-than +3";
      #};
    };
  };
}
