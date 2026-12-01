# Shaq secrets

sops-nix encrypted secrets for the Shaq host. Recipients are defined by the
`secrets/Shaq/...` rules in the repo-root `.sops.yaml`; they're consumed in
`systems/x86_64-linux/Shaq/sops.nix`.

| File           | sops format | Consumed as                       |
| -------------- | ----------- | --------------------------------- |
| `default.yaml` | yaml        | `cloudflare_api_token` (ddclient) |
