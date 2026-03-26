#!/bin/bash

echo "Starting Task Manager Backend..."
echo ""

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
source venv/bin/activate

# Install/upgrade dependencies
echo "Installing dependencies..."
pip install -r requirements.txt

# Run the server
echo ""
echo "Backend server starting on http://localhost:8000"
echo "API Docs available at http://localhost:8000/docs"
echo ""
python main.py
