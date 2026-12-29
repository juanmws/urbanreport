const jwt = require('jsonwebtoken');
const AppError = require('../utils/AppError');
const config = require('../config');

module.exports = function authenticate(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!token) throw new AppError(401, 'Token requerido');
    const payload = jwt.verify(token, config.JWT_SECRET);
    req.user = { id: payload.id, role: payload.role };
    next();
  } catch (err) {
    if (err.name === 'JsonWebTokenError' || err.name === 'TokenExpiredError') {
      return next(new AppError(401, 'Token invalido o expirado'));
    }
    next(err);
  }
};
