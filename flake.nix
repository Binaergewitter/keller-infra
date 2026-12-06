{
  inputs = {
    # nixpkgs the old savarcast toplevel was actually built with
    # (nixos-config flake.lock node nixpkgs_7 = channels.nixos.org/nixos-unstable)
    nixpkgs.url = "https://releases.nixos.org/nixos/unstable/nixos-26.11pre1125864.2786a2a72088/nixexprs.tar.xz";
    # clan-core's nixpkgs in nixos-config's lock — disko/sops-nix/datefinder
    # resolved their helper binaries from this rev there, pin it explicitly.
    disko = {
      url = "github:nix-community/disko/725ea35e410ad83be4931d1bff7e090eacaf3563";
      inputs.nixpkgs.url = "https://releases.nixos.org/nixpkgs/nixpkgs-26.11pre1084597.73e728ddb6b7/nixexprs.tar.xz";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix/5efb5a6f4f5ab192817d28557dd4d650fa14d866";
      inputs.nixpkgs.url = "https://releases.nixos.org/nixpkgs/nixpkgs-26.11pre1084597.73e728ddb6b7/nixexprs.tar.xz";
    };
    datefinder.url = "github:Binaergewitter/datefinder/c718d11e391df81e635da7040ab4993b903284a5";
    datefinder.inputs.nixpkgs.follows = "nixpkgs";
    # isso fork with [guard] honeypot-field patch + honeypot-rejection logging;
    # used by modules/bgt/savarcast/comments.nix
    isso = {
      url = "github:makefu/isso/edec36c77ef9a880d38977e1084f70ea540fea22";
      flake = false;
    };
    # GitOps self-update: savarcast polls this repo and switches on new
    # main commits (see modules/comin.nix)
    comin = {
      url = "github:nlewo/comin/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      lib = nixpkgs.lib;
      hosts = [ "savarcast" ];
    in
    {
      nixosConfigurations = lib.genAttrs hosts (
        host:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
            self = inputs.self;
            nixpkgs = inputs.nixpkgs;
          };
          modules = [
            inputs.disko.nixosModules.disko
            inputs.comin.nixosModules.comin
            inputs.sops-nix.nixosModules.sops
            ./modules/nixpkgs-config.nix
          ]
          ++ [
            ./machines/${host}/configuration.nix
            {
              networking.hostName = host;
              sops.defaultSopsFile = ./secrets/${host}.yaml;
            }
          ];
        }
      );
      devShells.x86_64-linux.default =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
        in
        pkgs.mkShell {
          packages = [
            pkgs.nixos-rebuild-ng
            pkgs.sops
            pkgs.age
            pkgs.ssh-to-age
            pkgs.git
            pkgs.nixfmt
          ];
        };
    };
}
