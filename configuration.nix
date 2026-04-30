{
  pkgs,
  lib,
  config,
  nixos-raspberrypi,
  ...
}:
# snowman-possible-subprime
{
  imports = with nixos-raspberrypi.nixosModules; [
    raspberry-pi-5.base
    # RPi5:
    raspberry-pi-5.page-size-16k # Recommended: optimizations and fixes for issues arising from 16k memory page size (only for systems running default rpi5 (bcm2712) kernel)
    # use one of following for the "PrimaryGPU" configuration:
    raspberry-pi-5.display-vc4 # "regular" display connected
    raspberry-pi-5.display-rp1 # for RP1-connected (DPI/composite/MIPI DSI) display
    ./pi5-configtxt.nix
    ./initrd-ssh-keygen.nix
    #./host-key.nix
  ];

 nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # 1. Basic System Settings
  networking.hostName = "nix-pi-stats";

  time.timeZone = "Europe/Berlin"; # Change to your timezone
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };
  # 2. Bootloader (Crucial for RPi)
  # The nvmd flake handles the firmware, but we need to tell NixOS
  # how to handle the partition.
  boot.loader.raspberry-pi.bootloader = "kernel";
  boot.tmp.useTmpfs = true;

  boot.initrd = {
    availableKernelModules = [ "virtio-pci" ];
    network = {
      enable = true;
      ssh = {
        ignoreEmptyHostKeys = true;
        
        enable = true;
        port = 222;
        # this includes the ssh keys of all users in the wheel group, but you can just specify some keys manually
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH7Xj4BovJiDab1jWKRPCOYwLpNaO5AUMJaw0mWHYCl/ azuread\caistrickland@cai-thinkpad"
        ];
      };
      postCommands = "echo 'cryptsetup-askpass' >> /root/.profile\nmkdir -p /etc/ssh\nchmod 0755 /bin/ssh-keygen\nssh-keygen -t ed25519 -N \"\" -f /etc/ssh/ssh_host_key\nchmod 600 /etc/ssh/ssh_host_key";
    };
  };

  # 3. Networking & SSH
  # Essential for headless setup so you don't get locked out!
  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "yes"; # Or use keys (recommended)

  };

  services.udev.extraRules = ''
    # Ignore partitions with "Required Partition" GPT partition attribute
    # On our RPis this is firmware (/boot/firmware) partition
    ENV{ID_PART_ENTRY_SCHEME}=="gpt", \
      ENV{ID_PART_ENTRY_FLAGS}=="0x1", \
      ENV{UDISKS_IGNORE}="1"
  '';

  # This is mostly portions of safe network configuration defaults that
  # nixos-images and srvos provide

  networking.useNetworkd = true;
  # mdns
  networking.firewall.allowedUDPPorts = [ 5353 ];
  systemd.network.networks = {
    "99-ethernet-default-dhcp".networkConfig.MulticastDNS = "yes";
    "99-wireless-client-dhcp".networkConfig.MulticastDNS = "yes";
  };

  # This comment was lifted from `srvos`
  # Do not take down the network for too long when upgrading,
  # This also prevents failures of services that are restarted instead of stopped.
  # It will use `systemctl restart` rather than stopping it with `systemctl stop`
  # followed by a delayed `systemctl start`.
  systemd.services = {
    systemd-networkd.stopIfChanged = false;
    # Services that are only restarted might be not able to resolve when resolved is stopped before
    systemd-resolved.stopIfChanged = false;
  };

  # Use iwd instead of wpa_supplicant. It has a user friendly CLI
  networking.wireless.enable = false;
  networking.wireless.iwd = {
    enable = true;
    settings = {
      Network = {
        EnableIPv6 = true;
        RoutePriorityOffset = 300;
      };
      Settings.AutoConnect = true;
    };
  };

  # 4. User Configuration
  users.users.nixos = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "video"
      "render"
      "docker"
      "networkmanager"
      "journal"
    ];
    # Replace with your actual public key!
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH7Xj4BovJiDab1jWKRPCOYwLpNaO5AUMJaw0mWHYCl/ azuread\caistrickland@cai-thinkpad"
    ];
  };

  # allow nix-copy to live system
  nix.settings.trusted-users = [ "nixos" ];

  security.sudo = {
    enable = true;
    wheelNeedsPassword = false;
  };

  # 5. Essential Packages
  environment.systemPackages = with pkgs; [
    vim
    git
    htop
    libraspberrypi # Tools like vcgencmd
    raspberrypi-eeprom # For updating RPi 4/5 firmware
    wget
    git
    fzf
    dig
    inetutils
    net-tools
    docker
    docker-compose
    lazydocker
    mount
  ];

  programs.nix-ld.enable = true;
  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    ohMyZsh = {
      enable = true;
      theme = "minimal";
      plugins = [
        "git"
        "fzf"
        "history-substring-search"
      ];
    };
  };
  # Allow unfree packages and unstable packages
  nixpkgs.config = {
    allowUnfree = true;
    packageOverrides = pkgs: {
      unstable = import (
        builtins.fetchTarball {
          # Descriptive name to make the store path easier to identify
          name = "nixos-unstable-19-03-26";
          # Find the hash of the latest commit for nixos-unstable with
          # git ls-remote https://github.com/nixos/nixpkgs nixos-unstable
          url = "https://github.com/nixos/nixpkgs/archive/b40629efe5d6ec48dd1efba650c797ddbd39ace0.tar.gz";
          # Obtained using `nix-prefetch-url --unpack <url>`
          sha256 = "03plivnr4cg0h8v7djf9g2jra09r45pmdiirmy4lvl2n1d4yb7ac";
        }
      );
    };
  };

  virtualisation.docker = {
    enable = true;
  };
  # 6. Hardware Tweaks (Optional but recommended)
  # This allows the Pi to use the GPU for hardware acceleration
  hardware.graphics.enable = true;
  system.autoUpgrade.enable = true;
  system.autoUpgrade.runGarbageCollection = true;
  system.stateVersion = config.system.nixos.release;
}
