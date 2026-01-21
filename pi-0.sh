#!/bin/bash
# pi-0.sh - Automation Script for PyRevit Button Creation (Bash version)
# Analyzes .py scripts in Dumb_Scripts, categorizes, creates directories, and archives.

# Define paths
ROOT_PATH="$(dirname "$0")"
DUMB_SCRIPTS_PATH="$ROOT_PATH/Dumb_Scripts"
ARCHIVE_PATH="$ROOT_PATH/archive"
EXTENSION_PATH="$ROOT_PATH/CustomBIMTools.extension/bundles"

# Categorization database (based on PyRevit standards)
declare -A CATEGORIZATION_DB=(
    ["Selection"]="select filter collector element wall floor door window"
    ["Annotation"]="tag text dimension note"
    ["Modeling"]="create model geometry family"
    ["Analysis"]="schedule parameter export report"
    ["Utilities"]="utility tool helper script"
)

# Function to categorize script
get_category() {
    local content="$1"
    for cat in "${!CATEGORIZATION_DB[@]}"; do
        for keyword in ${CATEGORIZATION_DB[$cat]}; do
            if echo "$content" | grep -qi "$keyword"; then
                echo "$cat"
                return
            fi
        done
    done
    echo "Utilities"  # Default
}

# Function to get script name from content
get_script_name() {
    local content="$1"
    local match=$(echo "$content" | grep -oP 'title:\s*"\K[^"]*')
    if [ -n "$match" ]; then
        echo "$match"
    else
        echo "UnnamedTool"
    fi
}

# Function to create bundle.yaml
create_bundle_yaml() {
    local category="$1"
    local tool_name="$2"
    local path="$3"
    local yaml_path="$path/bundle.yaml"
    if [ ! -f "$yaml_path" ]; then
        cat > "$yaml_path" << EOF
title: "$tool_name"
tooltip: "Tool for $category"
author: "mohammedhadeez"
help_url: ""
image: ""
large_image: ""
context: []
min_revit_ver: 2018
max_revit_ver: 2025
EOF
    else
        # Edit existing (update title)
        sed -i "s/title: \".*\"/title: \"$tool_name\"/" "$yaml_path"
    fi
}

# Function to create panel.yaml for category
create_panel_yaml() {
    local category="$1"
    local path="$2"
    local yaml_path="$path/panel.yaml"
    if [ ! -f "$yaml_path" ]; then
        cat > "$yaml_path" << EOF
title: "$category Tools"
tooltip: "Tools for $category"
help_url: ""
image: ""
large_image: ""
context: []
min_revit_ver: 2018
max_revit_ver: 2025
EOF
    fi
}

# Main loop
scripts=$(find "$DUMB_SCRIPTS_PATH" -name "*.py" 2>/dev/null)
if [ -z "$scripts" ]; then
    echo "Dumb_Scripts Folder empty, press any key to exit."
    read -n 1
    exit
fi

for script in $scripts; do
    content=$(cat "$script")
    category=$(get_category "$content")
    tool_name=$(get_script_name "$content")
    timestamp=$(date +"%Y%m%d_%H%M%S")
    archived_name="${tool_name}_${timestamp}.py"

    # Create category bundle if not exists
    bundle_path="$EXTENSION_PATH/${category}.bundle"
    if [ ! -d "$bundle_path" ]; then
        mkdir -p "$bundle_path"
        create_panel_yaml "$category" "$bundle_path"
    fi

    # Create pushbutton folder
    pushbutton_path="$bundle_path/${tool_name}.pushbutton"
    if [ ! -d "$pushbutton_path" ]; then
        mkdir -p "$pushbutton_path"
    fi

    # Backup existing script if any
    existing_script="$pushbutton_path/script.py"
    if [ -f "$existing_script" ]; then
        backup_name="${tool_name}_backup_${timestamp}.py"
        cp "$existing_script" "$ARCHIVE_PATH/$backup_name"
    fi

    # Copy script
    cp "$script" "$existing_script"

    # Create bundle.yaml
    create_bundle_yaml "$category" "$tool_name" "$pushbutton_path"

    # Move to archive
    mv "$script" "$ARCHIVE_PATH/$archived_name"

    echo "Processed $(basename "$script") -> $category : $tool_name"
done

echo "All scripts processed."