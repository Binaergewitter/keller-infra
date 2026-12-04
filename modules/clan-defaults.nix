# Replicates the closure-relevant side effects clan-core used to inject on
# every machine (`clan.core.enableRecommendedDefaults` and clanCore/zfs.nix)
# after the clan removal.
{ lib, pkgs, ... }:
{
  # network stack: networkd + resolved (no dhcpcd); "online" is a broken
  # concept, so don't block boot on wait-online; mDNS open for resolved.
  networking.useNetworkd = lib.mkDefault true;
  networking.useHostResolvConf = lib.mkDefault false;
  networking.firewall.allowPing = lib.mkDefault true;
  networking.firewall.allowedUDPPorts = [ 5353 ];
  systemd.services.NetworkManager-wait-online.enable = false;
  systemd.network.wait-online.enable = false;
  systemd.network.networks."99-ethernet-default-dhcp".networkConfig.MulticastDNS = lib.mkDefault true;
  systemd.network.networks."99-wireless-client-dhcp".networkConfig.MulticastDNS = lib.mkDefault true;

  # shrink closure: no doc/info pages
  documentation.doc.enable = lib.mkDefault false;
  documentation.info.enable = lib.mkDefault false;
  environment.ldso32 = lib.mkDefault null;

  # clan-core's zfs.nix: same hostId as the install ISO / nixos-anywhere so
  # pools import without force, and never force-import root. The zfs-host-id
  # early-started unit lands in the initrd.
  networking.hostId = lib.mkDefault "8425e349";
  boot.zfs.forceImportRoot = lib.mkDefault false;

  # clan-core's nix-settings.nix (srvos-derived), gated on
  # enableRecommendedDefaults in the old deploy.
  nix.settings.connect-timeout = 5;
  nix.settings.log-lines = 25;
  # clan's nix-settings.nix appended after the repo's core.nix definition
  # (clan modules merged last), baking `flakes nix-command nix-command
  # flakes` into /etc/nix.conf; mkOrder pins that concatenation order.
  nix.settings.experimental-features = lib.mkOrder 1100 [
    "nix-command"
    "flakes"
  ];
  nix.settings.max-free = lib.mkDefault (3000 * 1024 * 1024);
  nix.settings.min-free = lib.mkDefault (512 * 1024 * 1024);
  nix.settings.builders-use-substitutes = true;
  nix.daemonCPUSchedPolicy = lib.mkDefault "batch";
  nix.daemonIOSchedClass = lib.mkDefault "idle";
  nix.daemonIOSchedPriority = lib.mkDefault 7;

  # clan-core set networking.domain to the clan's meta.domain; the fqdn
  # alias (savarcast.clan) shows up in /etc/hosts via the 127.0.0.2 entry.
  networking.domain = lib.mkDefault "clan";
  # Debug tools clan shipped on every machine. Order matters: this list is
  # merged before core.nix's, so gitMinimal (same default priority as the full
  # `git`) wins the /bin/git profile collision by being processed first, as in
  # the old clan build.
  environment.systemPackages = lib.mkOrder 900 (
    with pkgs;
    [
      nixos-facter
      dnsutils
      tcpdump
      curl
      jq
      htop
      gitMinimal
    ]
  );
}
