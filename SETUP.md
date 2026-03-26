# Quick Start Guide

## Prerequisites
- Flutter SDK 3.8+
- Python 3.8+
- Git

## One-Time Setup

### Backend

1. **Navigate to backend folder**:
   ```bash
   cd backend
   ```

2. **Create and activate virtual environment**:
   
   **Windows**:
   ```bash
   python -m venv venv
   venv\Scripts\activate
   ```
   
   **macOS/Linux**:
   ```bash
   python3 -m venv venv
   source venv/bin/activate
   ```

3. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

### Flutter

1. **Get dependencies**:
   ```bash
   flutter pub get
   ```

2. **Update API URL** in `lib/services/api_service.dart`:
   - Change `baseUrl` to your server's IP address

## Running the App

### Terminal 1 - Backend Server

**Windows**:
```bash
cd backend
backend\run_backend.bat
```

**macOS/Linux**:
```bash
cd backend
chmod +x run_backend.sh
./run_backend.sh
```

Server will start at: `http://localhost:8000`
Swagger UI: `http://localhost:8000/docs`

### Terminal 2 - Flutter App

```bash
flutter run
```

## First Test

1. **Create Task**:
   - Tap the + button
   - Fill in title and other fields
   - Save (watch 2-second loading)

2. **Test Blocking**:
   - Create two tasks
   - Make task 2 blocked by task 1
   - Verify task 2 is greyed out

3. **Test Search**:
   - Type in search bar
   - Verify real-time filtering (300ms debounce)

4. **Test Draft**:
   - Start creating a task
   - Navigate back
   - Reopen creation screen
   - Verify data is still there

## Troubleshooting

### Backend error: "Address already in use"
- Change port in `main.py`: `uvicorn.run(app, host="0.0.0.0", port=8001)`
- Update Flutter API URL accordingly

### Flutter connection error
- Verify backend is running
- Check API URL matches your server IP (not localhost)
- Check firewall allows port 8000

### Database error
- Delete `backend/tasks.db` and restart backend
- This will create a fresh database

## Project Structure

```
task_tracket/
├── lib/                    # Flutter app code
├── backend/               # FastAPI backend
├── pubspec.yaml          # Flutter dependencies
├── README.md             # Full documentation
└── SETUP.md              # This file
```

## Key Features Implemented

✅ CRUD operations
✅ Draft persistence
✅ Search with debouncing (300ms)
✅ Status filtering
✅ Blocked task indicators
✅ 2-second backend delay
✅ No UI freezing during save
✅ Visual distinction for blocked tasks

Enjoy! 🚀
