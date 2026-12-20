# Contrib integrations and workarounds

This directory contains optional adapters and workarounds for prompt frameworks
and other projects that integrate with kube-ps1.

## Spaceship

Spaceship owns `PROMPT`/`RPROMPT` and rewrites them on every prompt via
`spaceship::populate`, so setting `PROMPT='$(kube_ps1)'$PROMPT` does not work
with the Spaceship theme. Instead, load kube-ps1 as a Spaceship custom section
using the adapter in `contrib/`:

```zsh
source /path/to/kube-ps1.sh
source /path/to/kube-ps1/contrib/spaceship-kube-ps1.zsh

spaceship add kube_ps1
# Or add it to the right prompt:
# spaceship add kube_ps1 --order rprompt
```

Remove any existing `PROMPT='$(kube_ps1)'$PROMPT` entry when using Spaceship.

The adapter supports these options:

| Variable | Default | Meaning |
| :------- | :-----: | ------- |
| `SPACESHIP_KUBE_PS1_SHOW` | `true` | Show the kube-ps1 section |
| `SPACESHIP_KUBE_PS1_ASYNC` | `false` | Render asynchronously; keep `false` because kube-ps1 caches updates in its own `precmd` hook |
| `SPACESHIP_KUBE_PS1_COLOR` | `white` | Spaceship section color wrapper |
| `SPACESHIP_KUBE_PS1_PREFIX` | empty | Spaceship section prefix |
| `SPACESHIP_KUBE_PS1_SUFFIX` | empty | Spaceship section suffix |

If you only need context/namespace display and do not need kube-ps1 options,
Spaceship also has a built-in Kubernetes section:

```zsh
SPACESHIP_KUBECTL_SHOW=true
SPACESHIP_KUBECTL_CONTEXT_SHOW=true
SPACESHIP_KUBECTL_CONTEXT_SHOW_NAMESPACE=true
```

References:

- https://github.com/jonmosco/kube-ps1/issues/188
- https://github.com/spaceship-prompt/spaceship-prompt/issues/1426
