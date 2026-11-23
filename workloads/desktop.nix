{
  config,
  pkgs,
  ...
}: {
  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services = {
    flatpak.enable = true;
    packagekit.enable = true;
  };
  environment.systemPackages = [
    pkgs.starship
    pkgs.jq
    pkgs.appimage-run
  ];
  programs = {
    firefox.enable = true;
    kdeconnect.enable = true;
    starship.enable = true;
    # Every consumer of this module is a flake, and command-not-found needs
    # programs.sqlite, which only ships in channel tarballs — never in a flake
    # input of nixpkgs. Enabling it here makes evaluation fail on the missing
    # dbPath. Hosts that want the feature should use programs.nix-index plus
    # nix-index-database instead.
    command-not-found.enable = false;
    appimage = {
      enable = true;
      binfmt = true;
    };
  };

  # Enable plymouth bootanimation
  boot.plymouth.enable = true;
}
