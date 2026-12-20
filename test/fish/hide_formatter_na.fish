#!/usr/bin/env fish

function assert_eq
    if test "$argv[1]" != "$argv[2]"
        printf 'expected [%s], got [%s]\n' "$argv[2]" "$argv[1]" >&2
        exit 1
    end
end

function format_context_as_na
    printf N/A
end

set -gx KUBE_PS1_BINARY mock_kubectl
set -gx KUBE_PS1_CLUSTER_FUNCTION format_context_as_na
set -gx KUBE_PS1_HIDE_IF_NOCONTEXT true
set -gx KUBE_PS1_SYMBOL_ENABLE false
set -gx KUBE_PS1_CTX_COLOR ""
set -gx KUBE_PS1_NS_COLOR ""

source "$argv[1]" >/dev/null 2>&1

set -l out (kube_ps1)
assert_eq "$out" "(N/A:active-ns)"
assert_eq "$_KUBE_PS1_HAS_CONTEXT" "true"
