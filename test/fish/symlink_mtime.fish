#!/usr/bin/env fish

set -l tmpdir (mktemp -d)
touch -t 200001010000 "$tmpdir/target"
ln -s "$tmpdir/target" "$tmpdir/link"

source "$argv[1]" >/dev/null 2>&1

if not _kube_ps1_file_newer_than "$tmpdir/link" 1000000000
    printf 'expected symlink mtime change to be detected\n' >&2
    rm -rf "$tmpdir"
    exit 1
end

rm -rf "$tmpdir"
