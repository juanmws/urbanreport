const jwt = require('jsonwebtoken');
const authenticate = require('../src/middleware/auth');
const requireAdmin = require('../src/middleware/requireAdmin');
const config = require('../src/config');

test('authenticate rechaza cuando no hay token', () => {
  const next = jest.fn();
  authenticate({ headers: {} }, {}, next);
  expect(next).toHaveBeenCalledWith(expect.objectContaining({ statusCode: 401 }));
});

test('authenticate rechaza token invalido', () => {
  const next = jest.fn();
  authenticate({ headers: { authorization: 'Bearer no-es-un-jwt' } }, {}, next);
  expect(next).toHaveBeenCalledWith(expect.objectContaining({ statusCode: 401 }));
});

test('authenticate acepta token valido y setea req.user', () => {
  const token = jwt.sign({ id: 7, role: 'citizen' }, config.JWT_SECRET);
  const req = { headers: { authorization: `Bearer ${token}` } };
  const next = jest.fn();
  authenticate(req, {}, next);
  expect(next).toHaveBeenCalledWith();
  expect(req.user).toEqual({ id: 7, role: 'citizen' });
});

test('requireAdmin bloquea a un ciudadano con 403', () => {
  const next = jest.fn();
  requireAdmin({ user: { id: 1, role: 'citizen' } }, {}, next);
  expect(next).toHaveBeenCalledWith(expect.objectContaining({ statusCode: 403 }));
});

test('requireAdmin permite a un admin', () => {
  const next = jest.fn();
  requireAdmin({ user: { id: 1, role: 'admin' } }, {}, next);
  expect(next).toHaveBeenCalledWith();
});
