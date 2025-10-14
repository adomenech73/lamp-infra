#!/bin/bash

# describe_project.sh - Generate a consolidated text file with all project file contents
# Usage: ./describe_project.sh [directory_path] [output_file]

set -euo pipefail  # Exit on error, undefined vars, pipe failures

# Default values
DEFAULT_DIR="."
DEFAULT_OUTPUT="project_description.txt"

# Function to display usage
usage() {
    echo "Usage: $0 [directory_path] [output_file]"
    echo "  directory_path: Path to the directory to scan (default: current directory)"
    echo "  output_file:    Name of the output text file (default: project_description.txt)"
    echo ""
    echo "Examples:"
    echo "  $0 ./my_project project_overview.txt"
    echo "  $0 /path/to/project"
    echo "  $0"
}

# Function to get absolute path (cross-platform)
get_absolute_path() {
    local path="$1"

    # If it's already an absolute path, return it
    if [[ "$path" == /* ]]; then
        echo "$path"
        return
    fi

    # Handle relative paths
    if [[ "$path" == */* ]]; then
        # Path contains directories, resolve relative to current directory
        echo "$(pwd)/$path"
    else
        # Just a filename, relative to current directory
        echo "$(pwd)/$path"
    fi
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to detect file type and handle appropriately
process_file() {
    local file_path="$1"
    local output_file="$2"

    # Get relative path for cleaner output (remove search directory prefix)
    local relative_path="${file_path#$SEARCH_DIR/}"
    relative_path="${relative_path#/}"  # Remove leading slash if present

    echo "Processing: $relative_path"

    # Add file header with path and name
    {
        echo "################################################################################"
        echo "# FILE: $relative_path"
        echo "################################################################################"
        echo ""
    } >> "$output_file"

    # Try to handle different file types appropriately
    if command_exists file; then
        local file_type
        file_type=$(file -b "$file_path" 2>/dev/null || echo "unknown")

        case "$file_type" in
            *"ASCII text"* | *"UTF-8 Unicode text"* | *"ISO-8859 text"* | *"text"*)
                # Text files - include content
                cat "$file_path" >> "$output_file" 2>/dev/null || echo "# [ERROR READING FILE]" >> "$output_file"
                ;;
            *"empty"*)
                # Empty files
                echo "# [EMPTY FILE]" >> "$output_file"
                ;;
            *"ELF"* | *"executable"* | *"Mach-O"*)
                # Binary executables
                echo "# [BINARY EXECUTABLE - CONTENT OMITTED]" >> "$output_file"
                ;;
            *"PDF"*)
                # PDF files
                echo "# [PDF DOCUMENT - CONTENT OMITTED]" >> "$output_file"
                ;;
            *"image data"* | *"JPEG"* | *"PNG"* | *"GIF"* | *"TIFF"* | *"Web/P"*)
                # Image files
                echo "# [IMAGE FILE - CONTENT OMITTED]" >> "$output_file"
                ;;
            *"compressed data"* | *"archive"* | *"zip"* | *"gzip"*)
                # Compressed files
                echo "# [COMPRESSED ARCHIVE - CONTENT OMITTED]" >> "$output_file"
                ;;
            *)
                # Unknown file type - attempt to read if it looks like text
                if head -c 1024 "$file_path" 2>/dev/null | grep -qI '[[:print:][:space:]]' 2>/dev/null; then
                    cat "$file_path" >> "$output_file" 2>/dev/null || echo "# [ERROR READING FILE]" >> "$output_file"
                else
                    echo "# [BINARY OR UNKNOWN FILE TYPE - CONTENT OMITTED]" >> "$output_file"
                fi
                ;;
        esac
    else
        # Fallback if 'file' command is not available
        if head -c 1024 "$file_path" 2>/dev/null | grep -qI '[[:print:][:space:]]' 2>/dev/null; then
            cat "$file_path" >> "$output_file" 2>/dev/null || echo "# [ERROR READING FILE]" >> "$output_file"
        else
            echo "# [POSSIBLE BINARY FILE - CONTENT OMITTED]" >> "$output_file"
        fi
    fi

    {
        echo ""
        echo ""
    } >> "$output_file"
}

# Function to find and process all files
process_directory() {
    local search_dir="$1"
    local output_file="$2"

    # Find command to use
    local find_cmd="find"
    if command -v gfind >/dev/null 2>&1; then
        find_cmd="gfind"
    fi

    # Get absolute path of search directory
    local abs_search_dir
    abs_search_dir=$(get_absolute_path "$search_dir")

    echo "Scanning directory: $abs_search_dir"

    # First, find all files and store them in an array
    local files=()
    while IFS= read -r -d '' file; do
        files+=("$file")
    done < <("$find_cmd" "$search_dir" -type f -print0 2>/dev/null)

    local total_files=${#files[@]}
    echo "Found $total_files files to process"

    # Now create the output file and process all files
    {
        echo "PROJECT DESCRIPTION"
        echo "Generated on: $(date)"
        echo "Project directory: $abs_search_dir"
        echo "Output file: $(get_absolute_path "$output_file")"
        echo "Total files: $total_files"
        echo "================================================================================"
        echo ""
    } > "$output_file"  # Use > to create/truncate the file

    local processed_files=0
    local skipped_files=0

    # Process each file
    for file in "${files[@]}"; do
        # Skip empty entries
        [[ -z "$file" ]] && continue

        # Skip files that cannot be read
        if [[ ! -r "$file" ]]; then
            echo "Skipping unreadable file: $file"
            skipped_files=$((skipped_files + 1))
            continue
        fi

        process_file "$file" "$output_file"
        processed_files=$((processed_files + 1))

        # Show progress every 10 files
        if [[ $((processed_files % 10)) -eq 0 ]]; then
            echo "Processed $processed_files files..."
        fi
    done

    # Add summary
    {
        echo "================================================================================"
        echo "SUMMARY"
        echo "Total files found: $total_files"
        echo "Files processed: $processed_files"
        echo "Files skipped: $skipped_files"
        echo "Output file: $(get_absolute_path "$output_file")"
        echo "File size: $(du -h "$output_file" 2>/dev/null | cut -f1 || echo "unknown")"
    } >> "$output_file"

    echo "$processed_files"
}

# Main script execution
main() {
    # Parse arguments
    local SEARCH_DIR="${1:-$DEFAULT_DIR}"
    local OUTPUT_FILE="${2:-$DEFAULT_OUTPUT}"

    if [ -f "$OUTPUT_FILE" ]; then rm -f "$OUTPUT_FILE"; fi

    # Validate directory exists
    if [[ ! -d "$SEARCH_DIR" ]]; then
        echo "Error: Directory '$SEARCH_DIR' does not exist or is not accessible" >&2
        usage
        exit 1
    fi

    # Get absolute path of search directory
    SEARCH_DIR=$(get_absolute_path "$SEARCH_DIR")

    # Handle output file path
    if [[ "$OUTPUT_FILE" == /* ]]; then
        # Absolute path provided
        OUTPUT_FILE="$OUTPUT_FILE"
    else
        # Relative path - make it absolute relative to current directory
        OUTPUT_FILE="$(pwd)/$OUTPUT_FILE"
    fi

    # Create output directory if it doesn't exist
    local output_dir
    output_dir=$(dirname "$OUTPUT_FILE")
    if [[ ! -d "$output_dir" ]]; then
        mkdir -p "$output_dir"
        echo "Created output directory: $output_dir"
    fi

    echo "Starting project description generation..."
    echo "Search directory: $SEARCH_DIR"
    echo "Output file: $OUTPUT_FILE"
    echo "----------------------------------------"

    # Process the directory and capture the number of processed files
    local processed_files
    processed_files=$(process_directory "$SEARCH_DIR" "$OUTPUT_FILE")

    echo "----------------------------------------"
    echo "Processing complete!"
    echo "Output saved to: $OUTPUT_FILE"
    echo "Total files processed: $processed_files"
    echo "File size: $(du -h "$OUTPUT_FILE" 2>/dev/null | cut -f1 || echo "unknown")"
}

# Handle help option
if [[ "$#" -gt 0 ]] && { [[ "$1" == "-h" ]] || [[ "$1" == "--help" ]]; }; then
    usage
    exit 0
fi

# Run main function
main "$@"
