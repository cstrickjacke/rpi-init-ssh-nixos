{

  description = "Exolaunch Rpi config";
  nixConfig = {
    extra-substituters = [
      "https://nixos-raspberrypi.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
    ];
    connect-timeout = 5;
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixos-raspberrypi = {
      url = "github:nvmd/nixos-raspberrypi/main";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixos-raspberrypi/nixpkgs";
    };

    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere";
    };

  };

  outputs =
    {
      self,
      disko,
      nixos-raspberrypi,
      nixpkgs,
      ...
    }:
    {
      nixosConfigurations = {
        nixos-rpi = nixos-raspberrypi.lib.nixosSystemFull {
          system = "aarch64-linux";
          modules = [
            ./configuration.nix
            disko.nixosModules.disko
            ./disko.nix
          ];
        };
      };
    };
}
