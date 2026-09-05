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
    command-not-found.enable = true;
    appimage = {
      enable = true;
      binfmt = true;
    };
  };

  # Enable plymouth bootanimation
  boot.plymouth.enable = true;
}
