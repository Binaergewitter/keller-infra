{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
{
  imports = [
    # first: clan used to prepend its modules, so its debug-tool packages won
    # profile collisions (e.g. gitMinimal claims /bin/git)
    ./clan-defaults.nix
    ./secrets/user-passwords.nix
    ./editor/vim.nix
    ./binary-cache/nixos.nix
    ./minimal.nix
    # ./secrets/ssh_server.nix
    ./core.nix
    ./ntfy-announce.nix
    # ./overlays/default.nix
    # ./security/hotfix.nix
  ];

  environment.systemPackages = with pkgs; [
    nix-output-monitor
  ];

  # boot.kernelPackages = lib.mkDefault pkgs.linuxPackages;

  system.stateVersion = lib.mkForce "23.05";
}
