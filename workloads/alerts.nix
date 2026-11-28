# Failure alerting: systemd OnFailure= -> email via Fastmail SMTP (msmtp).
#
# Deliberately low-tech: one templated unit, `notify-failure@<unit>.service`,
# attached to every unit whose *silent* failure would matter, with no
# monitoring infrastructure to run. Originally nixos-min/alerts.nix.
#
# Host usage:
#   services.failureAlerts = {
#     enable = true;
#     passwordFile = config.age.secrets."fastmail-smtp".path;
#     units = ["restic-backups-foo" "nginx"];
#   };
#
# Test after deploy with `systemctl start notify-failure@nginx.service`.
# Mail is rate-limited per unit (see cooldownHours); to re-test inside the
# window, delete /var/lib/notify-failure/<unit>.sent first.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.services.failureAlerts;
  inherit (lib) mkOption mkEnableOption types;

  cooldownSeconds = cfg.cooldownHours * 60 * 60;

  # Every ACME cert has two units that can fail on their own: `acme-<cert>`
  # (initial issuance / setup at boot) and `acme-order-renew-<cert>`, which is
  # what the daily `acme-renew-<cert>` timer actually runs. Watching only the
  # first misses every renewal failure -- noticed only when the cert expires.
  acmeUnits = lib.concatMap (c: ["acme-${c}" "acme-order-renew-${c}"]) (builtins.attrNames config.security.acme.certs);

  watched = cfg.units ++ lib.optionals cfg.watchAcme acmeUnits;
in {
  options.services.failureAlerts = {
    enable = mkEnableOption "email alerts when selected systemd units fail";

    units = mkOption {
      type = types.listOf types.str;
      default = [];
      example = ["restic-backups-foo" "nginx"];
      description = "systemd service names (without `.service`) that get OnFailure= email alerts.";
    };

    watchAcme = mkOption {
      type = types.bool;
      default = true;
      description = "Also alert on every security.acme cert's issuance and renewal units.";
    };

    hostLabel = mkOption {
      type = types.str;
      default = config.networking.hostName;
      defaultText = lib.literalExpression "config.networking.hostName";
      description = "Prefix for the subject line and sender name.";
    };

    toAddress = mkOption {
      type = types.str;
      default = "james@jbhollowell.com";
    };

    fromAddress = mkOption {
      type = types.str;
      default = "james@jbhollowell.com";
      description = "Must be an address or alias on the Fastmail account; also the SMTP login.";
    };

    passwordFile = mkOption {
      type = types.path;
      description = ''
        File containing just a Fastmail app password with SMTP access
        (Settings -> Privacy & Security -> App passwords). Use one per host so
        each can be revoked independently.
      '';
    };

    cooldownHours = mkOption {
      type = types.ints.positive;
      default = 6;
      description = ''
        At most one email per unit per window. With Restart=, systemd passes
        through the failed state -- and fires OnFailure= -- on EVERY restart,
        so a crash-looping service would otherwise mail every few seconds
        forever. Failures inside the window are counted and reported in the
        next email rather than dropped.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    programs.msmtp = {
      enable = true;
      setSendmail = true;
      defaults = {
        port = 587;
        tls = true;
        tls_starttls = true;
        auth = "on";
      };
      accounts.default = {
        host = "smtp.fastmail.com";
        from = cfg.fromAddress;
        user = cfg.fromAddress;
        passwordeval = "${pkgs.coreutils}/bin/cat ${cfg.passwordFile}";
      };
    };

    systemd.services = lib.mkMerge [
      {
        "notify-failure@" = {
          description = "Email notification for failed unit %i";
          serviceConfig = {
            Type = "oneshot";
            # Per-unit "last sent" stamps and suppressed counts, persisted so a
            # reboot does not reset the cooldown.
            StateDirectory = "notify-failure";
            ExecStart = let
              script = pkgs.writeShellScript "notify-failure" ''
                set -euo pipefail
                PATH=${lib.makeBinPath [pkgs.coreutils]}
                unit="$1"
                sent="$STATE_DIRECTORY/$unit.sent"
                count="$STATE_DIRECTORY/$unit.suppressed"

                now=$(date +%s)
                if [ -e "$sent" ] && [ $(( now - $(stat -c %Y "$sent") )) -lt ${toString cooldownSeconds} ]; then
                  echo $(( $(cat "$count" 2>/dev/null || echo 0) + 1 )) > "$count"
                  echo "suppressed: $unit failed within the cooldown window"
                  exit 0
                fi
                suppressed=$(cat "$count" 2>/dev/null || echo 0)

                {
                  echo "To: ${cfg.toAddress}"
                  echo "From: ${cfg.hostLabel} <${cfg.fromAddress}>"
                  echo "Subject: [${cfg.hostLabel}] $unit failed"
                  echo
                  echo "Unit $unit entered a failed state at $(date -Is)."
                  if [ "$suppressed" -gt 0 ]; then
                    echo "It also failed $suppressed more time(s) since the last email (at most one per ${toString cfg.cooldownHours}h per unit)."
                  fi
                  echo
                  echo "--- systemctl status ---"
                  ${pkgs.systemd}/bin/systemctl status --full --no-pager "$unit" 2>&1 | head -n 40 || true
                  echo
                  echo "--- last 50 journal lines ---"
                  ${pkgs.systemd}/bin/journalctl -u "$unit" --no-pager --lines 50 2>&1 || true
                } | ${pkgs.msmtp}/bin/msmtp --read-recipients

                # Only reached if msmtp succeeded (set -e + pipefail), so a
                # failed send does not start a cooldown that hides the next one.
                touch "$sent"
                rm -f "$count"
              '';
            in "${script} %i";
          };
        };
      }
      (lib.genAttrs watched (u: {onFailure = ["notify-failure@${u}.service"];}))
    ];
  };
}
