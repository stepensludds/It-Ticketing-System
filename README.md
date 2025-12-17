# Ticketing System (Rails)

A small helpdesk-style ticketing system built with Ruby on Rails.

## Core features

- Authentication via **Devise**
- Roles for users (**admin / agent / end user**)
- Tickets: create, view, update, and track status/priority
- Assignment workflow: tickets can be assigned to agents
- Comments on tickets
- Notifications (basic in-app listing)
- Simple internal wiki pages (knowledge base)

## Tech stack

- Ruby **3.2.2** (see `.ruby-version`)
- Rails **8.1.1**
- Database: **PostgreSQL** (`pg` gem)
- Hotwire/Turbo (`turbo-rails`)

## Local setup

### Prerequisites

- Ruby 3.2.2
- PostgreSQL
- Bundler

### Install

```bash
bundle install
```

### Configure environment variables

This repo does not commit secrets. Copy the example env file and set values:

```bash
cp .env.example .env
```

Minimum required for local development:

- `TICKETING_SYSTEM_DATABASE_HOST` (default `localhost`)
- `TICKETING_SYSTEM_DATABASE_USER` (default `rails_user`)
- `TICKETING_SYSTEM_DATABASE_PASSWORD` (blank by default)

> Note: Rails does not load `.env` by default unless you add a dotenv gem.
> If you are not using dotenv, export these variables in your shell.

### Create and migrate the database

```bash
bin/rails db:prepare
```

### Seed sample data (optional)

```bash
bin/rails db:seed
```

### Run the app

```bash
bin/dev
# or
bin/rails server
```

Visit: http://localhost:3000

## Tests

This project uses **Minitest**.

```bash
bin/rails test
```

## CI

GitHub Actions workflow is provided in `.github/workflows/ci.yml`.
It runs the test suite with a Postgres service.

## Deployment notes

- Production requires `RAILS_MASTER_KEY` to decrypt `config/credentials.yml.enc`.
- Configure a production Postgres database and provide credentials via environment.
- If using Active Storage with S3, set:
  - `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `AWS_S3_BUCKET`

Kamal configuration exists (`config/deploy.yml`), but deployment details may vary by host.

## Known limitations / future improvements

- Notifications are basic (in-app list) and could be expanded (email, realtime).
- Authorization is role-based; a policy framework (e.g., Pundit) could improve clarity.
- More system tests and edge-case coverage (especially around assignment workflow).
