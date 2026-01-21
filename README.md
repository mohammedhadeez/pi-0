# pi-0: Custom PyRevit Extension for BIM Workflow Optimization

This repository hosts a curated, custom PyRevit extension tailored for efficient Revit/BIM daily workflows. The main branch contains the final, production-ready extension, optimized for speed, reliability, and minimal overlap with existing tools.

## Overview
- **Purpose**: Declutter and consolidate the best push buttons and tools from multiple installed PyRevit extensions into a single, streamlined extension.
- **Focus**: Efficiency (faster execution), bug-free performance, and diverse methods (e.g., optimized API calls, reduced transactions).
- **Structure**:
  - `main` branch: Final custom extension bundle.
  - Sample branches (e.g., `samples-antigravity`, `samples-jules`): Prototypes, code snippets, and experiments segregated by AI tools used for development.
  - `references` branch: Documentation, original extension sources, benchmarks, and notes.

## Current Tools in Custom Extension
- **Selection Tools Panel**:
  - Select All Walls: Efficiently selects all walls in the view.
  - Select Similar: Selects elements similar to the selected one.
- **Annotation Tools Panel**:
  - Tag Untagged: Automatically tags untagged elements (e.g., walls).

More tools can be added by copying and optimizing from your existing extensions.

## Setup
The repository is initialized with the main branch containing the custom extension. Sample folders simulate branches for segregation:
- `samples/antigravity/`: For Antigravity-assisted work.
- `samples/jules/`: For Jules-assisted work.
- `samples/gemini/`: For Gemini-assisted work.
- `samples/claude/`: For Claude-assisted work.
- `samples/ollama/`: For Ollama-assisted work.
- `references/`: For docs and benchmarks.

To create actual Git branches, run:
```bash
git checkout -b samples-antigravity
# Repeat for others
```

A benchmark script is provided in `references/` for testing tool performance.

## Development Workflow
- Use sample branches for experimentation and AI-assisted coding.
- Merge tested changes to `main` via pull requests.
- Benchmark tools using included scripts for speed and reliability.

## Automation Workflow
To automate button creation from LLM-generated scripts:
1. Place .py scripts in `Dumb_Scripts/` (any naming).
2. Run `pi-0.sh` (Linux/Mac) or `pi-0.ps1` (Windows with PowerShell).
3. The script analyzes, categorizes, creates directories/files, and archives processed scripts.

- **Categorization**: Based on keywords (e.g., "select" -> Selection).
- **Directories**: Created under `CustomBIMTools.extension/bundles/`.
- **Files**: bundle.yaml edited/created; scripts copied; backups made.
- **Archiving**: Scripts moved to `archive/` with "name_timestamp" format.

## Contributing
This is a personal project, but feel free to fork and adapt.

## License
Check individual components for licensing; aim for open-source compatibility.
