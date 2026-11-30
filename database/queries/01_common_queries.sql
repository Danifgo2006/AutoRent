-- consultas de prueba para la web

-- 1. catalogo

-- modelos con su categoria ordenados por precio
SELECT m.id, c.name AS category, m.brand, m.name, m.fuel, m.transmission,
       m.seats, m.trunk_capacity_liters, m.daily_price, m.deposit_amount, m.image_url
FROM car_models m
JOIN car_categories c ON c.id = m.car_category_id
ORDER BY m.daily_price;

-- filtrar por categoria, combustible y cambio
SELECT m.brand, m.name, m.daily_price
FROM car_models m
JOIN car_categories c ON c.id = m.car_category_id
WHERE c.name = 'Eléctrico'
  AND m.fuel = 'electric'
  AND m.transmission = 'automatic'
ORDER BY m.daily_price;

-- todas las sucursales
SELECT id, name, address, city, postal_code, phone, opening_time, closing_time, latitude, longitude
FROM branches
ORDER BY city, name;


-- 2. disponibilidad

-- coches libres en la sucursal 1 entre dos fechas
SELECT car.id, car.license_plate, car.color, m.brand, m.name, m.daily_price
FROM cars car
JOIN car_models m ON m.id = car.car_model_id
WHERE car.branch_id = 1
  AND car.is_available = TRUE
  AND NOT EXISTS (
      SELECT 1
      FROM reservations r
      WHERE r.car_id = car.id
        AND r.status <> 'cancelled'
        AND tstzrange(r.pickup_at, r.return_at) && tstzrange('2026-12-02 10:00+01', '2026-12-05 10:00+01')
  )
ORDER BY m.daily_price;

-- cuantos coches libres hay por modelo y precio para 3 dias
SELECT m.id, m.brand, m.name, m.daily_price,
       COUNT(*)          AS free_cars,
       m.daily_price * 3 AS total_price
FROM cars car
JOIN car_models m ON m.id = car.car_model_id
WHERE car.branch_id = 1
  AND car.is_available = TRUE
  AND NOT EXISTS (
      SELECT 1
      FROM reservations r
      WHERE r.car_id = car.id
        AND r.status <> 'cancelled'
        AND tstzrange(r.pickup_at, r.return_at) && tstzrange('2026-12-02 10:00+01', '2026-12-05 10:00+01')
  )
GROUP BY m.id, m.brand, m.name, m.daily_price
ORDER BY m.daily_price;


-- 3. usuarios

-- buscar usuario por email (login)
SELECT id, email, password_hash, role, first_name, is_active
FROM users
WHERE email = 'anna.garcia@mail.test';

-- datos del perfil de un usuario
SELECT first_name, last_name, email, document_type, document_number,
       driving_license_number, driving_license_expiry, birth_date, phone, address
FROM users
WHERE id = 3;

-- clientes con el carnet caducado o a punto de caducar (3 meses)
SELECT id, first_name, last_name, email, driving_license_expiry
FROM users
WHERE role = 'customer'
  AND driving_license_expiry < CURRENT_DATE + INTERVAL '3 months'
ORDER BY driving_license_expiry;


-- 4. reservas

-- reservas de un cliente
SELECT r.id, r.status, r.pickup_at, r.return_at, r.total_price,
       m.brand, m.name, car.license_plate,
       bp.name AS pickup_branch, br.name AS return_branch
FROM reservations r
JOIN cars car     ON car.id = r.car_id
JOIN car_models m ON m.id = car.car_model_id
JOIN branches bp  ON bp.id = r.pickup_branch_id
JOIN branches br  ON br.id = r.return_branch_id
WHERE r.user_id = 3
ORDER BY r.pickup_at DESC;

-- detalle de una reserva y sus pagos
SELECT r.id, r.status, r.total_price, p.type, p.amount, p.status AS payment_status, p.created_at
FROM reservations r
LEFT JOIN payments p ON p.reservation_id = r.id
WHERE r.id = 1
ORDER BY p.created_at;

-- recogidas de hoy en la sucursal 1
SELECT r.id, u.first_name, u.last_name, u.phone, car.license_plate, m.brand, m.name, r.pickup_at
FROM reservations r
JOIN users u      ON u.id = r.user_id
JOIN cars car     ON car.id = r.car_id
JOIN car_models m ON m.id = car.car_model_id
WHERE r.pickup_branch_id = 1
  AND r.status = 'confirmed'
  AND r.pickup_at::date = CURRENT_DATE
ORDER BY r.pickup_at;

-- coches alquilados ahora mismo
SELECT r.id, car.license_plate, m.brand, m.name, u.first_name, u.last_name,
       r.return_at, br.name AS return_branch
FROM reservations r
JOIN cars car     ON car.id = r.car_id
JOIN car_models m ON m.id = car.car_model_id
JOIN users u      ON u.id = r.user_id
JOIN branches br  ON br.id = r.return_branch_id
WHERE r.status = 'in_progress'
ORDER BY r.return_at;

-- reservas pendientes
SELECT r.id, u.email, r.pickup_at, r.return_at, r.total_price, r.created_at
FROM reservations r
JOIN users u ON u.id = r.user_id
WHERE r.status = 'pending'
ORDER BY r.created_at;


-- 5. acciones (comentadas para no modificar datos al ejecutar todo)

-- crear reserva
-- INSERT INTO reservations (user_id, car_id, pickup_branch_id, return_branch_id, pickup_at, return_at, total_price)
-- VALUES (4, 3, 1, 1, '2027-02-01 10:00+01', '2027-02-04 10:00+01', 114.00);

-- cambiar estado de reserva
-- UPDATE reservations SET status = 'confirmed' WHERE id = 7;
-- UPDATE reservations SET status = 'cancelled' WHERE id = 7;

-- actualizar km y sucursal al devolver
-- UPDATE cars SET mileage_km = 23100, branch_id = 2 WHERE id = 7;

-- mandar al taller / volver a activar
-- UPDATE cars SET is_available = FALSE WHERE id = 4;
-- UPDATE cars SET is_available = TRUE  WHERE id = 9;


-- 6. admin / informes

-- coches totales y disponibles por sucursal
SELECT b.name AS branch,
       COUNT(car.id) AS total_cars,
       COUNT(car.id) FILTER (WHERE car.is_available) AS available_cars
FROM branches b
LEFT JOIN cars car ON car.branch_id = b.id
GROUP BY b.id, b.name
ORDER BY b.name;

-- coches no disponibles (taller o retirados)
SELECT car.id, car.license_plate, m.brand, m.name, b.name AS branch, car.mileage_km
FROM cars car
JOIN car_models m ON m.id = car.car_model_id
JOIN branches b   ON b.id = car.branch_id
WHERE car.is_available = FALSE;

-- reservas por estado
SELECT status, COUNT(*) AS reservations
FROM reservations
GROUP BY status
ORDER BY status;

-- ingresos mensuales por alquiler
SELECT date_trunc('month', p.created_at)::date AS month, SUM(p.amount) AS income
FROM payments p
WHERE p.type = 'rental'
  AND p.status = 'succeeded'
GROUP BY 1
ORDER BY 1;

-- modelos mas alquilados
SELECT m.brand, m.name, COUNT(r.id) AS reservations
FROM car_models m
JOIN cars car            ON car.car_model_id = m.id
LEFT JOIN reservations r ON r.car_id = car.id AND r.status <> 'cancelled'
GROUP BY m.id, m.brand, m.name
ORDER BY reservations DESC, m.brand;

-- clientes que mas han gastado
SELECT u.id, u.first_name, u.last_name, COUNT(r.id) AS completed_reservations, SUM(r.total_price) AS spent
FROM users u
JOIN reservations r ON r.user_id = u.id
WHERE r.status = 'completed'
GROUP BY u.id, u.first_name, u.last_name
ORDER BY spent DESC;

-- fianzas cobradas sin devolver
SELECT r.id AS reservation_id, r.status, p.amount AS deposit
FROM reservations r
JOIN payments p ON p.reservation_id = r.id AND p.type = 'deposit' AND p.status = 'succeeded'
WHERE NOT EXISTS (
    SELECT 1 FROM payments d
    WHERE d.reservation_id = r.id AND d.type = 'deposit_refund' AND d.status = 'succeeded'
)
ORDER BY r.id;

-- pagos fallidos
SELECT p.id, p.reservation_id, u.email, p.type, p.amount, p.created_at
FROM payments p
JOIN reservations r ON r.id = p.reservation_id
JOIN users u        ON u.id = r.user_id
WHERE p.status = 'failed'
ORDER BY p.created_at DESC;

-- emails fallidos
SELECT e.id, u.email, e.reservation_id, e.subject, e.sent_at
FROM email_logs e
JOIN users u ON u.id = e.user_id
WHERE e.status = 'failed'
ORDER BY e.sent_at DESC;
```[cite: 11, 12]