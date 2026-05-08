### HOW TO USE
I keep forgetting this man

you need to apply the flake using nixos-anywhere using a live-sd card in the pi, as you cant format hdd of running system
configure disko.nix to point to the nvme in the pi 

Once it finishes, you can login with ssh key and should set a password for the user and root and perhaps disable passwordless sudo

### Credits
many thanks to the following repos

https://github.com/nvmd/nixos-raspberrypi 

https://github.com/nvmd/nixos-raspberrypi-demo

### Notes
the pi gets "stuck" on boot but password input for the luks partition still works
