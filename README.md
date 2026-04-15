# Task Manager API Backend

Production-grade Rails API backend for the Task Manager React SPA.

## Tech Stack

- **Ruby** 3.4.7
- **Rails** 8.1.3 (API-only mode)
- **PostgreSQL** 18.x
- **RSpec** for testing (46 specs)

## Architecture Overview

```
app/
├── controllers/
│   ├── application_controller.rb       # Base controller with ErrorHandler
│   ├── concerns/
│   │   └── error_handler.rb            # Consistent JSON error responses
│   └── api/v1/
│       ├── tasks_controller.rb         # CRUD for tasks
│       ├── stats_controller.rb         # Aggregate statistics
│       └── quotes_controller.rb        # Proxied motivational quotes
├── models/
│   └── task.rb                         # UUID PK, validations, scopes, normalization
├── serializers/
│   └── task_serializer.rb              # JSON response shaping
└── services/
    └── quote_fetcher.rb                # External API call with caching

lib/middleware/
└── request_logger.rb                   # Structured request logging

spec/
├── models/task_spec.rb                 # 16 unit tests (validations, scopes, normalization)
├── requests/api/v1/
│   ├── tasks_spec.rb                   # 18 integration tests (CRUD, errors, pagination)
│   ├── stats_spec.rb                   # 7 integration tests (counts, rates, recent)
│   └── quotes_spec.rb                  # 5 integration tests (cache, upstream failures)
└── factories/tasks.rb                  # FactoryBot factory
```

## Setup

```bash
# 1. Install dependencies
bundle install

# 2. Create and migrate databases
rails db:create db:migrate

# 3. Start the server (runs on http://localhost:3000)
rails s

# 4. Run tests
bundle exec rspec

# 5. Run tests with documentation format
bundle exec rspec --format documentation
```

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `ALLOWED_ORIGINS` | `http://localhost:5173` | Comma-separated CORS origins |
| `QUOTES_API_URL` | `https://zenquotes.io/api/random` | Upstream quotes API |
| `LOG_LEVEL` | `debug` (dev) / `info` (prod) | Rails log level |

## API Endpoints

### Tasks

#### List tasks
```bash
# All tasks (newest first)
curl http://localhost:3000/api/v1/tasks

# Filtered
curl "http://localhost:3000/api/v1/tasks?filter=active"
curl "http://localhost:3000/api/v1/tasks?filter=completed"

# Paginated
curl "http://localhost:3000/api/v1/tasks?limit=10&offset=0"

# Combined
curl "http://localhost:3000/api/v1/tasks?filter=active&limit=5&offset=0"
```

Response:
```json
{
  "tasks": [
    {
      "id": "a1b2c3d4-...",
      "text": "Buy groceries",
      "completed": false,
      "created_at": "2026-04-07T10:30:00Z",
      "updated_at": "2026-04-07T10:30:00Z"
    }
  ]
}
```

#### Create task
```bash
curl -X POST http://localhost:3000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{"task": {"text": "Buy groceries"}}'
```

Response (201 Created):
```json
{
  "task": {
    "id": "a1b2c3d4-...",
    "text": "Buy groceries",
    "completed": false,
    "created_at": "2026-04-07T10:30:00Z",
    "updated_at": "2026-04-07T10:30:00Z"
  }
}
```

#### Update task
```bash
# Update text
curl -X PATCH http://localhost:3000/api/v1/tasks/TASK_UUID \
  -H "Content-Type: application/json" \
  -d '{"task": {"text": "Buy organic groceries"}}'

# Toggle completed
curl -X PATCH http://localhost:3000/api/v1/tasks/TASK_UUID \
  -H "Content-Type: application/json" \
  -d '{"task": {"completed": true}}'
```

#### Delete task
```bash
curl -X DELETE http://localhost:3000/api/v1/tasks/TASK_UUID
# Returns 204 No Content
```

### Stats

```bash
curl http://localhost:3000/api/v1/stats
```

Response:
```json
{
  "total_count": 10,
  "completed_count": 6,
  "active_count": 4,
  "completion_rate": 60,
  "recent_tasks": [
    { "id": "...", "text": "Latest task", "completed": false, "created_at": "...", "updated_at": "..." }
  ]
}
```

### Quotes

```bash
curl http://localhost:3000/api/v1/quotes/random
```

Response:
```json
[
  {
    "q": "The only way to do great work is to love what you do.",
    "a": "Steve Jobs",
    "h": "<blockquote>...</blockquote>"
  }
]
```

## Error Format

All errors follow a consistent shape:

```json
{
  "error": {
    "code": "validation_error",
    "message": "Validation failed",
    "details": {
      "text": ["can't be blank"]
    }
  }
}
```

| HTTP Status | Error Code | When |
|---|---|---|
| 400 | `bad_request` | Missing required parameters |
| 404 | `not_found` | Task UUID doesn't exist |
| 422 | `validation_error` | Blank text, text > 280 chars |
| 500 | `internal_error` | Unexpected server error (no internals leaked) |
| 503 | `upstream_error` | ZenQuotes API is down/slow |

## Testing

```bash
# Run all 46 specs
bundle exec rspec

# Run only model specs (unit tests — validations, scopes, normalization)
bundle exec rspec spec/models/

# Run only request specs (integration tests — full HTTP cycle)
bundle exec rspec spec/requests/

# Run with verbose output
bundle exec rspec --format documentation
```

### Why model specs AND request specs?

- **Model specs** test business logic in isolation (validations, scopes, callbacks) — they're fast and pinpoint exactly where logic breaks.
- **Request specs** test the full HTTP stack (routing, controller, serialization, error handling) — they verify the API contract the frontend depends on.
# Rails_Demo
