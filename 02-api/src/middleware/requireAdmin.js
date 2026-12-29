const AppError = require('../utils/AppError');

module.exports = function requireAdmin(req, res, next) {
  if (!req.user || req.user.role !== 'admin') {
    return next(new AppError(403, 'Requiere rol de administrador'));
  }
  next();
};
