@echo off
echo Starting Task Manager Backend...
echo.

REM Create virtual environment if it doesn't exist
if not exist venv (
    echo Creating virtual environment...
    python -m venv venv
)

REM Activate virtual environment
call venv\Scripts\activate.bat

REM Install/upgrade dependencies
echo Installing dependencies...
pip install -r requirements.txt

REM Run the server
echo.
echo Backend server starting on http://localhost:8000
echo API Docs available at http://localhost:8000/docs
echo.
python main.py
