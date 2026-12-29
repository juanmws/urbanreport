const multer = require('multer');
const path = require('path');
const AppError = require('../utils/AppError');

const EXT_BY_MIME = {
  'image/jpeg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'image/gif': '.gif',
};

function isImage(mimetype) {
  return typeof mimetype === 'string' && mimetype.startsWith('image/');
}

function extFor(mimetype) {
  if (EXT_BY_MIME[mimetype]) return EXT_BY_MIME[mimetype];
  const subtype = (mimetype.split('/')[1] || '').split('+')[0].replace(/[^a-z0-9]/gi, '').toLowerCase();
  return subtype ? `.${subtype}` : '.img';
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, path.join(__dirname, '..', '..', 'uploads')),
  filename: (req, file, cb) => {
    cb(null, `report-${Date.now()}-${Math.round(Math.random() * 1e9)}${extFor(file.mimetype)}`);
  },
});

function fileFilter(req, file, cb) {
  if (isImage(file.mimetype)) return cb(null, true);
  cb(new AppError(400, 'La foto debe ser una imagen'));
}

const upload = multer({ storage, fileFilter, limits: { fileSize: 5 * 1024 * 1024 } });

module.exports = upload;
