# PulseGuard

PulseGuard is a small uptime monitoring app built with Rails 8. It lets each user create projects, attach monitors to those projects, and run manual HTTP checks against monitored endpoints.

This repository currently implements the first usable milestone:

- Email/password authentication with built-in Rails patterns
- Per-user dashboard
- Project CRUD
- Monitor CRUD
- Manual endpoint checks
- Check result history and basic monitor health state

It does not yet include background scheduling, alerts, incidents, status pages, or team features.

## What It Does

A signed-in user can:

- Create projects to group monitored services
- Create monitors with:
  - a name
  - a URL
  - an HTTP method
  - an expected status code
  - a timeout
- Trigger a manual check for a monitor
- Review recent check results and monitor status

Each check records:

- when it ran
- whether it succeeded, failed, timed out, or hit a connection error
- the returned status code when available
- the response time in milliseconds when available

Each monitor also tracks summary fields such as:

- current status
- last checked time
- last success time
- last failure time

## Current Scope and Constraints

This MVP is intentionally narrow.

- Only `GET` checks are supported right now
- Checks are manual only
- A monitor is considered healthy when the response status matches the configured expected status exactly
- Authentication and data access are scoped per user
- The user-facing concept is "monitor", but the Rails model class is `EndpointMonitor` to avoid colliding with Ruby's built-in `Monitor` constant

## Stack

- Ruby `3.4.9`
- Rails `8.1.3`
- PostgreSQL `17`
- Tailwind CSS
- Hotwire (`turbo-rails`, `stimulus-rails`)
- Faraday for outbound HTTP checks
- Minitest for tests
- Docker Compose for local development

## Quick Start

The local development path for this repo is Docker-first.

### Prerequisites

- Docker Desktop
- Docker Compose

### Start the app

```bash
docker compose up --build
```

That starts:

- `db` on PostgreSQL 17
- `web` on `http://localhost:3000`

The web container automatically runs `rails db:prepare` before starting the server.

### Create your first account

Open:

- `http://localhost:3000/sign_up`

Then:

1. Create a user
2. Create a project
3. Add a monitor
4. Run a manual check from the monitor page

## Common Commands

### Start the app

```bash
docker compose up
```

### Rebuild after dependency changes

```bash
docker compose up --build
```

### Stop containers

```bash
docker compose down
```

### Open a Rails console

```bash
docker compose run --rm web bundle exec rails console
```

### Run the test suite

```bash
docker compose run --rm -e RAILS_ENV=test web bash -lc "bundle exec rails test"
```

### Run a specific test file

```bash
docker compose run --rm -e RAILS_ENV=test web bash -lc "bundle exec rails test test/services/monitor_check_service_test.rb"
```

### Check app health

```bash
curl http://localhost:3000/up
```

## Data Model Overview

### User

- authenticates with email and password
- owns many projects

### Project

- belongs to a user
- groups many monitors

### EndpointMonitor

- belongs to a project
- stores the monitor configuration and latest health summary
- maps to the `monitors` table

### CheckResult

- belongs to a monitor
- stores the outcome of a single manual check

## Important Routes

- `/` - authenticated dashboard
- `/sign_up` - account creation
- `/login` - sign in
- `/projects` - project list
- `/projects/:project_id/monitors/:id` - monitor detail
- `/projects/:project_id/monitors/:id/run_check` - manual check action
- `/up` - Rails health endpoint

## Development Notes

- The app uses built-in authentication with `has_secure_password`
- Authorization is enforced by loading projects and monitors through `current_user`
- `MonitorCheckService` is the core check execution path
- The repo includes Rails defaults for `solid_queue`, `solid_cache`, and `solid_cable`, but they are not part of the current product surface

## Troubleshooting

### Port already in use

If `3000` or `5432` is already taken, stop the conflicting service or change the mapped ports in [docker-compose.yml](/C:/Users/LOKMAN/Desktop/personalProjects/pulseguard/docker-compose.yml).

### Dependency build failures in the web image

The development image already includes `libyaml-dev`, `libpq-dev`, and other native packages needed by this app. If you changed the Dockerfile and bundling starts failing, review [Dockerfile.dev](/C:/Users/LOKMAN/Desktop/personalProjects/pulseguard/Dockerfile.dev).

### Why is the model called `EndpointMonitor` instead of `Monitor`?

Ruby already defines `Monitor`, so the app uses `EndpointMonitor` in code and maps it to the `monitors` table.

## Key Files

- [app/services/monitor_check_service.rb](/C:/Users/LOKMAN/Desktop/personalProjects/pulseguard/app/services/monitor_check_service.rb)
- [app/models/endpoint_monitor.rb](/C:/Users/LOKMAN/Desktop/personalProjects/pulseguard/app/models/endpoint_monitor.rb)
- [app/controllers/monitors_controller.rb](/C:/Users/LOKMAN/Desktop/personalProjects/pulseguard/app/controllers/monitors_controller.rb)
- [app/controllers/projects_controller.rb](/C:/Users/LOKMAN/Desktop/personalProjects/pulseguard/app/controllers/projects_controller.rb)
- [app/controllers/dashboards_controller.rb](/C:/Users/LOKMAN/Desktop/personalProjects/pulseguard/app/controllers/dashboards_controller.rb)
- [config/routes.rb](/C:/Users/LOKMAN/Desktop/personalProjects/pulseguard/config/routes.rb)

## Next Logical Steps

If you extend the app beyond the MVP, the most natural follow-ups are:

- scheduled checks
- notifications and alerts
- pause and resume flows
- richer uptime reporting
- public or shared status pages
- incident tracking
