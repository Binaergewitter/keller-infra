{ pkgs, ... }:

# tools i use when actually working with the host.
# package version will now be maintained by nix-rebuild
#
{
  imports = [
    ./htop.nix
  ];
  environment.systemPackages = with pkgs; [
    acpi
    bc
    rsync
    exif
    file
    lsof
    which
    screen
    tmux
    rename # rename 's/^/hello/' *.txt

    # fs
    iotop

    # io
    pv
    p7zip

    # net
    wget
    curl
    tcpdump
    sysstat
    iftop

    git
    jq
    parallel
    proot

  ];
}
