const request = require('supertest');
const app = require('../src/app');
const pool = require('../src/db/pool');
const { resetDb, createCitizen, insertReport } = require('./helpers/testApp');

beforeEach(resetDb);
afterAll(async () => {
  await pool.end();
});

test('GET /api/reports requiere autenticacion', async () => {
  const res = await request(app).get('/api/reports');
  expect(res.status).toBe(401);
});

test('lista todos los reportes cuando esta autenticado', async () => {
  const { token, user } = await createCitizen();
  await insertReport(user.id, { title: 'Uno' });
  await insertReport(user.id, { title: 'Dos', status: 'resuelto' });
  const res = await request(app).get('/api/reports').set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(200);
  expect(res.body).toHaveLength(2);
  expect(res.body[0].author_name).toBeDefined();
});

test('filtra por status', async () => {
  const { token, user } = await createCitizen();
  await insertReport(user.id, { status: 'pendiente' });
  await insertReport(user.id, { status: 'resuelto' });
  const res = await request(app).get('/api/reports?status=resuelto').set('Authorization', `Bearer ${token}`);
  expect(res.body).toHaveLength(1);
  expect(res.body[0].status).toBe('resuelto');
});

test('mine=true devuelve solo los reportes del usuario', async () => {
  const a = await createCitizen();
  const b = await createCitizen();
  await insertReport(a.user.id, { title: 'de A' });
  await insertReport(b.user.id, { title: 'de B' });
  const res = await request(app).get('/api/reports?mine=true').set('Authorization', `Bearer ${a.token}`);
  expect(res.body).toHaveLength(1);
  expect(res.body[0].title).toBe('de A');
});
