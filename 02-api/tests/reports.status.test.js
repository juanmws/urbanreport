const request = require('supertest');
const app = require('../src/app');
const pool = require('../src/db/pool');
const { resetDb, createCitizen, createAdmin, insertReport } = require('./helpers/testApp');

beforeEach(resetDb);
afterAll(async () => {
  await pool.end();
});

test('el admin avanza de pendiente a en_proceso e inserta historial', async () => {
  const citizen = await createCitizen();
  const admin = await createAdmin();
  const r = await insertReport(citizen.user.id, { status: 'pendiente' });
  const res = await request(app)
    .patch(`/api/reports/${r.id}/status`)
    .set('Authorization', `Bearer ${admin.token}`)
    .send({ status: 'en_proceso' });
  expect(res.status).toBe(200);
  expect(res.body.status).toBe('en_proceso');
  const hist = await pool.query('SELECT * FROM report_status_history WHERE report_id = $1', [r.id]);
  expect(hist.rows).toHaveLength(1);
  expect(hist.rows[0].new_status).toBe('en_proceso');
});

test('al resolver otorga 25 puntos al autor', async () => {
  const citizen = await createCitizen();
  const admin = await createAdmin();
  const r = await insertReport(citizen.user.id, { status: 'en_proceso' });
  await request(app)
    .patch(`/api/reports/${r.id}/status`)
    .set('Authorization', `Bearer ${admin.token}`)
    .send({ status: 'resuelto' });
  const pts = await pool.query('SELECT points FROM users WHERE id = $1', [citizen.user.id]);
  expect(pts.rows[0].points).toBe(25);
});

test('un ciudadano no puede cambiar el estado (403)', async () => {
  const citizen = await createCitizen();
  const r = await insertReport(citizen.user.id, { status: 'pendiente' });
  const res = await request(app)
    .patch(`/api/reports/${r.id}/status`)
    .set('Authorization', `Bearer ${citizen.token}`)
    .send({ status: 'en_proceso' });
  expect(res.status).toBe(403);
});

test('no permite saltar estados (400)', async () => {
  const admin = await createAdmin();
  const citizen = await createCitizen();
  const r = await insertReport(citizen.user.id, { status: 'pendiente' });
  const res = await request(app)
    .patch(`/api/reports/${r.id}/status`)
    .set('Authorization', `Bearer ${admin.token}`)
    .send({ status: 'resuelto' });
  expect(res.status).toBe(400);
});

test('no permite cambiar un reporte ya resuelto (400)', async () => {
  const admin = await createAdmin();
  const citizen = await createCitizen();
  const r = await insertReport(citizen.user.id, { status: 'resuelto' });
  const res = await request(app)
    .patch(`/api/reports/${r.id}/status`)
    .set('Authorization', `Bearer ${admin.token}`)
    .send({ status: 'en_proceso' });
  expect(res.status).toBe(400);
});
