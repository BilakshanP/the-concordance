[private]
default:
    @just --list --unsorted

# ─── Diagrams ────────────────────────────────────────────────────────────────

diagrams_src  := "diagrams"
diagrams_out  := "diagrams/rendered"
mermaid_theme := "dark"
mermaid_bg    := "transparent"

# Render all .mmd diagrams to SVG (mirrors source directory structure)
[group('diagrams')]
render:
    #!/usr/bin/env bash
    set -euo pipefail
    find "{{ diagrams_src }}" -name '*.mmd' | while IFS= read -r src; do
        rel="${src#{{ diagrams_src }}/}"
        name="${rel%.mmd}"
        out="{{ diagrams_out }}/${name}.svg"
        mkdir -p "$(dirname "$out")"
        echo "rendering $name …"
        npx -y @mermaid-js/mermaid-cli \
            -i "$src" \
            -o "$out" \
            -t "{{ mermaid_theme }}" \
            -b "{{ mermaid_bg }}" \
            --quiet
    done
    echo "done — rendered to {{ diagrams_out }}/"

# Render all .mmd diagrams to PNG (mirrors source directory structure)
[group('diagrams')]
render-png:
    #!/usr/bin/env bash
    set -euo pipefail
    find "{{ diagrams_src }}" -name '*.mmd' | while IFS= read -r src; do
        rel="${src#{{ diagrams_src }}/}"
        name="${rel%.mmd}"
        out="{{ diagrams_out }}/${name}.png"
        mkdir -p "$(dirname "$out")"
        echo "rendering $name …"
        npx -y @mermaid-js/mermaid-cli \
            -i "$src" \
            -o "$out" \
            -t "{{ mermaid_theme }}" \
            -b "{{ mermaid_bg }}" \
            -s 3 \
            --quiet
    done
    echo "done — rendered to {{ diagrams_out }}/"

# Render a single diagram: `just render-one cosmology` or `just render-one sub/name`
[group('diagrams')]
render-one name:
    #!/usr/bin/env bash
    set -euo pipefail
    src="{{ diagrams_src }}/{{ name }}.mmd"
    out="{{ diagrams_out }}/{{ name }}.svg"
    mkdir -p "$(dirname "$out")"
    echo "rendering {{ name }} …"
    npx -y @mermaid-js/mermaid-cli \
        -i "$src" \
        -o "$out" \
        -t "{{ mermaid_theme }}" \
        -b "{{ mermaid_bg }}" \
        --quiet
    echo "done — $out"

# Remove all rendered diagrams
[group('diagrams')]
clean:
    rm -rf "{{ diagrams_out }}"
    @echo "cleaned {{ diagrams_out }}/"

# ─── Docs ─────────────────────────────────────────────────────────────────────

# Build the docs site (output in site/)
[group('docs')]
docs-build:
    #!/usr/bin/env bash
    set -euo pipefail
    rm -rf docs
    just _sync-docs
    NO_MKDOCS_2_WARNING=1 uv run mkdocs build
    rm -rf docs
    echo "done — site built in site/"

# Serve the docs locally with live reload
[group('docs')]
docs-serve:
    #!/usr/bin/env bash
    set -euo pipefail
    rm -rf docs
    just _sync-docs
    echo "serving at http://127.0.0.1:8000"
    NO_MKDOCS_2_WARNING=1 uv run mkdocs serve

# Serve docs with file watching (auto-syncs source changes)
[group('docs')]
docs-dev:
    #!/usr/bin/env bash
    set -euo pipefail
    rm -rf docs
    just _sync-docs
    echo "serving at http://127.0.0.1:8000 (watching for changes)"
    # watchexec syncs source files into docs/ on change
    # mkdocs serve picks up the change and live reloads
    watchexec \
        --watch cosmology --watch entities --watch structures --watch lore \
        --watch diagrams/rendered --watch diagrams/README.md \
        --watch README.md --watch GLOSSARY.md --watch PRINCIPLES.md --watch CONTRIBUTING.md \
        --exts md,svg \
        --on-busy-update restart \
        -- just _sync-docs &
    NO_MKDOCS_2_WARNING=1 uv run mkdocs serve
    kill %1 2>/dev/null || true

# Copy source files into the docs/ staging folder
[private]
_sync-docs:
    #!/usr/bin/env bash
    mkdir -p docs/cosmology docs/entities docs/structures docs/diagrams/rendered docs/lore docs/narratives
    for f in README.md GLOSSARY.md PRINCIPLES.md CONTRIBUTING.md; do
        [ -f "$f" ] && cp "$f" "docs/$f"
    done
    cp cosmology/*.md docs/cosmology/
    cp entities/*.md docs/entities/
    cp structures/*.md docs/structures/
    cp diagrams/README.md docs/diagrams/
    cp diagrams/rendered/*.svg docs/diagrams/rendered/
    cp lore/*.md docs/lore/
    [ -d narratives ] && cp narratives/*.md docs/narratives/

# ─── Utilities ───────────────────────────────────────────────────────────────

# List all pages with broken internal links
[group('util')]
check-links:
    #!/usr/bin/env bash
    errors=0
    for file in $(find . -name '*.md' -not -path './.git/*' -not -name '.temp-*' -not -path './.temp-*'); do
        dir="$(dirname "$file")"
        for link in $(grep -oE '\]\([^)]+\)' "$file" 2>/dev/null \
                        | sed 's/^\](//' | sed 's/)$//' | sed 's/^(//' \
                        | grep -v '^https\{0,1\}://' || true); do
            target="${link%%#*}"
            [ -z "$target" ] && continue
            resolved="$dir/$target"
            if [ ! -f "$resolved" ] && [ ! -d "$resolved" ]; then
                echo "BROKEN: $file -> $link"
                errors=$((errors + 1))
            fi
        done
    done
    if [ "$errors" -eq 0 ]; then
        echo "all links ok"
    else
        echo "$errors broken link(s) found"
        exit 1
    fi

# Flag non-ASCII characters not in .unicode-allowlist
[group('util')]
check-unicode:
    #!/usr/bin/env perl
    use strict;
    use warnings;
    use utf8;
    use open qw(:std :utf8);
    use File::Find;

    my $allowlist = ".unicode-allowlist";
    die "error: $allowlist not found\n" unless -f $allowlist;

    # Read allowed codepoints
    my %allowed;
    open my $fh, '<', $allowlist or die "cannot open $allowlist: $!\n";
    while (<$fh>) {
        if (/^(U\+[0-9A-Fa-f]+)/) {
            $allowed{uc $1} = 1;
        }
    }
    close $fh;

    # Scan files
    my @files;
    find(sub {
        return unless -f;
        return if $File::Find::name =~ m{/\.git/};
        return if $File::Find::name =~ m{/\.temp-};
        return if $File::Find::name =~ m{/diagrams/rendered/};
        return if $File::Find::name =~ m{/\.venv/};
        return if $File::Find::name =~ m{/site/};
        return unless /\.(md|mmd|yml)$/ || $_ eq 'justfile' || $_ eq '.gitignore';
        push @files, $File::Find::name;
    }, '.');

    my $errors = 0;
    for my $file (sort @files) {
        open my $in, '<', $file or next;
        while (<$in>) {
            while (/([^\x00-\x7F])/g) {
                my $cp = sprintf("U+%04X", ord($1));
                unless ($allowed{$cp}) {
                    chomp;
                    printf "  %s:%d: %s  [%s]\n", $file, $., $_, $cp;
                    $errors++;
                }
            }
        }
        close $in;
    }

    if ($errors == 0) {
        print "all unicode ok\n";
    } else {
        print "$errors disallowed character(s) found\n";
        print "add to $allowlist if intentional\n";
        exit 1;
    }

# List all non-ASCII characters with file and line (informational)
[group('util')]
check-non-ascii:
    #!/usr/bin/env bash
    errors=0
    while IFS= read -r file; do
        hits=$(perl -nle 'print "  $ARGV:$.: $_" if /[^\x00-\x7F]/' "$file")
        if [ -n "$hits" ]; then
            echo "$hits"
            errors=$((errors + $(echo "$hits" | wc -l)))
        fi
    done < <(find . -not -path './.git/*' -not -name '.temp-*' -not -path './diagrams/rendered/*' \
        \( -name '*.md' -o -name '*.mmd' -o -name '*.yml' -o -name 'justfile' -o -name '.gitignore' \))
    if [ "$errors" -eq 0 ]; then
        echo "no non-ASCII characters found"
    else
        echo "$errors line(s) with non-ASCII characters"
    fi
