# Spectivis Cloud sample: Rails

A small Rails guestbook that shows the parts of an app Spectivis Cloud runs for you.

| Part | How the page shows it |
|---|---|
| Database | Entries are rows in the database, created by `bin/rails db:prepare`. The app reads `DATABASE_URL`: `trilogy://` connects with Trilogy (MySQL/MariaDB) and `postgres://` with the pg gem. |
| Queue | Saving an entry enqueues a job in the same database. The entry reads "processed" once `bin/jobs` has run it. |
| SSL | `assume_ssl` is on because HTTPS ends at the edge. `force_ssl` stays on too, but `/up` is excluded from the redirect so the health check works over plain HTTP. |
| Health check | `GET /up` is the built-in health route. |

There is no Redis. The page is plain HTML with one small CSS file.

## Deploy it on Spectivis Cloud

1. In Spectivis Cloud, choose New app, then "Deploy a sample", then Rails.
2. Leave the Rails preset on. It sets the release command to `bin/rails db:prepare` and turns on the queue worker (`bin/jobs`).
3. Open the app. Add an entry, and within a few seconds the entry shows as processed.

While an environment is asleep, queue jobs pause. Entries wait until the next visit wakes it. Turn off "Sleep when idle" to keep the worker running.

## Run it locally

You need Ruby from `.ruby-version` and a MySQL or Postgres database.

```
bundle install
export DATABASE_URL='trilogy://root:root@localhost:3306/guestbook'
# or: export DATABASE_URL='postgres://postgres:postgres@localhost:5432/guestbook'
bin/rails db:prepare
bin/rails server        # in a first terminal
bin/jobs                # in a second terminal
```

## Test it

```
bin/rails test
```

The tests use SQLite, so they need no database server.

## Build check

`railpack plan .` with Railpack 0.43.0 detects the Ruby provider. The build runs `bundle install` and `bundle exec rake assets:precompile`, which works with `SECRET_KEY_BASE_DUMMY=1` and no real secret. The start command is `bundle exec bin/rails server -b 0.0.0.0 -p ${PORT:-3000}` and the release command is `bin/rails db:prepare`.
