const multer = require('multer');

module.exports = function errorHandler(err, req, res, next) {
  if (err instanceof multer.MulterError) {
    const msg = err.code === 'LIMIT_FILE_SIZE'
      ? 'La imagen supera el maximo de 5 MB'
      : 'Error al subir la imagen';
    return res.status(400).json({ error: msg });
  }
  const status = err.statusCode || 500;
  if (status >= 500) console.error(err);
  res.status(status).json({ error: status < 500 && err.message ? err.message : 'Error interno del servidor' });
};
