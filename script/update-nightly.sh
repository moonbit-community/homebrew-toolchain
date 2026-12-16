#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
formula="$root/Formula/moonbit-nightly.rb"
work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT
base=https://cli.moonbitlang.com
mac=moonbit-darwin-aarch64.tar.gz
linux=moonbit-linux-x86_64.tar.gz

fetch() {
  curl --retry 3 --max-time 600 -fsSL "$base/$1" -o "$work/$2"
}
sha() {
  shasum -a 256 "$work/$1" | awk '{print $1}'
}

# Discover the build on Apple Silicon, then pin all three assets to that build.
fetch "binaries/nightly/$mac" channel
tar -xzf "$work/channel" -C "$work"
chmod +x "$work/bin/moonc"
raw=$("$work/bin/moonc" -v)
version=${raw%% *}
version=${version#v}
[[ $version =~ ^[0-9][a-zA-Z0-9.+-]*-nightly$ ]] || { echo "Unexpected nightly version: $raw" >&2; exit 1; }
encoded=${version//+/%2B}
fetch "binaries/$encoded/$mac" mac
fetch "binaries/$encoded/$linux" linux
fetch "cores/core-$encoded.tar.gz" core
cmp "$work/channel" "$work/mac"
for asset in mac linux core; do tar -tzf "$work/$asset" >/dev/null; done

# Only replace release metadata. Keep the install and test logic in the formula.
sed -E -e "s|^  version .*|  version \"$version\"|" \
  -e "s|/binaries/[^/]+/|/binaries/$encoded/|g" \
  -e "s|/cores/core-.*\.tar\.gz|/cores/core-$encoded.tar.gz|" \
  -e "/moonbit-darwin-aarch64/ { n; s/[0-9a-f]{64}/$(sha mac)/; }" \
  -e "/moonbit-linux-x86_64/ { n; s/[0-9a-f]{64}/$(sha linux)/; }" \
  -e "/cores\/core-/ { n; s/[0-9a-f]{64}/$(sha core)/; }" \
  "$formula" > "$work/next.rb"
ruby -c "$work/next.rb"
for asset in mac linux core; do grep -Fq "sha256 \"$(sha "$asset")\"" "$work/next.rb"; done
cp "$work/next.rb" "$formula"
printf 'Checked moonbit-nightly %s\n' "$version"
