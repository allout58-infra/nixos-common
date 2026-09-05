{pkgs, ...}: {
  imports = [
    ./diag.nix
  ];
  config = {
    environment.systemPackages = [
      # NETWORKING #
      pkgs.tcpdump
      # HARDWARE #
      pkgs.usbutils
      pkgs.pciutils
    ];
    # add MTR and allow it to do all the permissions setup it needs to properly run
    programs.mtr.enable = true;
  };
}
