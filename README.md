# Binärgewitter Keller Infra Repo

deploy nixos machines managed for binärgewitter (e.g. savarcast which manages isso comments).

## auto-deploy

savarcast will deploy itself if the main branch of this repo changes. [`comin`](https://github.com/nlewo/comin) is used for this.
Create a PR, merge pr to master and a couple of minutes later savarcast will follow.

## manual deploy

If you ever need to deploy savarcast, run:

```
nixos-rebuild --flake .#savarcast switch --target-host root@savarcast --build-host localhost
```
