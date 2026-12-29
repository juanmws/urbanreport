const multer = require('multer');
const path = require('path');
const AppError = require('../utils/AppError');

const EXT_BY_MIME = {
  'image/jpeg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'image/gif': '.gif',
};

// Solo formatos de mapa de bits: un SVG puede llevar codigo y se sirve desde /uploads
function isImage(mimetype) {
  return Object.hasOwn(EXT_BY_MIME, mimetype);
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, path.join(__dirname, '..', '..', 'uploads')),
  filename: (req, file, cb) => {
    cb(null, `report-${Date.now()}-${Math.round(Math.random() * 1e9)}${EXT_BY_MIME[file.mimetype]}`);
  },
});

function fileFilter(req, file, cb) {
  if (isImage(file.mimetype)) return cb(null, true);
  cb(new AppError(400, 'La foto debe ser una imagen JPG, PNG, WebP o GIF'));
}

const upload = multer({ storage, fileFilter, limits: { fileSize: 5 * 1024 * 1024 } });

module.exports = upload;
