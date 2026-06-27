# Quickstart: Sports Social Ecosystem

## Local Development

1. Start the backend dependencies with Docker Compose.
2. Run the Python API service inside the backend container or locally against
   the containerized services.
3. Start the Flutter mobile app separately for mobile development.
4. Start the React dashboard separately for the web operator experience.

## Suggested Local Services

- PostgreSQL for transactional data
- MongoDB for flexible profile and social data
- Elasticsearch for search and proximity discovery

## Validation Checklist

- Backend can create accounts and profiles.
- Session creation, join, and review flows work end to end.
- Courts can be registered and booked.
- Search returns nearby sessions and courts.
- Coach workspace and class creation reuse the shared model.

