# See https://github.com/ryantm/agenix?tab=readme-ov-file#tutorial for details.
# Key highlights:
# ALways CD to this directory
# To edit or create a new secret:
#   nix run github:ryantm/agenix -- -e "<file to edit/create>.age"
# Any time you make changes to this file, run this command to rekey secrets
#   nix run github:ryantm/agenix -- -r
let
  inputs = import ./secret-inputs.nix;
in {
  "tailscale-auth.age".publicKeys = [inputs.nix-media inputs.min] ++ inputs.allUsers;
  "my-email.age".publicKeys = inputs.allSystems ++ inputs.allUsers;
  "cloudflare-dns-challenge.age".publicKeys = [inputs.nix-media inputs.min] ++ inputs.allUsers;
  "booklore-db.age".publicKeys = [inputs.nix-media] ++ inputs.allUsers;
  "restic-repo-password.age".publicKeys = [inputs.nix-media inputs.min] ++ inputs.allUsers;
  "immich-frame-api-key.age".publicKeys = [inputs.nix-media] ++ inputs.allUsers;
  # SSH identity nixos-media uses for restic over SFTP to the NAS `restic` user.
  "restic-ssh-key-media.age".publicKeys = [inputs.nix-media] ++ inputs.allUsers;
  # Fastmail app password (SMTP) for nixos-media's failure alerts
  # (workloads/alerts.nix). Just the password. min has its own, in nixos-min.
  "fastmail-smtp-media.age".publicKeys = [inputs.nix-media] ++ inputs.allUsers;
}
