#!/bin/bash

# This script installs the necessary components for decompile_dlls.sh on macOS.

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo "Homebrew is not installed. Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    echo "Homebrew is already installed."
fi

# Install .NET SDK via Homebrew
echo "Installing .NET SDK..."
brew install --cask dotnet-sdk

# Check if .NET SDK is installed
if ! command -v dotnet &> /dev/null; then
    echo "Error: .NET SDK installation failed."
    exit 1
fi

# Install ilspycmd as a global .NET tool
echo "Installing ilspycmd..."
dotnet tool install ilspycmd -g

# Check if ilspycmd is installed
if ! command -v ilspycmd &> /dev/null; then
    echo "Error: ilspycmd installation failed. Try running 'dotnet tool update ilspycmd -g' or check PATH."
    exit 1
fi

# Add .NET tools to PATH if not already
if [[ ":$PATH:" != *":$HOME/.dotnet/tools:"* ]]; then
    echo "Adding $HOME/.dotnet/tools to PATH in ~/.zshrc (or ~/.bashrc)..."
    echo 'export PATH="$HOME/.dotnet/tools:$PATH"' >> ~/.zshrc
    source ~/.zshrc
fi

echo "Setup completed. You can now run decompile_dlls.sh."
echo "Note: For VS Code, install the C# extension and add 'code' to PATH via Command Palette (Cmd + Shift + P) -> 'Shell Command: Install 'code' command in PATH'."