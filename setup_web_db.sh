#!/bin/bash
# Setup script for sqflite_common_ffi_web
# This script generates the required worker files for web database support

echo "Setting up sqflite_common_ffi_web..."
echo "Running: dart run sqflite_common_ffi_web:setup"

dart run sqflite_common_ffi_web:setup

if [ $? -eq 0 ]; then
    echo "✓ Setup completed successfully!"
    echo "The following files should now be in your web/ directory:"
    echo "  - sqflite_sw.js"
    echo "  - sqlite3.wasm"
else
    echo "✗ Setup failed. Trying alternative command..."
    flutter pub run sqflite_common_ffi_web:setup
fi

