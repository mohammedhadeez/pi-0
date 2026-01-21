#!/bin/bash
# Setup script for pi-0 PyRevit extension repo

# Commit initial changes
git add .
git commit -m "Initial setup: Custom PyRevit extension structure and README"

# Create sample branches
git checkout -b samples-antigravity
echo "# Samples using Antigravity" > samples/README.md
git add samples/README.md
git commit -m "Add samples branch for Antigravity"

git checkout -b samples-jules
echo "# Samples using Jules" > samples/README.md
git add samples/README.md
git commit -m "Add samples branch for Jules"

git checkout -b samples-gemini
echo "# Samples using Gemini" > samples/README.md
git add samples/README.md
git commit -m "Add samples branch for Gemini"

git checkout -b samples-claude
echo "# Samples using Claude" > samples/README.md
git add samples/README.md
git commit -m "Add samples branch for Claude"

git checkout -b samples-ollama
echo "# Samples using Ollama" > samples/README.md
git add samples/README.md
git commit -m "Add samples branch for Ollama"

git checkout -b references
echo "# References and documentation" > references/README.md
git add references/README.md
git commit -m "Add references branch"

# Back to main
git checkout main