# Spectivis Cloud sample: Rails

A small Rails 8.1 guestbook that shows the parts of an app Spectivis Cloud runs for you.

| Part | How the page shows it |
|---|---|
| Database | Entries are rows in the database, created by `bin/rails db:prepare`. The app reads `DATABASE_URL`: `trilogy://` connects with Trilogy (MySQL and MariaDB) and `postgres://` with the pg gem. |
| Queue | Saving an entry queues a job in the same database with Solid Queue. The entry reads "processed" once the job has run. In production Solid Queue runs inside Puma, so no worker process is needed. |
| Scheduler | A Solid Queue recurring task runs every minute and records the time. The page shows the last heartbeat. Solid Queue runs it inside Puma too, so no extra process is needed. |
| File uploads | An entry can have a photo, saved with Active Storage in the `storage` folder, which Cloud keeps across deploys. |
| Health check | `/up` is Rails' built-in health route. It is left out of the HTTPS redirect so the check works over plain HTTP. |

There is no Redis and no Node build step. Broadcasting is not part of this sample: Cloud has no Reverb-style real-time service for Rails, so the entry status updates on the next page load.

## Deploy it on Spectivis Cloud

1. In Spectivis Cloud, choose New app, then "Deploy a sample", then Rails.
2. Leave the Rails preset on. It sets the release command to `bin/rails db:prepare` and keeps the `storage` folder. The app needs no worker, because Solid Queue runs inside Puma.
3. Open the app. Add an entry, and within a few seconds the entry shows as processed. Within a minute the heartbeat time appears.

While an environment is asleep, queue jobs and the heartbeat pause. Entries wait until the next visit wakes it. Turn off "Sleep when idle" to keep them running.

For more job throughput, run Solid Queue on its own: turn on the worker with `bin/jobs` and add the variable `SOLID_QUEUE_IN_PUMA=false`.

## Run it locally

You need Ruby from `.ruby-version`. Development uses SQLite, so no database server is needed.

```
bundle install
bin/rails db:prepare
bin/rails server        # in a first terminal
bin/jobs                # in a second terminal
```

To try MySQL, MariaDB or PostgreSQL, set `RAILS_ENV=production`, `SECRET_KEY_BASE` and `DATABASE_URL` (`trilogy://root:root@localhost:3306/guestbook` or `postgres://postgres:postgres@localhost:5432/guestbook`), and send `X-Forwarded-Proto: https` with each request, since production redirects plain HTTP.

## Test it

```
bin/rails test
```

The tests use SQLite, so they need no database server.

## Build check

`railpack plan .` with Railpack 0.43.0 detects the Ruby provider. It installs Ruby with mise, runs `bundle install` and `bundle exec rake assets:precompile`, and installs `libpq` for the pg gem. The start command is `bundle exec bin/rails server -b 0.0.0.0 -p ${PORT:-3000}`. The precompile works with `SECRET_KEY_BASE_DUMMY=1` and no real secret.
