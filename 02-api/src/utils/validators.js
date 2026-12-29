const REPORT_TYPES = [
  'huecos en la calle',
  'alumbrado dañado',
  'basura acumulada',
  'árboles caídos',
  'fugas de agua',
  'señalización dañada',
  'semáforos averiados',
  'animales abandonados',
  'infraestructura deteriorada',
  'otros',
];

const STATUSES = ['pendiente', 'en_proceso', 'resuelto'];

function isValidEmail(email) {
  return typeof email === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function isValidReportType(type) {
  return REPORT_TYPES.includes(type);
}

function nextStatus(current) {
  const i = STATUSES.indexOf(current);
  if (i === -1 || i === STATUSES.length - 1) return null;
  return STATUSES[i + 1];
}

module.exports = { REPORT_TYPES, STATUSES, isValidEmail, isValidReportType, nextStatus };
