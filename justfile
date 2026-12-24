# Common actions for rigidlab.github.io. Run `just` to list them.

set windows-shell := ["powershell.exe", "-NoLogo", "-NoProfile", "-Command"]

# List available recipes
default:
    @just --list

# Install the locked dependencies
setup:
    uv sync

# Run the local dev server with live reload (drafts included)
serve port="8000":
    uv run mkdocs serve --dev-addr 127.0.0.1:{{port}}

# Build the site, failing on broken links or bad config
build:
    uv run mkdocs build --strict

# Check locked dependencies for known vulnerabilities
audit:
    uv audit --frozen --preview-features audit-command

# Show uncommitted files and commits not yet deployed
pending:
    @echo "Uncommitted (will NOT be deployed):"
    @git status --short
    @echo "Commits to deploy:"
    @git log --oneline origin/main..main

# Build, review, then push main to publish the live site
deploy: build pending _push

[confirm("Push main and publish to the live site? [y/N]")]
_push:
    git push origin main
    @echo "Pushed. Check progress with: just runs"

# Show recent deploy runs on GitHub
runs:
    gh run list --workflow deploy.yml --limit 5
