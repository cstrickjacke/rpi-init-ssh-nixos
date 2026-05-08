{ pkgs, ... }:
let
  initrdHostKey = ''
    -----BEGIN OPENSSH PRIVATE KEY-----
    ####################################
    -----END OPENSSH PRIVATE KEY-----

  '';
in
{
  boot.initrd = {
    extraFiles."/etc/ssh/ssh_host_key" = {
      source = pkgs.writeText "ssh_host_key" initrdHostKey;
    };
  };
} 
