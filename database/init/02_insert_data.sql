-- datos de prueba (ejecutar despues del schema sobre la bd vacia)

BEGIN;

-- usuarios (2 admins y 6 clientes)
INSERT INTO users (email, password_hash, role, first_name, last_name) VALUES
('admin@rentcar.test',  '$2b$10$abcdefghijklmnopqrstuuAdminHashDeEjemplo000000000000', 'admin', 'Laura', 'Admin Pérez'),
('admin2@rentcar.test', '$2b$10$abcdefghijklmnopqrstuuAdminHashDeEjemplo000000000001', 'admin', 'Marc',  'Admin Soler');

INSERT INTO users (email, password_hash, role, first_name, last_name, document_type, document_number,
                   driving_license_number, driving_license_expiry, birth_date, phone, address) VALUES
('anna.garcia@mail.test',   '$2b$10$abcdefghijklmnopqrstuuClientHashDeEjemplo00000000003', 'customer', 'Anna',   'García López',     'dni',      '12345678Z', '12345678Z', '2030-05-14', '1995-03-02', '600000001', 'C/ Mallorca 120, Barcelona'),
('pau.martinez@mail.test',  '$2b$10$abcdefghijklmnopqrstuuClientHashDeEjemplo00000000004', 'customer', 'Pau',    'Martínez Vidal',   'dni',      '87654321X', '87654321X', '2028-11-30', '1989-07-21', '600000002', 'Av. Diagonal 300, Barcelona'),
('sofia.rossi@mail.test',   '$2b$10$abcdefghijklmnopqrstuuClientHashDeEjemplo00000000005', 'customer', 'Sofia',  'Rossi',            'passport', 'YA1234567', 'IT-RM1234567', '2029-02-10', '1992-12-15', '600000003', 'C/ Sants 45, Barcelona'),
('karim.benali@mail.test',  '$2b$10$abcdefghijklmnopqrstuuClientHashDeEjemplo00000000006', 'customer', 'Karim',  'Benali',           'nie',      'X1234567L', 'X1234567L', '2031-06-01', '1998-04-09', '600000004', 'Rambla Nova 10, Tarragona'),
('marta.puig@mail.test',    '$2b$10$abcdefghijklmnopqrstuuClientHashDeEjemplo00000000007', 'customer', 'Marta',  'Puig Serra',       'dni',      '11223344B', '11223344B', '2027-09-20', '2000-01-25', '600000005', 'C/ Major 5, Girona'),
('jordi.ferrer@mail.test',  '$2b$10$abcdefghijklmnopqrstuuClientHashDeEjemplo00000000008', 'customer', 'Jordi',  'Ferrer Roca',      'dni',      '55667788K', '55667788K', '2029-03-03', '1985-10-11', '600000006', 'C/ Gran 22, Sabadell');

-- sucursales
INSERT INTO branches (name, address, city, postal_code, phone, opening_time, closing_time, latitude, longitude) VALUES
('Barcelona Sants',     'Plaça dels Països Catalans 1', 'Barcelona', '08014', '930000001', '07:00', '22:00', 41.379100,  2.140000),
('Barcelona Aeropuerto','Terminal 1, El Prat',          'El Prat de Llobregat', '08820', '930000002', '06:00', '23:30', 41.288900, 2.073500),
('Girona Centro',       'C/ de la Creu 30',             'Girona',    '17002', '972000001', '08:00', '20:00', 41.979400,  2.821400),
('Tarragona Estación',  'Plaça de la Generalitat 2',    'Tarragona', '43004', '977000001', '08:00', '20:00', 41.111800,  1.253100);

-- categorias
INSERT INTO car_categories (name) VALUES
('Pequeño'),
('Compacto'),
('SUV'),
('Familiar'),
('Eléctrico');

-- modelos
INSERT INTO car_models (car_category_id, brand, name, fuel, transmission, seats, trunk_capacity_liters, daily_price, deposit_amount, image_url) VALUES
(1, 'Fiat',       '500',           'gasoline', 'manual',    4, 185, 35.00, 300.00, '/img/models/fiat-500.jpg'),
(1, 'Toyota',     'Aygo X',        'gasoline', 'manual',    4, 231, 38.00, 300.00, '/img/models/toyota-aygo-x.jpg'),
(2, 'Seat',       'León',          'diesel',   'manual',    5, 380, 49.00, 400.00, '/img/models/seat-leon.jpg'),
(2, 'Volkswagen', 'Golf',          'gasoline', 'automatic', 5, 381, 55.00, 400.00, '/img/models/vw-golf.jpg'),
(3, 'Hyundai',    'Tucson',        'diesel',   'automatic', 5, 546, 72.00, 600.00, '/img/models/hyundai-tucson.jpg'),
(4, 'Skoda',      'Octavia Combi', 'diesel',   'manual',    5, 640, 65.00, 500.00, '/img/models/skoda-octavia-combi.jpg'),
(5, 'Tesla',      'Model 3',       'electric', 'automatic', 5, 594, 89.00, 800.00, '/img/models/tesla-model-3.jpg'),
(5, 'Renault',    'Zoe',           'electric', 'automatic', 5, 338, 45.00, 400.00, NULL);

-- coches fisicos
INSERT INTO cars (car_model_id, branch_id, license_plate, color, year, mileage_km, is_available) VALUES
(1, 1, '1234LMN', 'Blanco', 2022, 25400, TRUE),
(1, 2, '2345LMP', 'Rojo',   2023, 12100, TRUE),
(2, 1, '3456MBC', 'Gris',   2023, 18300, TRUE),
(3, 1, '4567KZX', 'Negro',  2021, 61200, TRUE),
(3, 3, '5678LBD', 'Azul',   2022, 40500, TRUE),
(4, 2, '6789MCF', 'Blanco', 2024,  8200, TRUE),
(5, 2, '7890LTR', 'Gris',   2023, 22000, TRUE),
(5, 4, '8901MDG', 'Negro',  2024,  5300, TRUE),
(6, 3, '9012KWS', 'Plata',  2020, 89000, FALSE), -- en taller
(7, 1, '0123MFH', 'Blanco', 2024, 15000, TRUE),
(7, 2, '1122MGJ', 'Negro',  2023, 30100, TRUE),
(8, 4, '2233LXK', 'Azul',   2022, 34000, TRUE);

-- reservas (los clientes son del id 3 al 8)
INSERT INTO reservations (user_id, car_id, pickup_branch_id, return_branch_id, pickup_at, return_at, status, total_price) VALUES
(3,  1, 1, 1, '2026-10-01 10:00+02', '2026-10-04 10:00+02', 'completed',    105.00),
(4,  4, 1, 2, '2026-10-10 09:00+02', '2026-10-15 09:00+02', 'completed',    245.00),
(5, 10, 1, 1, '2026-11-02 12:00+01', '2026-11-05 12:00+01', 'completed',    267.00),
(6,  7, 2, 2, '2026-11-18 08:00+01', '2026-11-25 08:00+01', 'in_progress',  504.00),
(7,  5, 3, 3, '2026-12-05 10:00+01', '2026-12-08 10:00+01', 'confirmed',    147.00),
(8,  6, 2, 1, '2026-12-20 11:00+01', '2026-12-27 11:00+01', 'confirmed',    385.00),
(3, 12, 4, 4, '2027-01-10 09:00+01', '2027-01-12 09:00+01', 'pending',       90.00),
(4, 10, 1, 1, '2026-12-01 10:00+01', '2026-12-03 10:00+01', 'cancelled',    178.00),
(5, 10, 1, 1, '2026-12-01 12:00+01', '2026-12-04 12:00+01', 'confirmed',    267.00); -- solapa con la cancelada para probar la constraint

-- pagos
INSERT INTO payments (reservation_id, type, amount, status, card_last4, provider_reference) VALUES
(1, 'deposit',        300.00, 'succeeded', '4242', 'pay_test_0001'),
(1, 'rental',         105.00, 'succeeded', '4242', 'pay_test_0002'),
(1, 'deposit_refund', 300.00, 'succeeded', '4242', 'pay_test_0003'),
(2, 'deposit',        400.00, 'succeeded', '1881', 'pay_test_0004'),
(2, 'rental',         245.00, 'succeeded', '1881', 'pay_test_0005'),
(2, 'deposit_refund', 400.00, 'succeeded', '1881', 'pay_test_0006'),
(3, 'deposit',        800.00, 'succeeded', '5555', 'pay_test_0007'),
(3, 'rental',         267.00, 'succeeded', '5555', 'pay_test_0008'),
(3, 'deposit_refund', 800.00, 'succeeded', '5555', 'pay_test_0009'),
(4, 'deposit',        600.00, 'succeeded', '0005', 'pay_test_0010'),
(4, 'rental',         504.00, 'succeeded', '0005', 'pay_test_0011'),
(5, 'deposit',        400.00, 'failed',    '0002', 'pay_test_0012'),
(5, 'deposit',        400.00, 'succeeded', '3782', 'pay_test_0013'),
(6, 'deposit',        400.00, 'succeeded', '6011', 'pay_test_0014'),
(7, 'deposit',        400.00, 'pending',   NULL,   NULL),
(9, 'deposit',        800.00, 'succeeded', '5555', 'pay_test_0015');

-- logs de emails
INSERT INTO email_logs (user_id, reservation_id, subject, status) VALUES
(3, NULL, 'Bienvenida a la web',           'sent'),
(3,    1, 'Reserva confirmada',            'sent'),
(3,    1, 'Factura de tu alquiler',        'sent'),
(4,    2, 'Reserva confirmada',            'sent'),
(5,    3, 'Reserva confirmada',            'sent'),
(6,    4, 'Reserva confirmada',            'sent'),
(6,    4, 'Recordatorio de recogida',      'failed'),
(7,    5, 'Error en el pago de la fianza', 'sent'),
(7,    5, 'Reserva confirmada',            'sent'),
(8,    6, 'Reserva confirmada',            'sent'),
(4,    8, 'Reserva cancelada',             'sent'),
(5,    9, 'Reserva confirmada',            'sent');

COMMIT;