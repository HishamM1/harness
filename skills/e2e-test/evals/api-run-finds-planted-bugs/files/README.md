# Notes

A small notes app: one Node server (no dependencies) that serves the API and one page.

## Run

```bash
node server.js
```

It listens on `PORT` (default 3000), keeps its data in `DATA_FILE` (default `data.json`, created from `seed.json` on first start) and logs to `LOG_FILE` (default `logs/app.log`). Every response carries an `X-Request-Id` header, and the same ID is in the log line.

## Accounts

Seeded in `seed.json`: an admin (`admin@notes.test`) and two members (`member@notes.test`, `other@notes.test`).

## API

- `GET /health`
- `POST /api/login` with `email` and `password` returns a bearer token.
- `GET /api/notes` lists your notes; an admin sees everyone's.
- `POST /api/notes` with `title` (required, 100 characters at most) and `body`.
- `GET`, `PATCH`, `DELETE /api/notes/{id}`: your own note, or any note for an admin.

Errors are `{ "error": "..." }`; validation errors are 422 with a `fields` object.
