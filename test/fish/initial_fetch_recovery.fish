#!/usr/bin/env fish

function assert_eq
    if test "$argv[1]" != "$argv[2]"
        printf 'expected [%s], got [%s]\n' "$argv[2]" "$argv[1]" >&2
        exit 1
    end
end

set -gx KUBE_PS1_BINARY mock_kubectl
set -gx KUBE_PS1_SYMBOL_ENABLE false
set -gx KUBE_PS1_PREFIX ""
set -gx KUBE_PS1_SUFFIX ""
set -gx KUBE_PS1_SEPARATOR ""
set -gx KUBE_PS1_CTX_COLOR ""
set -gx KUBE_PS1_NS_COLOR ""

source "$argv[1]" >/dev/null 2>&1

set -l initial (kube_ps1)
assert_eq "$initial" "active-context:active-ns"

set -g KUBE_PS1_BINARY does-not-exist
set -l missing (kube_ps1)
assert_eq "$missing" "BINARY-N/A:N/A"

set -g KUBE_PS1_BINARY mock_kubectl
set -l restored (kube_ps1)
assert_eq "$restored" "active-context:active-ns"
