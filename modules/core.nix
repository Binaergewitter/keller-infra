{
  pkgs,
  ...
}:
let
  # makefu's ssh key; also installed for auphonic (see bgt/savarcast/download.nix)
  makefu_key = builtins.readFile ./makefu.pub;
in
{
  # users are super important
  users.users = {
    root.openssh.authorizedKeys.keys = [ makefu_key ];
    makefu = {
      uid = 9001;
      group = "users";
      home = "/home/makefu";
      createHome = true;
      isNormalUser = true;
      useDefaultShell = true;
      extraGroups = [ "wheel" ];
      openssh.authorizedKeys.keys = [ makefu_key ];
    };
  };
  # nix.settings.trusted-users = [ "makefu" ];
  nix.settings.experimental-features = [
    "flakes"
    "nix-command"
  ];
  environment.systemPackages = with pkgs; [
    jq
    git
    gnumake
    rxvt-unicode-unwrapped.terminfo
    htop
  ];

  #programs.bash.completion.enable = true;

  environment.shellAliases = {
    # TODO: see .aliases
    lsl = "ls -lAtr";
    ip = "ip -c -br";
    dmesg = "dmesg -L --reltime";
    psg = "ps -ef | grep";
    nmap = "nmap -oN $HOME/loot/scan-`date +\%s`.nmap -oX $HOME/loot/scan-`date +%s`.xml";
    grep = "grep --color=auto";
  };

  nix.extraOptions = ''
    auto-optimise-store = true
    keep-outputs = true
    keep-derivations = true
  '';

  #security.wrappers.sendmail = {
  #  source = "${pkgs.exim}/bin/sendmail";
  #  setuid = true;
  #};
  services.journald.settings.Journal = {
    SystemMaxUse = "1G";
    RuntimeMaxUse = "128M";
  };
  environment.pathsToLink = [ "/share" ];
  security.acme = {
    defaults.email = "letsencrypt@syntax-fehler.de";
    acceptTerms = true;
  };

  # udev rules from the former home-manager cli module (yubikey/fido2)
  services.udev.packages = with pkgs; [
    libu2f-host
    yubikey-personalization
  ];

  boot.kernel.sysctl."kernel.dmesg_restrict" = 0;
}
