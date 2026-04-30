{ pkgs, ... }:
let
  # Build a small tree we can copy into initrd
  initrdSshKeygen = pkgs.runCommandLocal "initrd-ssh-keygen-tree" {
    nativeBuildInputs = [ pkgs.patchelf ];
  } ''
    set -eu
    mkdir -p "$out/bin" "$out/lib"
    # Copy binary
    cp -f "${pkgs.openssh}/bin/ssh-keygen" "$out/bin/ssh-keygen"
    # Copy runtime libs from host system store paths
    cp -f "${pkgs.ldns}/lib/libldns.so.3" "$out/lib/"
    cp -f "${pkgs.openssl.out}/lib/libcrypto.so.3" "$out/lib/"
    cp -f "${pkgs.openssl.out}/lib/libssl.so.3" "$out/lib/"
    cp -f "${pkgs.zlib}/lib/libz.so.1" "$out/lib/"
    cp -f "${pkgs.glibc.out}/lib/libc.so.6" "$out/lib/"
    cp -f "${pkgs.glibc.out}/lib/libdl.so.2" "$out/lib/"
    cp -f "${pkgs.glibc.out}/lib/libpthread.so.0" "$out/lib/"
    # Dynamic loader (arch-specific)
    cp -f "${pkgs.stdenv.cc.bintools.dynamicLinker}" "$out/lib/ld-linux.so"
    chmod 0555 "$out/bin/ssh-keygen" "$out/lib/"*
    # Make ssh-keygen use initrd /lib, not /nix/store
    patchelf \
      --set-interpreter /lib/ld-linux.so \
      --set-rpath /lib \
      "$out/bin/ssh-keygen"
  '';
in
{
  boot.initrd.extraFiles."/bin/ssh-keygen" = "${initrdSshKeygen}/bin/ssh-keygen";
  boot.initrd.extraFiles."/lib/libldns.so.3" = "${initrdSshKeygen}/lib/libldns.so.3";
  boot.initrd.extraFiles."/lib/libcrypto.so.3" = "${initrdSshKeygen}/lib/libcrypto.so.3";
  boot.initrd.extraFiles."/lib/libssl.so.3" = "${initrdSshKeygen}/lib/libssl.so.3";
  boot.initrd.extraFiles."/lib/libz.so.1" = "${initrdSshKeygen}/lib/libz.so.1";
  boot.initrd.extraFiles."/lib/libc.so.6" = "${initrdSshKeygen}/lib/libc.so.6";
  boot.initrd.extraFiles."/lib/libdl.so.2" = "${initrdSshKeygen}/lib/libdl.so.2";
  boot.initrd.extraFiles."/lib/libpthread.so.0" = "${initrdSshKeygen}/lib/libpthread.so.0";
  boot.initrd.extraFiles."/lib/ld-linux.so" = "${initrdSshKeygen}/lib/ld-linux.so";
}