# just manual: https://github.com/casey/just

_list:
    @just --justfile {{justfile()}} --list

# Update vendored KaTeX assets to VERSION (e.g., 0.18.0)
[group('maintenance')]
update-katex VERSION:
    #!/usr/bin/env bash
    set -euo pipefail
    version="{{VERSION}}"
    version="${version#v}"
    static="{{justfile_directory()}}/static"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    curl -sSLf "https://github.com/KaTeX/KaTeX/releases/download/v${version}/katex.tar.gz" | tar -xz -C "$tmp"
    cp "$tmp/katex/katex.min.js" "$static/js/katex.min.js"
    cp "$tmp/katex/contrib/mathtex-script-type.min.js" "$static/js/mathtex-script-type.min.js"
    cp "$tmp/katex/katex.min.css" "$static/css/katex.min.css"
    rm -rf "$static/css/fonts"
    cp -R "$tmp/katex/fonts" "$static/css/fonts"
    echo "KaTeX updated to v${version}"

# Update vendored justif assets to VERSION (e.g., 0.5.0)
[group('maintenance')]
update-justif VERSION:
    #!/usr/bin/env bash
    set -euo pipefail
    version="{{VERSION}}"
    version="${version#v}"
    static="{{justfile_directory()}}/static"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    curl -sSLf "https://registry.npmjs.org/justif/-/justif-${version}.tgz" | tar -xz -C "$tmp"
    rm -rf "$static/js/justif"
    cp -R "$tmp/package/dist" "$static/js/justif"
    cp "$tmp/package/LICENSE" "$static/js/justif/LICENSE"
    # justif ships readable ESM. Minifying in place roughly halves the two
    # files on the critical path (index.js 155KB to 74KB, its chunk 70KB to
    # 30KB) and rewrites no import specifiers, so the bundler's content-hashed
    # chunk names carry over and caches can keep treating them as immutable.
    # esbuild is pinned so a given justif version always vendors the same
    # bytes. Its source maps describe the unminified sources and esbuild drops
    # the comments pointing at them, leaving them unreachable; delete them.
    find "$static/js/justif" -name '*.js.map' -delete
    find "$static/js/justif" -name '*.js' -print0 \
        | xargs -0 npx --yes esbuild@0.25.8 --minify --allow-overwrite \
            --outbase="$static/js/justif" --outdir="$static/js/justif"
    echo "justif updated to v${version} (minified)"
