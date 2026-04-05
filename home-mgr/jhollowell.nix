{dotFileRepo}: {
  config,
  pkgs,
  ...
}: {
  home.username = "jhollowell";
  home.homeDirectory = "/home/jhollowell";

  # https://github.com/allout58/dotfiles

  home.file.".vimrc".source = "${dotFileRepo}/.vimrc";
  home.file.".bashrc_gh".source = "${dotFileRepo}/.bashrc";
  # home.file.".gitrc".source = "${dotFileRepo}/.gitrc";

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "James Hollowell";
        email = "james@jbhollowell.com";
      };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      help.autocorrect = "prompt";
      aliases = {
        co = "checkout";
        cb = "checkout -b";
        graph = "log --graph --abrev-commit --decorate";
      };
    };
  };

  programs.bash = {
    historyControl = ["ignoreboth"];
    historyIgnore = [
      "pwd"
      "exit"
      "fg"
      "bg"
      "top"
      "htop"
      "clear"
      "history*"
      "ls"
      "uptime"
      "df"
      "free"
      "ll"
    ];
  };

  programs.direnv.enable = true;

  # This value determines the home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update home Manager without changing this value. See
  # the home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "24.05";

  # Let Home Manager install and manage itself
  programs.home-manager.enable = true;
}
