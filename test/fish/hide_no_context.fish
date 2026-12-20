#!/usr/bin/env fish

function assert_eq
    if test "$argv[1]" != "$argv[2]"
        printf 'expected [%s], got [%s]\n' "$argv[2]" "$argv[1]" >&2
        exit 1
    end
end

set -gx KUBE_PS1_BINARY mock_kubectl
set -gx KUBE_PS1_CONTEXT_ENABLE false
set -gx KUBE_PS1_HIDE_IF_NOCONTEXT true
set -gx KUBE_PS1_SYMBOL_ENABLE false
set -gx KUBE_PS1_NS_COLOR ""

source "$argv[1]" >/dev/null 2>&1

set -l hidden (kube_ps1)
assert_eq "$hidden" ""

set -gx MOCK_CONTEXT active-context
set -gx MOCK_NS active-ns
set -g _KUBE_PS1_LAST_TIME 0
set -l visible (kube_ps1)
assert_eq "$visible" "(active-ns)"
assert_eq "$_KUBE_PS1_HAS_CONTEXT" "true"
