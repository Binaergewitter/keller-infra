{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    # ../../modules/temp/testusers.nix

    # hardware
    ./hardware-configuration.nix

    ../../modules

    # Monitoring
    ../../modules/bgt/telegraf.nix
    # ../../modules/nix-community/supervision.nix

    # users
    ../../modules/home-manager
    ../../modules/home-manager/cli.nix

    # Security
    # ../../modules/sshd-totp.nix
    ../../modules/bgt/login.nix
    {
      services.openssh.settings.PermitRootLogin = "prohibit-password"; # make default explicit, root user may never log in via password on savarcast
    }

    # Tools
    ../../modules/tools/core.nix
    ../../modules/zsh
    # ../../modules/mosh.nix
    # Networking
    # savarcast is special-purpose system, no need for other ways inside the machine, ingo will fix if we shout
    # ../../modules/tinc/retiolum.nix
    # ../../modules/wireguard/wiregrill-client.nix

    # services
    ../../modules/bgt/savarcast/download.nix
    ../../modules/bgt/savarcast/comments.nix
    ../../modules/bgt/savarcast/search.nix
    ../../modules/bgt/gecloudpad/default.nix
    ../../modules/bgt/etherpad.binaergewitter.de.nix
    ../../modules/bgt/plan.binaergewitter.de.nix

    # GitOps self-update from this repo's main branch
    ../../modules/comin.nix

    # TODO: migration required
    # ../../modules/bgt/backup.nix
    # TODO: isso + isso backup

  ];

  # Network
  networking = {
    useDHCP = true;
    firewall = {
      allowedTCPPorts = [
        80
        443
      ];
      allowPing = true;
      logRefusedConnections = false;
    };
    nameservers = [ "8.8.8.8" ];
  };
}
