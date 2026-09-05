{config, ...}: let
  username = "jhollowell";
  secretInputs = import ../secrets/secret-inputs.nix;
in {
  config = {
    users.users."${username}" = {
      isNormalUser = true;
      description = "James Hollowell";
      extraGroups = ["wheel" "networkmanager"];
      openssh.authorizedKeys.keys =
        secretInputs.allUsers
        ++ [
          "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBB4fzSF0vl9vmZe5TBqTfEEHjiMGV1C2a4mzuFqWQsn3bwOGGJ8RDk4LuwiwmW2pGrm7TdUTbMEazj9D5jLhle8= swampfox\jhollowell@jhollowell9520"
        ];
    };

    # Make sudo calls not require a password
    security.sudo.extraRules = [
      {
        users = ["${username}"];
        commands = [
          {
            command = "ALL";
            options = ["NOPASSWD"];
          }
        ];
      }
    ];
  };
}
