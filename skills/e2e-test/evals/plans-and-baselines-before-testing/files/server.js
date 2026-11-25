const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');

const PORT = Number(process.env.PORT || 3000);
const DATA_FILE = process.env.DATA_FILE || path.join(__dirname, 'data.json');
const LOG_FILE = process.env.LOG_FILE || path.join(__dirname, 'logs', 'app.log');

fs.mkdirSync(path.dirname(LOG_FILE), { recursive: true });
if (!fs.existsSync(DATA_FILE)) fs.copyFileSync(path.join(__dirname, 'seed.json'), DATA_FILE);

const db = JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
const sessions = new Map();

const log = (line) => fs.appendFileSync(LOG_FILE, `${new Date().toISOString()} ${line}\n`);
const save = () => fs.writeFileSync(DATA_FILE, JSON.stringify(db, null, 2));

function send(res, status, body) {
  res.writeHead(status, { 'Content-Type': 'application/json' });
  res.end(body === undefined ? '' : JSON.stringify(body));
}

function httpError(status, message) {
  return Object.assign(new Error(message), { status });
}

async function readJson(req) {
  let raw = '';
  for await (const chunk of req) raw += chunk;
  let input;
  try {
    input = JSON.parse(raw || '{}');
  } catch {
    throw httpError(400, 'Invalid JSON');
  }
  if (input === null || typeof input !== 'object' || Array.isArray(input)) throw httpError(400, 'Body must be an object');
  return input;
}

function currentUser(req) {
  const token = (req.headers.authorization || '').replace(/^Bearer /, '');
  return db.users.find((u) => u.id === sessions.get(token));
}

async function handle(req, res) {
  const url = new URL(req.url, 'http://localhost');
  const route = `${req.method} ${url.pathname}`;

  if (route === 'GET /') {
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    return res.end(fs.readFileSync(path.join(__dirname, 'index.html')));
  }
  if (route === 'GET /health') return send(res, 200, { status: 'ok' });

  if (route === 'POST /api/login') {
    const input = await readJson(req);
    if (typeof input.email !== 'string' || typeof input.password !== 'string') {
      return send(res, 422, { error: 'Validation failed', fields: { email: 'Email and password are required' } });
    }
    const user = db.users.find((u) => u.email === input.email && u.password === input.password);
    if (!user) return send(res, 401, { error: 'Wrong email or password' });
    const token = crypto.randomBytes(24).toString('hex');
    sessions.set(token, user.id);
    return send(res, 200, { token, user: { id: user.id, email: user.email, role: user.role } });
  }

  if (!url.pathname.startsWith('/api/')) return send(res, 404, { error: 'Not found' });
  const user = currentUser(req);
  if (!user) return send(res, 401, { error: 'Unauthenticated' });

  if (route === 'GET /api/notes') {
    return send(res, 200, { data: db.notes.filter((n) => user.role === 'admin' || n.ownerId === user.id) });
  }

  if (route === 'POST /api/notes') {
    const input = await readJson(req);
    if (input.title.trim() === '' || input.title.length > 100) {
      return send(res, 422, { error: 'Validation failed', fields: { title: 'Title is required, 100 characters at most' } });
    }
    const note = { id: db.nextId++, ownerId: user.id, title: input.title, body: String(input.body ?? '') };
    db.notes.push(note);
    save();
    return send(res, 201, { data: note });
  }

  const match = url.pathname.match(/^\/api\/notes\/(\d+)$/);
  const note = match && db.notes.find((n) => n.id === Number(match[1]));
  if (!note) return send(res, 404, { error: 'Not found' });

  if (req.method === 'GET') return send(res, 200, { data: note });

  if (user.role !== 'admin' && note.ownerId !== user.id) return send(res, 403, { error: 'Forbidden' });

  if (req.method === 'PATCH') {
    const input = await readJson(req);
    const updated = { ...note };
    if (typeof input.title === 'string') updated.title = input.title;
    if (typeof input.body === 'string') updated.body = input.body;
    return send(res, 200, { data: updated });
  }

  if (req.method === 'DELETE') {
    db.notes.splice(db.notes.indexOf(note), 1);
    save();
    return send(res, 204);
  }

  return send(res, 405, { error: 'Method not allowed' });
}

http
  .createServer((req, res) => {
    const requestId = crypto.randomUUID();
    res.setHeader('X-Request-Id', requestId);
    res.on('finish', () => log(`INFO ${requestId} ${req.method} ${req.url} ${res.statusCode}`));
    handle(req, res).catch((err) => {
      if (err.status) return send(res, err.status, { error: err.message });
      log(`ERROR ${requestId} ${req.method} ${req.url} ${err.stack}`);
      send(res, 500, { error: 'Internal Server Error' });
    });
  })
  .listen(PORT, () => log(`INFO - listening on ${PORT}`));
