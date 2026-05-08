{ lib, config, ... }:
let
  sshPkg = config.programs.ssh.package;
in
{
  boot.initrd = {
    extraUtilsCommands = lib.mkAfter ''
      copy_bin_and_libs ${sshPkg}/bin/ssh-keygen
    '';
    network = {
      #postCommands = "echo 'we are at the postCommands phase - attempting to create ssh keys'\necho 'cryptsetup-askpass' >> /root/.profile\nmkdir -p /etc/ssh\nssh-keygen -t ed25519 -N \"\" -f /etc/ssh/ssh_host_key\nchmod 600 /etc/ssh/ssh_host_key";
      postCommands = lib.mkBefore ''
        echo 'root:x:0:0:root:/root:/bin/ash' > /etc/passwd
        echo 'sshd:x:1:1:sshd:/var/empty:/bin/nologin' >> /etc/passwd
        mkdir -p /etc/ssh
        ssh-keygen -t ed25519 -N "" -f /etc/ssh/ssh_host_key
        chmod 600 /etc/ssh/ssh_host_key
      '';
      enable = true;
      ssh = {
        extraConfig = "HostKey /etc/ssh/ssh_host_key\n";
        ignoreEmptyHostKeys = true;
        enable = true;
        port = 222;
        # this includes the ssh keys of all users in the wheel group, but you can just specify some keys manually
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH7Xj4BovJiDab1jWKRPCOYwLpNaO5AUMJaw0mWHYCl/ azuread\\caistrickland@cai-thinkpad"
        ];
      };

    };
  };
}
