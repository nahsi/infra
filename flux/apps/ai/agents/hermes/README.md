# Hermes agents

Git owns the managed config (`/etc/hermes/config.yaml`, rendered from `hermesConfig`
in `base/release.yml` plus the overlay patch), `SOUL.md`, and the `qwen-image` skill.
These are read-only mounts. heron also gets its Hindsight settings this way.

Hermes owns everything else under `/opt/data` on the agent's PVC: plugins, hub skills,
bundled skills, sessions, and its own `config.yaml` user layer. Managed values win over
that layer, so do not set Git-owned keys there.

## One-time setup per agent

```sh
h() { kubectl exec -n ai-agents-<agent> deploy/hermes -c main -- hermes "$@"; }

h plugins install <name> --yes-deps --no-enable   # mnemosyne on gabriel and proba, hindsight on heron
h plugins enable <name>
h skills install ilyautov/humanizer-ru/skills/humanizer-ru --yes
h config set stt.backend openai
kubectl rollout restart -n ai-agents-<agent> deploy/hermes
```

Hermes installs `langfuse` by itself at first start. `memory.provider` in the managed
config selects the memory plugin; its Python packages are installed only on enable.
`install --enable` fails for hindsight, because it tries to set the managed `memory.provider`.

`stt.backend` works around Hermes ignoring a managed `stt.provider`. Once
[hermes-agent#171803](https://github.com/NousResearch/hermes-agent/pull/171803) is in the
deployed version, run `h config unset stt.backend` and drop that step.

## Update or remove

```sh
h plugins check-updates
h plugins update <name>
h plugins remove <name>
h skills update humanizer-ru
h skills uninstall humanizer-ru --yes
```
