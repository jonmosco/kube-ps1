#!/usr/bin/env bats

source "${BATS_TEST_DIRNAME}/../kube-ps1.sh" >/dev/null 2>/dev/null

load common

@test "kubeon with no arguments" {
  run bash -c 'set -e; source "$1" >/dev/null 2>&1; kubeon; printf "%s" "$KUBE_PS1_ENABLED"' \
    _ "${BATS_TEST_DIRNAME}/../kube-ps1.sh"
  [ "$status" -eq 0 ]
  [ "$output" = "on" ]
}

@test "kubeon with --help" {
  run kubeon --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Toggle kube-ps1 prompt on"* ]]
}

@test "kubeon with -g" {
  run kubeon -g
  [ "$status" -eq 0 ]
  [ ! -f "$_KUBE_PS1_DISABLE_PATH" ]
}

@test "kubeon with invalid flag" {
  run kubeon --invalid
  [ "$status" -eq 1 ]
  [[ "$output" == *"error: unrecognized flag --invalid"* ]]
}

@test "kubeoff with no arguments" {
  run bash -c 'set -e; source "$1" >/dev/null 2>&1; KUBE_PS1_ENABLED=on; kubeoff; printf "%s" "$KUBE_PS1_ENABLED"' \
    _ "${BATS_TEST_DIRNAME}/../kube-ps1.sh"
  [ "$status" -eq 0 ]
  [ "$output" = "off" ]
}

@test "kubeoff with --help" {
  run kubeoff --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Toggle kube-ps1 prompt off"* ]]
}

@test "kubeoff with -g" {
  run kubeoff -g
  [ "$status" -eq 0 ]
  [ -f "$_KUBE_PS1_DISABLE_PATH" ]
}

@test "kubeoff with invalid flag" {
  run kubeoff --invalid
  [ "$status" -eq 1 ]
  [[ "$output" == *"error: unrecognized flag --invalid"* ]]
}

@test "kube_ps1_shell_type returns correct shell type" {
  # Simulate bash
  export BASH_VERSION="5.0.0"
  run _kube_ps1_shell_type
  [ "$status" -eq 0 ]
  [ "$output" = "bash" ]

  # Simulate zsh
  unset BASH_VERSION
  export ZSH_VERSION="5.0.0"
  run _kube_ps1_shell_type
  [ "$status" -eq 0 ]
  [ "$output" = "zsh" ]
}

@test "_kube_ps1_binary_check returns true for existing command" {
  run _kube_ps1_binary_check ls
  [ "$status" -eq 0 ]
}

@test "_kube_ps1_binary_check returns false for non-existing command" {
  run _kube_ps1_binary_check nonexistingcommand
  [ "$status" -ne 0 ]
}

@test "_kube_ps1_symbol returns the default symbol" {
  run _kube_ps1_symbol
  [ "$status" -eq 0 ]
  echo "$output"
  [[ "$output" == *"⎈"* ]]
}

@test "export KUBE_PS1_SYMBOL_CUSTOM=k8s returns 󱃾" {
  export KUBE_PS1_SYMBOL_CUSTOM=k8s
  run _kube_ps1_symbol
  [ "$status" -eq 0 ]
  echo "$output"
  [[ "$output" == *"󱃾"* ]]
}

@test "export KUBE_PS1_SYMBOL_CUSTOM=img returns ☸️" {
  export KUBE_PS1_SYMBOL_CUSTOM=img
  run _kube_ps1_symbol
  [ "$status" -eq 0 ]
  echo "$output"
  [[ "$output" == *"☸️"* ]]
}

@test "export KUBE_PS1_SYMBOL_CUSTOM=oc returns " {
  export KUBE_PS1_SYMBOL_CUSTOM=oc
  run _kube_ps1_symbol
  [ "$status" -eq 0 ]
  echo "$output"
  [[ "$output" == *""* ]]
}

@test "export KUBE_PS1_SYMBOL_CUSTOM=k3s returns  in K3s yellow" {
  export KUBE_PS1_SYMBOL_CUSTOM=k3s
  _KUBE_PS1_TPUT_AVAILABLE=false
  run _kube_ps1_symbol
  [ "$status" -eq 0 ]
  [[ "$output" == *""* ]]
  [[ "$output" == *"[38;5;220m"* ]]
}

@test "export KUBE_PS1_SYMBOL_CUSTOM=rancher returns  in Rancher blue" {
  export KUBE_PS1_SYMBOL_CUSTOM=rancher
  _KUBE_PS1_TPUT_AVAILABLE=false
  run _kube_ps1_symbol
  [ "$status" -eq 0 ]
  [[ "$output" == *""* ]]
  [[ "$output" == *"[38;5;27m"* ]]
}

@test "export KUBE_PS1_SYMBOL_CUSTOM accepts arbitrary custom symbols in bash and zsh" {
  export KUBE_PS1_SYMBOL_CUSTOM="🚀"
  run _kube_ps1_symbol
  [ "$status" -eq 0 ]
  [[ "$output" == *"🚀"* ]]

  export KUBE_PS1_SYMBOL_CUSTOM="-k3s"
  export KUBE_PS1_SYMBOL_COLOR=default
  run _kube_ps1_symbol
  [ "$status" -eq 0 ]
  [[ "$output" == "-k3s"* ]]

  unset KUBE_PS1_SYMBOL_COLOR
  if command -v zsh >/dev/null; then
    run zsh -f -c '
      source "$1" >/dev/null 2>&1
      KUBE_PS1_SYMBOL_CUSTOM=k3s
      print -r -- "$(_kube_ps1_symbol)"
      KUBE_PS1_SYMBOL_CUSTOM=rancher
      print -r -- "$(_kube_ps1_symbol)"
      KUBE_PS1_SYMBOL_CUSTOM="🚀"
      print -r -- "$(_kube_ps1_symbol)"
    ' _ "${BATS_TEST_DIRNAME}/../kube-ps1.sh"
    [ "$status" -eq 0 ]
    [[ "$output" == *"%F{220}"*$'\xee\xa0\x91'* ]]
    [[ "$output" == *"%F{27}"*$'\xee\xa2\x84'* ]]
    [[ "$output" == *"🚀"* ]]
  fi
}

@test "kube_ps1 returns correct prompt when enabled" {
  export KUBE_PS1_ENABLED="on"
  export KUBE_PS1_CONTEXT="minikube"
  export KUBE_PS1_NAMESPACE="default"
  run kube_ps1
  [ "$status" -eq 0 ]
  [[ "$output" == *"minikube"* ]]
  [[ "$output" == *"default"* ]]
}

@test "kube_ps1 returns empty prompt when disabled" {
  export KUBE_PS1_ENABLED="off"
  run kube_ps1
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "hide-if-no-context hides a namespace-only prompt without a config" {
  mock_kube_client() {
    return 0
  }

  export KUBE_PS1_BINARY=mock_kube_client
  export KUBE_PS1_CONTEXT_ENABLE=false
  export KUBE_PS1_HIDE_IF_NOCONTEXT=true
  export HOME="${BATS_TEST_TMPDIR}/no-home"
  unset KUBECONFIG
  _KUBE_PS1_KUBECONFIG_CACHE=
  _KUBE_PS1_LAST_TIME=0

  _kube_ps1_prompt_update
  run kube_ps1

  [ "$status" -eq 0 ]
  [ "${_KUBE_PS1_HAS_CONTEXT}" = false ]
  [ -z "$output" ]
}

@test "hide-if-no-context displays a namespace-only prompt with a context" {
  mock_kube_client() {
    if [[ "$*" == *"config view"* ]]; then
      printf 'active-context\037active-namespace'
    fi
  }

  export KUBE_PS1_BINARY=mock_kube_client
  export KUBE_PS1_CONTEXT_ENABLE=false
  export KUBE_PS1_HIDE_IF_NOCONTEXT=true
  export KUBE_PS1_SYMBOL_ENABLE=false
  export KUBE_PS1_NS_COLOR=

  _kube_ps1_get_context_ns
  run kube_ps1

  [ "$status" -eq 0 ]
  [ "${_KUBE_PS1_HAS_CONTEXT}" = true ]
  [[ "$output" == *"active-namespace"* ]]
}

@test "prompt update refreshes after the configured binary becomes available again" {
  export HOME="${BATS_TEST_TMPDIR}"
  unset KUBECONFIG
  export KUBE_PS1_BINARY=mock_recovering_client
  export KUBE_PS1_ENABLED=on
  export KUBE_PS1_CONTEXT_ENABLE=true
  export KUBE_PS1_NS_ENABLE=true
  export KUBE_PS1_HIDE_IF_NOCONTEXT=true

  mock_recovering_client() {
    case "$*" in
      *'config view'*) printf 'active-context\037active-namespace' ;;
    esac
  }

  _kube_ps1_prompt_update
  [ "${KUBE_PS1_CONTEXT}" = active-context ]
  [ "${_KUBE_PS1_LAST_TIME}" -gt 0 ]

  unset -f mock_recovering_client
  _kube_ps1_prompt_update
  [ "${KUBE_PS1_CONTEXT}" = BINARY-N/A ]
  [ "${_KUBE_PS1_LAST_TIME}" = 0 ]
  run kube_ps1
  [[ "$output" == *BINARY-N/A* ]]

  mock_recovering_client() {
    case "$*" in
      *'config view'*) printf 'restored-context\037restored-namespace' ;;
    esac
  }

  _kube_ps1_prompt_update
  [ "${KUBE_PS1_CONTEXT}" = restored-context ]
  [ "${KUBE_PS1_NAMESPACE}" = restored-namespace ]
  [ "${_KUBE_PS1_HAS_CONTEXT}" = true ]
  [ "${_KUBE_PS1_LAST_TIME}" -gt 0 ]
}

@test "context refresh records the current timestamp" {
  mock_clock_client() { return 0; }
  export KUBE_PS1_BINARY=mock_clock_client
  local before after
  before=$(date +%s)
  _kube_ps1_get_context_ns
  after=$(date +%s)
  [ "${_KUBE_PS1_LAST_TIME}" -ge "$before" ]
  [ "${_KUBE_PS1_LAST_TIME}" -le "$after" ]
}

@test "context customization does not affect context availability" {
  mock_kube_client() {
    if [[ "$*" == *"config view"* ]]; then
      printf 'active-context\037active-namespace'
    fi
  }
  format_context_as_na() {
    printf 'N/A'
  }

  export KUBE_PS1_BINARY=mock_kube_client
  export KUBE_PS1_CONTEXT_ENABLE=true
  export KUBE_PS1_HIDE_IF_NOCONTEXT=true
  export KUBE_PS1_CLUSTER_FUNCTION=format_context_as_na
  export KUBE_PS1_SYMBOL_ENABLE=false
  export KUBE_PS1_CTX_COLOR=
  export KUBE_PS1_NS_COLOR=

  _kube_ps1_get_context_ns
  run kube_ps1

  [ "$status" -eq 0 ]
  [ "${_KUBE_PS1_HAS_CONTEXT}" = true ]
  [[ "$output" == *"active-namespace"* ]]
}

@test "_kube_ps1_config_files preserves paths with spaces and glob characters" {
  export KUBECONFIG="/tmp/my config:/tmp/other *"
  _kube_ps1_config_files
  [ "${#_KUBE_PS1_CONFIG_FILES[@]}" -eq 2 ]
  [ "${_KUBE_PS1_CONFIG_FILES[0]}" = "/tmp/my config" ]
  [ "${_KUBE_PS1_CONFIG_FILES[1]}" = "/tmp/other *" ]
}

@test "zsh preserves KUBECONFIG paths with spaces and glob characters" {
  command -v zsh >/dev/null || skip "zsh not installed"
  run zsh -c '
    source "$1" >/dev/null 2>&1
    KUBECONFIG="/tmp/my config:/tmp/other *"
    _kube_ps1_config_files
    print -r -- "${#_KUBE_PS1_CONFIG_FILES[@]}"
    for f in "${_KUBE_PS1_CONFIG_FILES[@]}"; do
      print -r -- "[$f]"
    done
  ' _ "${BATS_TEST_DIRNAME}/../kube-ps1.sh"
  [ "$status" -eq 0 ]
  [[ "$output" == *$'2\n[/tmp/my config]\n[/tmp/other *]'* ]]
}

@test "prompt update watches kubeconfig files with spaces" {
  run bash -c '
    set -e
    tmpdir=$(mktemp -d)
    trap "rm -rf \"$tmpdir\"" EXIT
    touch -t 200001010000 "$tmpdir/kube config"
    export KUBECONFIG="$tmpdir/kube config"
    export KUBE_PS1_BINARY=ls
    source "$1" >/dev/null 2>&1
    calls=0
    _kube_ps1_get_context_ns() {
      calls=$((calls + 1))
      _KUBE_PS1_LAST_TIME=$(date +%s)
      _KUBE_PS1_CFGFILES_READ_CACHE=":$KUBECONFIG"
      KUBE_PS1_CONTEXT=ctx
      KUBE_PS1_NAMESPACE=ns
    }
    _kube_ps1_prompt_update
    _kube_ps1_prompt_update
    [ "$calls" -eq 1 ]
    touch -t 209901010000 "$tmpdir/kube config"
    _kube_ps1_prompt_update
    [ "$calls" -eq 2 ]
  ' _ "${BATS_TEST_DIRNAME}/../kube-ps1.sh"
  [ "$status" -eq 0 ]
}

@test "namespace lookup supports a binary path with spaces" {
  run bash -c '
    set -e
    tmpdir=$(mktemp -d)
    trap "rm -rf \"$tmpdir\"" EXIT
    mkdir "$tmpdir/bin dir"
    cat > "$tmpdir/bin dir/kubectl" <<"EOF"
#!/bin/sh
printf "ctx\037space-ns\n"
EOF
    chmod +x "$tmpdir/bin dir/kubectl"
    export KUBECONFIG="$tmpdir/config"
    export KUBE_PS1_BINARY="$tmpdir/bin dir/kubectl"
    source "$1" >/dev/null 2>&1
    _kube_ps1_get_context_ns
    [ "$KUBE_PS1_NAMESPACE" = "space-ns" ]
  ' _ "${BATS_TEST_DIRNAME}/../kube-ps1.sh"
  [ "$status" -eq 0 ]
}

@test "context and namespace refresh uses a single kubectl call" {
  run bash -c '
    set -e
    tmpdir=$(mktemp -d)
    trap "rm -rf \"$tmpdir\"" EXIT
    cat > "$tmpdir/kubectl" <<"EOF"
#!/bin/sh
printf "%s\n" "$*" >> "$KUBECTL_LOG"
printf "ctx\037ns\n"
EOF
    chmod +x "$tmpdir/kubectl"
    export KUBECTL_LOG="$tmpdir/calls.log"
    export KUBE_PS1_BINARY="$tmpdir/kubectl"
    export KUBECONFIG="$tmpdir/nonexistent"
    source "$1" >/dev/null 2>&1

    _kube_ps1_get_context_ns
    [ "$KUBE_PS1_CONTEXT" = "ctx" ]
    [ "$KUBE_PS1_NAMESPACE" = "ns" ]
    [ "$(wc -l < "$KUBECTL_LOG")" -eq 1 ]

    : > "$KUBECTL_LOG"
    KUBE_PS1_CONTEXT_ENABLE=false
    KUBE_PS1_NS_ENABLE=false
    KUBE_PS1_HIDE_IF_NOCONTEXT=false
    _kube_ps1_get_context_ns
    [ ! -s "$KUBECTL_LOG" ]
  ' _ "${BATS_TEST_DIRNAME}/../kube-ps1.sh"
  [ "$status" -eq 0 ]
}

@test "spaceship adapter exposes kube-ps1 as a custom section" {
  command -v zsh >/dev/null || skip "zsh not installed"
  run zsh -f -c '
    source "$1" >/dev/null 2>&1
    source "$2" >/dev/null 2>&1
    _kube_ps1_prompt_update() { :; }
    KUBE_PS1_ENABLED=on
    KUBE_PS1_CONTEXT=ctx
    KUBE_PS1_NAMESPACE=ns
    KUBE_PS1_SYMBOL_ENABLE=false
    KUBE_PS1_CONTEXT_ENABLE=true
    KUBE_PS1_NS_ENABLE=true
    KUBE_PS1_PREFIX="("
    KUBE_PS1_SUFFIX=")"
    KUBE_PS1_DIVIDER=":"
    KUBE_PS1_CTX_COLOR=""
    KUBE_PS1_NS_COLOR=""
    spaceship::section::v4() { print -r -- "SECTION:$*"; }

    out=$(spaceship_kube_ps1)
    print -r -- "out=$out"

    SPACESHIP_KUBE_PS1_SHOW=false
    hidden=$(spaceship_kube_ps1)
    print -r -- "hidden=[$hidden]"

    SPACESHIP_KUBE_PS1_SHOW=true
    kube_ps1() { :; }
    empty=$(spaceship_kube_ps1)
    print -r -- "empty=[$empty]"
  ' _ "${BATS_TEST_DIRNAME}/../kube-ps1.sh" "${BATS_TEST_DIRNAME}/../contrib/spaceship-kube-ps1.zsh"
  [ "$status" -eq 0 ]
  [[ "$output" == *"SECTION:--color white"* ]]
  [[ "$output" == *"(ctx:ns)"* ]]
  [[ "$output" == *"hidden=[]"* ]]
  [[ "$output" == *"empty=[]"* ]]
}

@test "fish fetches initially without a config and recovers after missing binary" {
  command -v fish >/dev/null || skip "fish not installed"
  run env HOME="${BATS_TEST_TMPDIR}/home" PATH="${BATS_TEST_DIRNAME}/fish:$PATH" KUBECONFIG= \
    MOCK_CONTEXT=active-context MOCK_NS=active-ns \
    fish --no-config "${BATS_TEST_DIRNAME}/fish/initial_fetch_recovery.fish" \
      "${BATS_TEST_DIRNAME}/../kube-ps1.fish"
  [ "$status" -eq 0 ]
}

@test "fish hide-if-no-context honors raw context availability" {
  command -v fish >/dev/null || skip "fish not installed"
  run env HOME="${BATS_TEST_TMPDIR}/home" PATH="${BATS_TEST_DIRNAME}/fish:$PATH" KUBECONFIG= \
    MOCK_CONTEXT= MOCK_NS=orphan-ns \
    fish --no-config "${BATS_TEST_DIRNAME}/fish/hide_no_context.fish" \
      "${BATS_TEST_DIRNAME}/../kube-ps1.fish"
  [ "$status" -eq 0 ]
}

@test "fish hide-if-no-context stays visible when formatter returns N/A" {
  command -v fish >/dev/null || skip "fish not installed"
  run env HOME="${BATS_TEST_TMPDIR}/home" PATH="${BATS_TEST_DIRNAME}/fish:$PATH" KUBECONFIG= \
    MOCK_CONTEXT=active-context MOCK_NS=active-ns \
    fish --no-config "${BATS_TEST_DIRNAME}/fish/hide_formatter_na.fish" \
      "${BATS_TEST_DIRNAME}/../kube-ps1.fish"
  [ "$status" -eq 0 ]
}

@test "fish detects symlink mtime changes" {
  command -v fish >/dev/null || skip "fish not installed"
  run env HOME="${BATS_TEST_TMPDIR}/home" KUBECONFIG= \
    fish --no-config "${BATS_TEST_DIRNAME}/fish/symlink_mtime.fish" \
      "${BATS_TEST_DIRNAME}/../kube-ps1.fish"
  [ "$status" -eq 0 ]
}

@test "fish supports rancher preset and arbitrary KUBE_PS1_SYMBOL_CUSTOM" {
  command -v fish >/dev/null || skip "fish not installed"
  run env HOME="${BATS_TEST_TMPDIR}/home" PATH="${BATS_TEST_DIRNAME}/fish:$PATH" KUBECONFIG= \
    MOCK_CONTEXT=active-context MOCK_NS=active-ns \
    fish --no-config "${BATS_TEST_DIRNAME}/fish/custom_symbol.fish" \
      "${BATS_TEST_DIRNAME}/../kube-ps1.fish"
  [ "$status" -eq 0 ]
}

@test "changing directories refreshes relative and mixed KUBECONFIG paths only" {
  export HOME="$BATS_TEST_TMPDIR"
  export KUBE_PS1_BINARY="$HOME/mock-kubectl"
  mkdir "$HOME/dev" "$HOME/prod"
  echo dev > "$HOME/dev/config"
  echo prod > "$HOME/prod/config"
  touch -t 200001010000 "$HOME/dev/config" "$HOME/prod/config" "$KUBECONFIG"
  cat > "$KUBE_PS1_BINARY" <<'MOCK'
#!/bin/sh
echo lookup >> "$HOME/calls"
cat config
MOCK
  chmod +x "$KUBE_PS1_BINARY"
  local shell script paths
  local -a options
  for shell in bash zsh fish; do
    command -v "$shell" >/dev/null || continue
    options=()
    script="$BATS_TEST_DIRNAME/../kube-ps1.sh"
    if [[ "$shell" == fish ]]; then
      script="$BATS_TEST_DIRNAME/../kube-ps1.fish"
      options=(--no-config)
    fi
    for paths in ./config "$HOME/kubeconfig:config" "$HOME/kubeconfig"; do
      : > "$HOME/calls"
      run env KUBECONFIG="$paths" SCRIPT="$script" "$shell" "${options[@]}" -c '
        source "$SCRIPT"
        cd "$HOME/dev"
        _kube_ps1_prompt_update
        echo "$KUBE_PS1_CONTEXT"
        cd "$HOME/prod"
        _kube_ps1_prompt_update
        echo "$KUBE_PS1_CONTEXT"
      '
      [ "$status" -eq 0 ]
      if [[ "$paths" == "$HOME/kubeconfig" ]]; then
        [ "$(wc -l < "$HOME/calls")" -eq 1 ]
      else
        [ "$output" = $'dev\nprod' ]
      fi
    done
  done
}
