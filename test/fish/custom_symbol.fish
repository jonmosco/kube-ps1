#!/usr/bin/env fish

function assert_contains
    if not string match -q -- "*$argv[2]*" "$argv[1]"
        printf 'expected [%s] to contain [%s]\n' "$argv[1]" "$argv[2]" >&2
        exit 1
    end
end

function assert_eq
    if test "$argv[1]" != "$argv[2]"
        printf 'expected [%s], got [%s]\n' "$argv[2]" "$argv[1]" >&2
        exit 1
    end
end

set -gx KUBE_PS1_BINARY mock_kubectl
set -gx KUBE_PS1_CTX_COLOR ""
set -gx KUBE_PS1_NS_COLOR ""

source "$argv[1]" >/dev/null 2>&1

# Default symbol
set -l default_sym (_kube_ps1_symbol)
assert_contains "$default_sym" \u2638

# K3s preset uses \ue811 and K3s yellow (#ffc61c)
set -g KUBE_PS1_SYMBOL_CUSTOM k3s
set -l expected_k3s (_kube_ps1_color_fg ffc61c \ue811)
set -l k3s_sym (_kube_ps1_symbol)
assert_eq "$k3s_sym" "$expected_k3s"

# Rancher preset uses \ue884 and Rancher blue (#2453ff)
set -g KUBE_PS1_SYMBOL_CUSTOM rancher
set -l expected_rancher (_kube_ps1_color_fg 2453ff \ue884)
set -l rancher_sym (_kube_ps1_symbol)
assert_eq "$rancher_sym" "$expected_rancher"

# Arbitrary custom symbol
set -g KUBE_PS1_SYMBOL_CUSTOM "🚀"
set -g KUBE_PS1_SYMBOL_COLOR ""
set -l custom_prompt (kube_ps1)
assert_eq "$custom_prompt" "(🚀|active-context:active-ns)"

# Empty string restores default symbol
set -g KUBE_PS1_SYMBOL_CUSTOM ""
set -l restored_prompt (kube_ps1)
assert_eq "$restored_prompt" "(☸|active-context:active-ns)"
