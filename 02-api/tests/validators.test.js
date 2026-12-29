const {
  REPORT_TYPES,
  STATUSES,
  isValidEmail,
  isValidReportType,
  nextStatus,
} = require('../src/utils/validators');

test('hay exactamente 10 tipos de reporte', () => {
  expect(REPORT_TYPES).toHaveLength(10);
  expect(REPORT_TYPES).toContain('huecos en la calle');
  expect(REPORT_TYPES).toContain('otros');
});

test('isValidEmail acepta correos validos y rechaza invalidos', () => {
  expect(isValidEmail('ana@example.com')).toBe(true);
  expect(isValidEmail('no-es-correo')).toBe(false);
  expect(isValidEmail('')).toBe(false);
  expect(isValidEmail(undefined)).toBe(false);
});

test('isValidReportType valida contra la lista', () => {
  expect(isValidReportType('basura acumulada')).toBe(true);
  expect(isValidReportType('tipo inventado')).toBe(false);
});

test('nextStatus avanza y se detiene en resuelto', () => {
  expect(nextStatus('pendiente')).toBe('en_proceso');
  expect(nextStatus('en_proceso')).toBe('resuelto');
  expect(nextStatus('resuelto')).toBeNull();
  expect(nextStatus('otro')).toBeNull();
});

test('STATUSES tiene los tres estados en orden', () => {
  expect(STATUSES).toEqual(['pendiente', 'en_proceso', 'resuelto']);
});
