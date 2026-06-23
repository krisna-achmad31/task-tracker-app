const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const { createApp } = require('../src/app');
const store = require('../src/data/store');

function request(server, method, path, body) {
  return new Promise((resolve, reject) => {
    const data = body ? JSON.stringify(body) : null;
    const req = http.request(
      {
        hostname: '127.0.0.1',
        port: server.address().port,
        path,
        method,
        headers: data
          ? { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(data) }
          : {},
      },
      (res) => {
        let raw = '';
        res.on('data', (chunk) => (raw += chunk));
        res.on('end', () => {
          let json = null;
          try {
            json = raw ? JSON.parse(raw) : null;
          } catch {
            // leave json as null if response has no body (e.g. 204)
          }
          resolve({ status: res.statusCode, body: json });
        });
      }
    );
    req.on('error', reject);
    if (data) req.write(data);
    req.end();
  });
}

function withServer(fn) {
  return async () => {
    const app = createApp();
    const server = app.listen(0);
    try {
      await fn(server);
    } finally {
      server.close();
    }
  };
}

test.beforeEach(() => {
  store._reset([
    {
      id: 'seed-1',
      title: 'Seed task',
      description: 'Existing task for tests',
      status: 'pending',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    },
  ]);
});

test('GET /api/tasks returns seeded tasks', withServer(async (server) => {
  const res = await request(server, 'GET', '/api/tasks');
  assert.equal(res.status, 200);
  assert.equal(res.body.data.length, 1);
  assert.equal(res.body.data[0].title, 'Seed task');
}));

test('POST /api/tasks rejects missing fields', withServer(async (server) => {
  const res = await request(server, 'POST', '/api/tasks', {});
  assert.equal(res.status, 400);
  assert.ok(res.body.error.details.title);
  assert.ok(res.body.error.details.description);
}));

test('POST /api/tasks creates a task with pending status', withServer(async (server) => {
  const res = await request(server, 'POST', '/api/tasks', {
    title: 'New task',
    description: 'desc',
  });
  assert.equal(res.status, 201);
  assert.equal(res.body.data.status, 'pending');
  assert.equal(res.body.data.title, 'New task');
}));

test('PATCH /api/tasks/:id/status updates status to done', withServer(async (server) => {
  const res = await request(server, 'PATCH', '/api/tasks/seed-1/status', { status: 'done' });
  assert.equal(res.status, 200);
  assert.equal(res.body.data.status, 'done');
}));

test('PATCH /api/tasks/:id/status rejects invalid status value', withServer(async (server) => {
  const res = await request(server, 'PATCH', '/api/tasks/seed-1/status', { status: 'archived' });
  assert.equal(res.status, 400);
}));

test('GET /api/tasks/:id returns 404 for unknown id', withServer(async (server) => {
  const res = await request(server, 'GET', '/api/tasks/unknown-id');
  assert.equal(res.status, 404);
}));
