INSERT INTO users (name, email, password_hash, role, points) VALUES
  ('Municipio de Panama', 'admin@urbanreport.pa', '$2b$10$kNtEvYxtishiqtRDUj5JNuAoOovRoHotzGu3mzWE2W.arqR4hw7fC', 'admin', 0),
  ('Ana Ciudadana', 'ana@example.com', '$2b$10$WRQG1ySriKNDbp74QDGpYOV1BfPcjDaHT1zlEeZWKoKDNhYi6oBPC', 'citizen', 45),
  ('Luis Vecino', 'luis@example.com', '$2b$10$3vqx16gSsoZve.TDVJtQ5uLx/nOAlWmmFG7KievZUwfFrX2MC9R5.', 'citizen', 10);

INSERT INTO reports (user_id, type, title, description, photo_url, latitude, longitude, address_ref, status) VALUES
  (2, 'huecos en la calle', 'Hueco grande en Vía España', 'Un hueco profundo daña los autos cerca del semáforo.', '/uploads/seed-1.png', 8.9824, -79.5199, 'Vía España, frente al banco', 'resuelto'),
  (2, 'alumbrado dañado', 'Luminaria apagada en el parque', 'La luz del parque no enciende desde hace una semana.', '/uploads/seed-2.png', 8.9906, -79.5165, 'Parque Andrés Bello', 'en_proceso'),
  (3, 'basura acumulada', 'Basura acumulada en la esquina', 'Se acumula basura y genera mal olor.', '/uploads/seed-3.png', 8.9770, -79.5240, 'Calle 50', 'pendiente');

INSERT INTO report_status_history (report_id, old_status, new_status, changed_by) VALUES
  (1, 'pendiente', 'en_proceso', 1),
  (1, 'en_proceso', 'resuelto', 1),
  (2, 'pendiente', 'en_proceso', 1);
