# Extra Zig dependencies not covered by ghostty/deps/packages.nix.
# When updating a dep: change the url, update the zig hash from
# runtime/build.zig.zon, and run `nix-prefetch-url <url>` piped through
# `nix hash to-sri --type sha256` to get the new nix hash.
{
  lib,
  fetchurl,
  runCommand,
  zig_0_17,
  name ? "zig-extra-packages",
}: let
  packages = {
    "N-V-__8AAL40TADEbrysYHBl-UIZO4KiG4chP8pLDVDINGH4" = fetchurl {
      url = "https://github.com/glfw/glfw/archive/refs/tags/3.4.tar.gz";
      hash = "sha256-wDjTQgAjTQcfrpNFvEVeSo8vVEq2AVB2XXcE4I89rAE=";
    };
  };
in
  runCommand name
  {
    nativeBuildInputs = [zig_0_17];
  }
  ''
    mkdir "$out"

    export ZIG_GLOBAL_CACHE_DIR="$TMPDIR/cache"
    mkdir -p "$ZIG_GLOBAL_CACHE_DIR"

    unpack() {
      local work="$TMPDIR/work/$1"
      mkdir -p "$work"

      local hash
      if ! hash="$(cd "$work" && zig fetch "$2" 2>"$work/log")"; then
        cat "$work/log" >&2
        return 1
      fi
      if [ "$hash" != "$1" ]; then
        echo "$2 is $hash to Zig, not $1" >&2
        return 1
      fi
      tar -xzf "$ZIG_GLOBAL_CACHE_DIR/p/$1.tar.gz" -C "$out"
    }

    ${lib.concatStrings (lib.mapAttrsToList (hash: src: "unpack ${hash} ${src}\n") packages)}
  ''
