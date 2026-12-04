{
  inputs = {
    # nixpkgs the old savarcast toplevel was actually built with
    # (nixos-config flake.lock node nixpkgs_7 = channels.nixos.org/nixos-unstable)
    nixpkgs.url = "https://releases.nixos.org/nixos/unstable/nixos-26.11pre1125864.2786a2a72088/nixexprs.tar.xz";
    # clan-core's nixpkgs in nixos-config's lock — disko/sops-nix/datefinder/nix-writers
    # resolved their helper binaries from this rev there, pin it explicitly.
    disko = {
      url = "github:nix-community/disko/725ea35e410ad83be4931d1bff7e090eacaf3563";
      inputs.nixpkgs.url = "https://releases.nixos.org/nixpkgs/nixpkgs-26.11pre1084597.73e728ddb6b7/nixexprs.tar.xz";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix/5efb5a6f4f5ab192817d28557dd4d650fa14d866";
      inputs.nixpkgs.url = "https://releases.nixos.org/nixpkgs/nixpkgs-26.11pre1084597.73e728ddb6b7/nixexprs.tar.xz";
    };
    # home-manager input is registered but inert: every home-manager.users.makefu
    # definition is disabled for now (see machines/savarcast/configuration.nix).
    # Pinned to node home-manager_2 (c58ead12) from nixos-config's lock.
    home-manager = {
      url = "github:nix-community/home-manager/c58ead12efcac436afffa93a22099a5595eb4157";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    datefinder.url = "github:Binaergewitter/datefinder/c718d11e391df81e635da7040ab4993b903284a5";
    datefinder.inputs.nixpkgs.follows = "nixpkgs";
    # isso fork with [guard] honeypot-field patch; used by modules/bgt/savarcast/comments.nix
    isso = {
      url = "github:makefu/isso/44409f7b3e52f3e8f5564a6e9114cd6d51e61a1d";
      flake = false;
    };
    nix-writers.url = "git+https://cgit.krebsco.de/nix-writers?rev=66a1f6833464bbb121b6d94247ad769f277351f8";
    nix-writers.inputs.nixpkgs.follows = "nixpkgs";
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
            genid = import ./lib/genid.nix { inherit lib; };
          };
          modules = [
            inputs.disko.nixosModules.disko
            inputs.sops-nix.nixosModules.sops
            inputs.home-manager.nixosModules.default
            ./modules/nixpkgs-config.nix
            ./nixos-modules/krebs.nix
            ./nixos-modules/state.nix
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
