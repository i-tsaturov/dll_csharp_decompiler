#!/bin/bash


ILSPYCMD="ilspycmd" #(installed as a global tool)
PROJECT_NAME="DecompiledProject" # Project name for csproj

if [ $# -ne 2 ]; then
    echo "Usage: $0 <input_folder> <output_folder>"
    echo "Example: ./decompile_dlls.sh /folder/to/decompile /output/folder"
    exit 1
fi

INPUT_FOLDER="$1"
OUTPUT_FOLDER="$2"
LOG_FILE="$OUTPUT_FOLDER/decompile_errors.log" # Error log file
# Path to csproj file
CSPROJ_FILE="$OUTPUT_FOLDER/$PROJECT_NAME.csproj"

if ! command -v "$ILSPYCMD" &> /dev/null; then
    echo "Error: ilspycmd is not installed or not found. Make sure it's installed via 'dotnet tool install ilspycmd -g'"
    exit 1
fi

if ! command -v "code" &> /dev/null; then
    echo "Warning: 'code' command not found. Ensure VS Code is installed and added to PATH."
    echo "After running the script, open $OUTPUT_FOLDER manually in VS Code."
fi

if [ ! -d "$INPUT_FOLDER" ]; then
    echo "Error: Input folder $INPUT_FOLDER does not exist"
    exit 1
fi

mkdir -p "$OUTPUT_FOLDER"
: > "$LOG_FILE"


count=0 # Counter for processed DLLs
skipped=0 # Counter for skipped DLLs

find "$INPUT_FOLDER" -type f -name "*.dll" | while read -r dll; do
    # Extract filename without extension
    dll_name=$(basename "$dll" .dll)
    
    rel_path="${dll#"$INPUT_FOLDER/"}"
    rel_dir=$(dirname "$rel_path")
    
    target_dir="$OUTPUT_FOLDER/$rel_dir/$dll_name"
    mkdir -p "$target_dir"

    if [ -d "$target_dir" ] && [ -n "$(find "$target_dir" -maxdepth 5 -name "*.cs" 2>/dev/null)" ]; then
        echo "Already decompiled: $dll (skipping)"
        ((skipped++))
        continue
    fi
    
    echo "Decompiling $dll..."
    
    temp_output="$OUTPUT_FOLDER/temp_$(basename "$dll")"  # Temporary folder for decompilation
    
    $ILSPYCMD "$dll" -p -o "$temp_output" 2>> "$LOG_FILE"
    
    # Check if temporary folder was created and contains .cs files
    if [ -d "$temp_output" ] && [ -n "$(find "$temp_output" -type f -name "*.cs")" ]; then
        # Copy all .cs files to target folder, preserving namespace structure
        find "$temp_output" -type f -name "*.cs" | while read -r cs_file; do
            # Calculate relative path of .cs file from temp_output
            cs_rel_path="${cs_file#"$temp_output/"}"
            # Form target path preserving structure
            target_file="$target_dir/$cs_rel_path"
            target_file_dir=$(dirname "$target_file")
            mkdir -p "$target_file_dir"
            mv "$cs_file" "$target_file" 2>/dev/null
        done
        
        rm -rf "$temp_output"
        ((count++))
    else
        echo "Warning: Failed to decompile $dll (possibly not a .NET assembly or error. Check log: $LOG_FILE)"
    fi
done

if [ $count -gt 0 ]; then
    echo "Creating $PROJECT_NAME.csproj for all .cs files..."
    
    cat > "$CSPROJ_FILE" << EOL
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="**/*.cs" />
  </ItemGroup>
</Project>
EOL
    
    echo "csproj file created: $CSPROJ_FILE"
else
    echo "Warning: No decompiled .cs files, csproj not created."
fi

if command -v "code" &> /dev/null && [ -f "$CSPROJ_FILE" ]; then
    echo "Opening project in VS Code..."
    code "$OUTPUT_FOLDER"
else
    echo "Project is in $OUTPUT_FOLDER. Open it in VS Code manually (File -> Open Folder)."
fi

echo "Decompilation completed. Processed $count DLLs (skipped $skipped already decompiled). All .cs files saved in $OUTPUT_FOLDER preserving folder and namespace structure."
if [ -f "$CSPROJ_FILE" ]; then
    echo "Project ready for VS Code: $CSPROJ_FILE"
fi