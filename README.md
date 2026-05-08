### What this is

This is a flake that sets up a raspberry pi 5 with working root encryption and ssh unlock out of the gate. It has been tested on a rpi5

### How to use
First head over to [this repo](https://github.com/nvmd/nixos-raspberrypi) and generate an [installer configuration](https://github.com/nvmd/nixos-raspberrypi)

Put that image onto a sd card and boot the pi with it
You will then run nixos-anywhere and apply this flake to the installer. it will ask you for an encryption passphrase too

```
nixos-anywhere --flake .#nixos-rpi root@<pi-installer-ip> --build-on remote
``` 

ensuring the /dev/disk referenced in disko.nix matches the nvme in the pi

Once it finishes, you can login with ssh key and should set a password for the user and root and perhaps disable passwordless sudo

Then its nixos as normal, set config, nixos-rebuild switch and go

### Credits
many thanks to the following repos

https://github.com/nvmd/nixos-raspberrypi 

https://github.com/nvmd/nixos-raspberrypi-demo

### Notes
the pi may get "stuck" on boot but password input for the luks partition still works, if you cant get in to ssh
