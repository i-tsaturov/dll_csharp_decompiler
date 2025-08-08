# DLL Decompiler Script

This repository contains a Bash script (`decompile_dlls.sh`) for decompiling .NET DLL files recursively from a specified input folder, preserving the folder structure and namespaces in the output. It uses `ilspycmd` (from ILSpy) for decompilation and automatically creates a single .NET project (csproj) that includes all decompiled .cs files, ready to open in Visual Studio Code (VS Code).

## Features
- Recursively finds and decompiles all .dll files in the input folder and subfolders.
- Preserves the original folder structure and namespaces (e.g., classes in `MyApp.Models` are saved in `MyApp/Models/Class1.cs`).
- Skips already decompiled DLLs to avoid redundant work.
- Handles errors (e.g., skips non-.NET or native DLLs like `Microsoft.Data.SqlClient.SNI.dll`).
- Creates a `DecompiledProject.csproj` file including all .cs files.
- Automatically opens the output folder in VS Code (if `code` command is available).
- Logs errors to `decompile_errors.log` in the output folder.

## Requirements
- macOS (tested on macOS, but adaptable to other Unix-like systems).
- Homebrew (for installation).
- .NET SDK (installed via Homebrew).
- ilspycmd (installed as a global .NET tool).
- Visual Studio Code with the C# extension (for working with the decompiled project).

## Installation
1. Clone the repository:
   ```
   git clone https://github.com/i-tsaturov/dll_csharp_decompiler.git
   cd dll_csharp_decompiler
   ```

2. Run the setup script to install dependencies:
   ```
   chmod +x setup.sh
   ./setup.sh
   ```

   This will:
   - Install Homebrew (if not present).
   - Install .NET SDK.
   - Install ilspycmd.
   - Add .NET tools to PATH.

3. Install VS Code C# extension:
   - Open VS Code.
   - Go to Extensions (Cmd + Shift + X).
   - Search and install "C# for Visual Studio Code (powered by OmniSharp)".

4. Add `code` to PATH in VS Code (for automatic opening):
   - In VS Code: Cmd + Shift + P → "Shell Command: Install 'code' command in PATH".

## Usage
1. Make the script executable:
   ```
   chmod +x decompile_dlls.sh
   ```

2. Run the script with input and output folders as arguments:
   ```
   ./decompile_dlls.sh <input_folder> <output_folder>
   ```
   - `<input_folder>`: Path to the folder containing DLLs (e.g., `/folder/to/decompile`).
   - `<output_folder>`: Path where decompiled files and project will be saved (e.g., `/output/folder`).

   Example:
   ```
   ./decompile_dlls.sh /folder/to/decompile /output/folder
   ```

3. After running:
   - Decompiled .cs files will be in `<output_folder>` with preserved structure.
   - A `DecompiledProject.csproj` file will be created in `<output_folder>`.
   - The folder will open in VS Code automatically (if configured).
   - Check `decompile_errors.log` for any issues.

## How It Works
- **Decompilation**: Uses `ilspycmd -p` to export DLLs to C# code, preserving namespaces as folder structure.
- **Structure Preservation**: For a DLL in `<input_folder>/subfolder/MyDll.dll` with namespace `MyApp.Models`, files are saved in `<output_folder>/subfolder/MyDll/MyApp/Models/Class1.cs`.
- **Project Creation**: Generates a .NET 8.0 csproj file including all .cs files via `<Compile Include="**/*.cs" />`.
- **Skipping**: Checks for existing .cs files in the target directory to avoid re-decompilation.
- **Error Handling**: Non-.NET DLLs are skipped with warnings; errors logged.

## Notes
- This script is designed for .NET assemblies only. Native DLLs (e.g., those without managed metadata) will be skipped.
- Customize the TargetFramework in the csproj if needed (default: net8.0).
- For large projects, ensure sufficient disk space and time for decompilation.
- To exclude specific folders (e.g., native runtimes), modify the `find` command in the script.

## License
MIT License. Feel free to use and modify.