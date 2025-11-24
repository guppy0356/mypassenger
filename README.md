# Rails API Performance Test Environment

Rails API application using Passenger Docker (Ruby 3.4) and PostgreSQL.

## Tech Stack

- **Language:** Ruby 3.4
- **Framework:** Rails 8.1 (API Mode)
- **Docker Image:** phusion/passenger-ruby34:latest
- **Database:** PostgreSQL 16
- **Web Server:** Nginx + Passenger

## Prerequisites

- Docker
- Docker Compose

## Project Structure

```
.
├── Dockerfile              # Passenger-based container definition
├── webapp.conf            # Nginx configuration for Passenger
├── docker-compose.yml     # Docker Compose setup (app + db)
├── simple_test.rb         # API verification script
├── app/
│   ├── controllers/
│   │   └── books_controller.rb
│   └── models/
│       └── book.rb
├── config/
│   ├── database.yml       # PostgreSQL configuration
│   └── environments/
│       └── production.rb
└── db/
    └── migrate/
        └── *_create_books.rb
```

## Getting Started

### 1. Build and Start Services

```bash
docker compose build
docker compose up
```

The application will be available at `http://localhost:3000`.

### 2. Database Setup

The database is automatically created and migrated on startup via the `docker-compose.yml` command configuration.

## API Endpoints

### Books Resource

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /books | List all books |
| GET | /books/:id | Get a specific book |
| POST | /books | Create a new book |
| PATCH | /books/:id | Update a book |
| DELETE | /books/:id | Delete a book |

### Book Model

| Field | Type | Constraints |
|-------|------|-------------|
| title | string | not null |
| author | string | not null |
| price | integer | not null |

### Example Request

**Create a book:**

```bash
curl -X POST http://localhost:3000/books \
  -H "Content-Type: application/json" \
  -d '{
    "book": {
      "title": "The Ruby Programming Language",
      "author": "Yukihiro Matsumoto",
      "price": 3500
    }
  }'
```

**Get all books:**

```bash
curl http://localhost:3000/books
```

**Delete a book:**

```bash
curl -X DELETE http://localhost:3000/books/1
```

## Testing

Run the simple verification script to test the API:

```bash
# Make sure the application is running first
docker compose up -d

# Run the test script
ruby simple_test.rb
```

The script will:
1. Create a new book (POST)
2. Fetch all books (GET)
3. Fetch the specific book (GET)
4. Delete the book (DELETE)
5. Verify deletion (GET - expect 404)

## Development

### View Logs

```bash
# All services
docker compose logs -f

# App only
docker compose logs -f app

# Database only
docker compose logs -f db
```

### Stop Services

```bash
docker compose down
```

### Rebuild After Code Changes

```bash
docker compose down
docker compose build
docker compose up
```

### Access Rails Console

```bash
docker compose exec app bundle exec rails console
```

### Run Migrations Manually

```bash
docker compose exec app bundle exec rails db:migrate
```

## Configuration

### Environment Variables

The following environment variables are configured in `docker-compose.yml`:

- `DATABASE_URL`: PostgreSQL connection string
- `RAILS_ENV`: production
- `PASSENGER_APP_ENV`: production
- `RAILS_SERVE_STATIC_FILES`: true
- `RAILS_LOG_TO_STDOUT`: true
- `SECRET_KEY_BASE`: Dummy key for testing (change in real production)

### Nginx + Passenger

The Nginx configuration is in `webapp.conf`:
- Document root: `/home/app/webapp/public`
- Passenger enabled
- Runs as user: `app`
- Ruby path: `/usr/bin/ruby`

## Troubleshooting

### Container won't start

Check logs:
```bash
docker compose logs app
```

### Database connection issues

Ensure the database service is healthy:
```bash
docker compose ps
```

Restart services:
```bash
docker compose restart
```

### Port already in use

If port 3000 is already in use, modify `docker-compose.yml`:
```yaml
ports:
  - "8080:80"  # Change 3000 to 8080
```

## License

This is a test environment for performance testing purposes.
