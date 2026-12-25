#!/usr/bin/env bats

setup() {
  unset KUBE_PS1_SYMBOL_COLOR
  unset KUBE_PS1_SYMBOL_CUSTOM
  unset KUBE_PS1_SYMBOL_IMG
  unset KUBE_PS1_SYMBOL_USE_IMG
  unset KUBE_PS1_SYMBOL_OC_IMG
  source "${BATS_TEST_DIRNAME}/../kube-ps1.sh" >/dev/null 2>/dev/null
  export _KUBE_PS1_DISABLE_PATH="${BATS_TEST_TMPDIR}/kube_ps1_disable"
  export KUBECONFIG="${BATS_TEST_TMPDIR}/kubeconfig"
  : > "$KUBECONFIG"
}

teardown() {
  unset _KUBE_PS1_DISABLE_PATH
  unset KUBECONFIG
  unset KUBE_PS1_ENABLED
  unset KUBE_PS1_CONTEXT
  unset KUBE_PS1_NAMESPACE
  unset KUBE_PS1_SYMBOL_COLOR
  unset KUBE_PS1_SYMBOL_CUSTOM
  rm -f "${BATS_TEST_TMPDIR}/kube_ps1_disable" "${BATS_TEST_TMPDIR}/kubeconfig"
}
