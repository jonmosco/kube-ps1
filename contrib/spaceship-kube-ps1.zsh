# Spaceship custom section adapter for kube-ps1
#
# Spaceship owns PROMPT/RPROMPT and rewrites them on every prompt, so
# PROMPT='$(kube_ps1)'$PROMPT does not work with the Spaceship theme.
# Use this custom section instead.
#
# References:
# - https://github.com/jonmosco/kube-ps1/issues/188
# - https://github.com/spaceship-prompt/spaceship-prompt/issues/1426

SPACESHIP_KUBE_PS1_SHOW="${SPACESHIP_KUBE_PS1_SHOW=true}"
SPACESHIP_KUBE_PS1_ASYNC="${SPACESHIP_KUBE_PS1_ASYNC=false}"
SPACESHIP_KUBE_PS1_COLOR="${SPACESHIP_KUBE_PS1_COLOR="white"}"
SPACESHIP_KUBE_PS1_PREFIX="${SPACESHIP_KUBE_PS1_PREFIX=""}"
SPACESHIP_KUBE_PS1_SUFFIX="${SPACESHIP_KUBE_PS1_SUFFIX=""}"

spaceship_kube_ps1() {
  [[ "$SPACESHIP_KUBE_PS1_SHOW" == false ]] && return
  (( $+functions[kube_ps1] )) || return
  (( $+functions[spaceship::section::v4] )) || return

  # Refresh context/namespace before Spaceship renders its sections.
  _kube_ps1_prompt_update

  local content
  content="$(kube_ps1)"
  [[ -z "$content" ]] && return

  spaceship::section::v4 \
    --color "$SPACESHIP_KUBE_PS1_COLOR" \
    --prefix "$SPACESHIP_KUBE_PS1_PREFIX" \
    --suffix "$SPACESHIP_KUBE_PS1_SUFFIX" \
    "$content"
}
