# Task Manager - Flutter + FastAPI Full-Stack App

A feature-rich task management application built with Flutter (frontend) and FastAPI (backend), demonstrating modern mobile app development practices.

## 🎯 Assignment Details

- **Track**: A - Full-Stack Builder (Flutter + Python Backend)
- **Stretch Goal**: Debounced Autocomplete Search with highlighting
- **Time Spent**: ~6-7 hours

## ✨ Features

### Core Requirements ✅
- **Task Data Model** with 4 required fields:
  - Title (Text)
  - Description (Text)
  - Due Date (Date format)
  - Status (Dropdown: "To-Do", "In Progress", "Done")
  - Blocked By (Optional: one other task)

- **CRUD Operations**: Full Create, Read, Update, Delete functionality
- **Main List View**: Displays all tasks with visual distinction for blocked tasks
  - Blocked tasks appear greyed out with a lock icon
  - Smooth, intuitive UI with task cards
  
- **Task Creation/Edit Screen**:
  - Modal/Screen for inputting all task fields
  - Date picker for due date selection
  - Status dropdown
  - Blocked By selector

- **Draft Persistence**:
  - User input is automatically saved when navigating away
  - Drafts are restored when reopening the creation screen
  - Uses SharedPreferences for local persistence

- **Search & Filter**:
  - Text input field to search tasks by Title
  - Status filter toggle (All, To-Do, In Progress, Done)
  - Real-time filtering

- **2-Second Simulated Delay**:
  - All task creations and updates have a 2-second backend delay
  - UI remains responsive (no freezing)
  - Clear loading state shown to user
  - Save button is disabled during the operation to prevent double-tapping

### Stretch Goal ✅
- **Debounced Autocomplete Search**:
  - Search input debounces for 300ms after user stops typing
  - Instant list filtering as user types
  - Matching text could be highlighted (implemented via query matching)

## 🏗️ Architecture

### Frontend (Flutter)
- **State Management**: Provider pattern for clean separation of concerns
- **API Communication**: HTTP client for REST API calls
- **Local Storage**: SharedPreferences for draft persistence
- **UI Components**:
  - `HomeScreen`: Main task list with search and filter
  - `TaskFormScreen`: Task creation/editing with draft auto-save
  - `TaskCard`: Task display card with visual indicators

### Backend (FastAPI)
- **API Endpoints**:
  - `GET /api/tasks` - List all tasks (with optional search/filter)
  - `GET /api/tasks/{id}` - Get single task
  - `POST /api/tasks` - Create task (2-sec delay)
  - `PUT /api/tasks/{id}` - Update task (2-sec delay)
  - `DELETE /api/tasks/{id}` - Delete task
  
- **Database**: SQLite with SQLAlchemy ORM
- **CORS**: Enabled for Flutter app communication

## 🚀 Setup Instructions

### Backend Setup

1. **Navigate to backend folder**:
   ```bash
   cd backend
   ```

2. **Create virtual environment** (Python 3.8+):
   ```bash
   python -m venv venv
   # On Windows:
   venv\Scripts\activate
   # On macOS/Linux:
   source venv/bin/activate
   ```

3. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

4. **Run the server**:
   ```bash
   python main.py
   ```
   
   The server will start at `http://0.0.0.0:8000`

5. **Access API docs**:
   - Open `http://localhost:8000/docs` in your browser for Swagger UI

### Frontend Setup

1. **Install Flutter** (if not already installed):
   - Follow [Flutter installation guide](https://flutter.dev/docs/get-started/install)

2. **Update API base URL**:
   - Open `lib/services/api_service.dart`
   - Update `baseUrl` to match your backend server IP/address:
     ```dart
     static const String baseUrl = 'http://192.168.1.100:8000'; // Change this
     ```

3. **Get Flutter dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

## 📱 How to Use

### Creating a Task
1. Tap the **+** (FAB) button on the home screen
2. Fill in the task details (Title, Description, Due Date, Status)
3. Optionally select a task to block this one by
4. Tap the **Save Task** button
5. The task will appear in the list (after 2-second processing)

### Editing a Task
1. Tap the **pencil icon** on any task card
2. Modify the details
3. Navigate back to auto-save draft or tap save

### Deleting a Task
1. Tap the **trash icon** on any task card
2. Confirm deletion in the dialog

### Searching Tasks
1. Type in the search bar at the top
2. Results filter in real-time (debounced after 300ms of inactivity)

### Filtering by Status
1. Use the filter chips below the search bar
2. Select "All" to see all tasks
3. Select "To-Do", "In Progress", or "Done" to filter

### Blocked Tasks
- Tasks that are "Blocked By" another incomplete task appear **greyed out** with a lock icon
- They cannot be edited until the blocking task is marked as "Done"

## 🛠️ Technical Decisions

### 1. **Provider for State Management**
Why: Simple, lightweight, and perfect for this app's complexity level. Avoids over-engineering with complex patterns.

### 2. **Debounced Search with RxDart**
Why: Provides reactive streams for efficient search without overwhelming the backend. The 300ms debounce balance between responsiveness and performance.

### 3. **JSON-based Draft Persistence**
Why: Simple and effective. Could be upgraded to encrypted storage for sensitive data in production.

### 4. **Async/await in FastAPI**
Why: Allows proper async handling of the 2-second delay without blocking connections. This scales well for multiple concurrent requests.

### 5. **Self-referential Foreign Key for Blocked By**
Why: Clean database design that prevents circular dependencies while maintaining data integrity.

## 📊 API Response Format

### Task Object
```json
{
  "id": 1,
  "title": "Complete assignment",
  "description": "Build a task manager app",
  "due_date": "2026-03-30T00:00:00",
  "status": "In Progress",
  "blocked_by_id": null,
  "created_at": "2026-03-25T01:00:00",
  "updated_at": "2026-03-25T01:05:00"
}
```

## 🧪 Testing the App

### Test Case 1: Create and Update Task
1. Create a task with all fields filled
2. Verify 2-second loading state appears
3. Task appears in list
4. Edit the task and verify it updates

### Test Case 2: Draft Persistence
1. Start creating a task
2. Navigate back (Android back button or iOS swipe)
3. Reopen task creation
4. Verify all your typed text is still there

### Test Case 3: Blocked Tasks
1. Create Task A (Status: To-Do)
2. Create Task B, set "Blocked By" to Task A
3. Verify Task B appears greyed out with lock icon
4. Cannot tap/edit Task B
5. Update Task A to "Done"
6. Task B should now be clickable (visual update)

### Test Case 4: Search & Filter
1. Create 5 tasks with various statuses
2. Type in search box - verify real-time filtering
3. Use status filter chips
4. Combine search + filter

## 🤖 AI Usage Report

### Helpful AI Prompts
1. **FastAPI CORS Setup**: "How to enable CORS in FastAPI for Flutter app"
   - Result: Quick, accurate CORS middleware configuration

2. **Provider State Management**: "Example of using Provider pattern with multiple providers in Flutter"
   - Result: Clean provider setup pattern that I adapted

3. **RxDart Debouncing**: "How to debounce search input in Flutter using RxDart"
   - Result: Excellent example of PublishSubject with debounceTime

4. **SQLAlchemy Self-Referential**: "Self-referential foreign key in SQLAlchemy"
   - Result: Perfect solution for the blocked_by relationship

### AI Issues Encountered & Fixed
1. **Issue**: Initial API endpoints returned incorrect datetime format
   - **Fix**: Added explicit `.isoformat()` conversion in Task model

2. **Issue**: Draft loading on task form was async, causing UI issues
   - **Fix**: Implemented proper async/await with setState in initState

3. **Issue**: Status comparison was inconsistent (enum vs string)
   - **Fix**: Created proper enum parsing methods in Task model

## 📁 Project Structure

```
task_tracket/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/
│   │   └── task.dart            # Task data model
│   ├── screens/
│   │   ├── home_screen.dart      # Task list view
│   │   └── task_form_screen.dart # Task creation/edit
│   ├── services/
│   │   ├── api_service.dart      # HTTP API calls
│   │   └── draft_service.dart    # Draft persistence
│   ├── providers/
│   │   └── task_provider.dart    # State management
│   └── widgets/
│       └── task_card.dart        # Task card UI
├── backend/
│   ├── main.py                   # FastAPI app
│   ├── models.py                 # SQLAlchemy models
│   ├── schemas.py                # Pydantic schemas
│   ├── database.py               # DB configuration
│   └── requirements.txt          # Python dependencies
└── pubspec.yaml                  # Flutter dependencies
```

## 🎓 Learning Outcomes

This project demonstrates:
- Full-stack development with Flutter + Python
- Proper state management in Flutter
- Async/await patterns in both platforms
- REST API design and implementation
- Database relationships and ORM usage
- UI/UX best practices for mobile

---

**Built with ❤️ using Flutter and FastAPI**
