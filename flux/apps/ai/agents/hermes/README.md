# Hermes agents

Git owns the managed config (`/etc/hermes/config.yaml`, rendered from `hermesConfig`
in `base-v1/release.yml` plus the overlay patch), `SOUL.md`, and the `qwen-image` skill.
These are read-only mounts.

Hermes owns everything else under `/opt/data` on the agent's PVC: plugins, hub skills,
bundled skills, sessions, and its own `config.yaml` user layer. Managed values win over
that layer, so do not set Git-owned keys there.

## One-time setup per agent

```sh
h() { kubectl exec -n ai-agents-<agent> deploy/hermes -c main -- hermes "$@"; }

h plugins install langfuse --yes-deps --no-enable
h plugins install mnemosyne --yes-deps --no-enable   # hindsight on heron
h skills install ilyautov/humanizer-ru/skills/humanizer-ru --yes
```

`plugins.enabled` and `memory.provider` in the managed config turn them on.

## Update or remove

```sh
h plugins check-updates
h plugins update <name>
h plugins remove <name>
h skills update humanizer-ru
h skills uninstall humanizer-ru --yes
```
