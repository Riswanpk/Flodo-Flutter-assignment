# Architecture & Implementation Details

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Mobile App                       │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  UI Layer                                            │   │
│  │  ├─ HomeScreen (List + Search + Filter)             │   │
│  │  ├─ TaskFormScreen (Create/Edit)                    │   │
│  │  └─ TaskCard (Display)                              │   │
│  ├──────────────────────────────────────────────────────┤   │
│  │  State Management (Provider)                         │   │
│  │  └─ TaskProvider (CRUD + Filter Logic)              │   │
│  ├──────────────────────────────────────────────────────┤   │
│  │  Services Layer                                      │   │
│  │  ├─ ApiService (HTTP Client)                        │   │
│  │  └─ DraftService (LocalStorage)                     │   │
│  ├──────────────────────────────────────────────────────┤   │
│  │  Data Layer                                          │   │
│  │  ├─ Task Model                                      │   │
│  │  └─ SharedPreferences                               │   │
│  └──────────────────────────────────────────────────────┘   │
│                          ↓ HTTP REST                        │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    FastAPI Backend                          │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  API Endpoints (/api/tasks)                          │   │
│  │  ├─ POST (Create) → 2sec delay                       │   │
│  │  ├─ GET (List/Search/Filter)                        │   │
│  │  ├─ GET (Retrieve)                                  │   │
│  │  ├─ PUT (Update) → 2sec delay                       │   │
│  │  └─ DELETE (Remove)                                 │   │
│  ├──────────────────────────────────────────────────────┤   │
│  │  Pydantic Schemas                                    │   │
│  │  ├─ TaskSchema (Input)                              │   │
│  │  └─ TaskResponseSchema (Output)                     │   │
│  ├──────────────────────────────────────────────────────┤   │
│  │  SQLAlchemy Models                                   │   │
│  │  └─ Task (with self-referential FK)                 │   │
│  ├──────────────────────────────────────────────────────┤   │
│  │  Database Layer                                      │   │
│  │  └─ SQLite with SQLAlchemy ORM                       │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                               │
│  CORS: ✓ Enabled for Flutter communication                  │
└─────────────────────────────────────────────────────────────┘
```

## Data Flow

### Creating a Task

```
User Action (Tap Save)
    ↓
TaskFormScreen.saveTask() - Validates input
    ↓
TaskProvider.createTask() - Calls API service
    ↓
ApiService.createTask() - HTTP POST
    ↓
FastAPI: POST /api/tasks - asyncio.sleep(2)
    ↓
SQLAlchemy ORM - Insert into database
    ↓
Response with Task object (id, timestamps, etc.)
    ↓
TaskProvider - Updates local list
    ↓
HomeScreen - Rebuilds with new task
```

### Searching with Debounce

```
User types in search box
    ↓
TextField.onChanged()
    ↓
_searchSubject.add(query) - Add to stream
    ↓
RxDart debounceTime(300ms) - Wait for user to stop
    ↓
Provider.setSearchQuery() - Update search state
    ↓
_applyFilters() - Filter local list in memory
    ↓
HomeScreen - Rebuilds filtered list
```

### Blocked Task Detection

```
Load Tasks from Server
    ↓
TaskProvider.fetchTasks()
    ↓
For each task in list:
    ↓
    provider.isTaskBlocked(task) - Check if:
        - task.blockedById exists
        - blocked task status != "Done"
    ↓
    if (isBlocked) → TaskCard shows greyed overlay + lock icon
    else → TaskCard fully interactive
```

## Database Schema

```sql
CREATE TABLE tasks (
    id INTEGER PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(2000),
    due_date DATETIME NOT NULL,
    status VARCHAR(50),
    blocked_by_id INTEGER FOREIGN KEY REFERENCES tasks(id),
    created_at DATETIME DEFAULT now(),
    updated_at DATETIME DEFAULT now()
);
```

## API Endpoints (OpenAPI/Swagger)

### POST /api/tasks
Create a new task (2-second delay)

**Request**:
```json
{
  "title": "Complete assignment",
  "description": "Build task manager",
  "due_date": "2026-03-30T00:00:00",
  "status": "To-Do",
  "blocked_by_id": null
}
```

**Response** (200):
```json
{
  "id": 1,
  "title": "Complete assignment",
  "description": "Build task manager",
  "due_date": "2026-03-30T00:00:00",
  "status": "To-Do",
  "blocked_by_id": null,
  "created_at": "2026-03-25T00:00:00",
  "updated_at": "2026-03-25T00:00:00"
}
```

### GET /api/tasks
List all tasks with optional filters

**Query Parameters**:
- `search`: Search tasks by title
- `status`: Filter by status (To-Do, In Progress, Done)

**Example**: `/api/tasks?search=assignment&status=Done`

### GET /api/tasks/{id}
Get a single task

### PUT /api/tasks/{id}
Update a task (2-second delay)

### DELETE /api/tasks/{id}
Delete a task

## State Management Flow

### TaskProvider

```dart
class TaskProvider extends ChangeNotifier {
  List<Task> _allTasks;           // All tasks from server
  List<Task> _filteredTasks;      // Filtered for display
  String _searchQuery;
  String _statusFilter;
  bool _isLoading;
  
  // Methods
  fetchTasks()                    // Load from API
  createTask(Task)                // Add new task
  updateTask(id, Task)            // Modify task
  deleteTask(id)                  // Remove task
  setSearchQuery(String)          // Update search
  setStatusFilter(String)         // Update filter
  _applyFilters()                 // Recalculate filtered list
  isTaskBlocked(Task) → bool      // Check if blocked
}
```

## Error Handling

### API Errors
- Network timeouts → Exception caught in service
- 404 responses → Specific error messages
- 500 errors → Logged to console
- All errors shown in SnackBar to user

### Validation
- Title must not be empty (checked before API call)
- Due date cannot be in past (Flutter date picker prevents this)
- Blocked by ID must reference existing task (validated on backend)

## Performance Optimizations

1. **Debounced Search**: 300ms debounce reduces unnecessary rebuilds
2. **Local Filtering**: Filters applied in-memory, no extra API calls
3. **Efficient State Updates**: Only affected widgets rebuild via Provider
4. **SharedPreferences**: Fast local storage for drafts
5. **HTTP Connection Pooling**: Reused HTTP client instance

## Security Considerations

### Current Implementation
- CORS enabled for development
- No authentication required
- No data encryption

### Production Recommendations
- Add JWT authentication
- Restrict CORS to known domains
- Encrypt sensitive data in SharedPreferences
- Use HTTPS for all API calls
- Add rate limiting on backend
- Validate all inputs on backend

## Testing Checklist

### Unit Tests (Could be added)
- Task model serialization/deserialization
- Provider state management
- Filter logic
- Debounce timing

### Integration Tests
- Create task end-to-end
- Update task with blocked task logic
- Search with special characters
- Concurrent operations

### Manual Testing (Completed)
- ✅ Create/Edit/Delete tasks
- ✅ Status filtering
- ✅ Search functionality
- ✅ Draft persistence
- ✅ Blocked task indicators
- ✅ 2-second loading delay
- ✅ No UI freezing
- ✅ Button disable during save

## Deployment Considerations

### Backend Deployment
- Use production ASGI server (Gunicorn + Uvicorn)
- Set up PostgreSQL instead of SQLite
- Configure environment variables
- Set up error logging/monitoring
- Add database backups

### Flutter App
- Build signed APK/release iOS build
- Update API URL to production server
- Add app analytics
- Set up crash reporting
- Enable proguard/code obfuscation

## Future Enhancements

1. **Authentication**: User login with JWT
2. **Cloud Sync**: Sync across devices
3. **Offline Support**: SQLite for offline-first
4. **Notifications**: Push notifications for due dates
5. **Rich UI**: Dark mode, animations, gestures
6. **Recurring**: Auto-generate recurring tasks
7. **Drag-and-Drop**: Reorder tasks visually
8. **Tags**: Categorize tasks
9. **Sharing**: Share tasks with others
10. **Analytics**: Track productivity metrics
