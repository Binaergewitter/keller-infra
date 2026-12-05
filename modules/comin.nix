# comin (https://github.com/nlewo/comin): GitOps self-update
#
# Savarcast runs comin in pull mode: it polls this repository and deploys
# its own NixOS configuration (nixosConfigurations.<networking.hostName>)
# automatically whenever a new commit lands on the main branch.
{ ... }:
{
  services.comin = {
    enable = true;

    remotes = [
      {
        name = "origin";
        url = "https://github.com/Binaergewitter/keller-infra.git";
        # deploy everything committed to the main branch
        branches.main.name = "main";
        branches.main.operation = "switch";
      }
    ];
  };
}

# e2e: trigger comin self-deploy (safe no-op comment)
