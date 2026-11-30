-- Reglas: nombres en inglés, tablas en plural, columnas en singular,
--         un id numérico autogenerado en cada tabla.

-- Extensión necesaria para poder evitar reservas solapadas del mismo coche
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- 1. enums lista de valores permitidos
CREATE TYPE user_role          AS ENUM ('customer', 'admin');

CREATE TYPE document_type      AS ENUM ('dni', 'nie', 'passport');

CREATE TYPE fuel_type          AS ENUM ('gasoline', 'diesel', 'electric');

CREATE TYPE transmission_type  AS ENUM ('manual', 'automatic');

CREATE TYPE reservation_status AS ENUM ('pending', 'confirmed', 'in_progress', 'completed', 'cancelled');

CREATE TYPE payment_type       AS ENUM ('rental', 'deposit', 'deposit_refund');

CREATE TYPE payment_status     AS ENUM ('pending', 'succeeded', 'failed');

CREATE TYPE email_status       AS ENUM ('sent', 'failed');

-- 2. USERS (usuarios)


CREATE TABLE users (
    id                     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email                  VARCHAR(255) NOT NULL UNIQUE,
    password_hash          VARCHAR(255) NOT NULL,
    role                   user_role    NOT NULL DEFAULT 'customer',
    first_name             VARCHAR(100) NOT NULL,
    last_name              VARCHAR(150) NOT NULL,
    document_type          document_type,
    document_number        VARCHAR(30),
    driving_license_number VARCHAR(30),
    driving_license_expiry DATE,
    birth_date             DATE,
    phone                  VARCHAR(20),
    address                VARCHAR(255),
    is_active              BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at             TIMESTAMPTZ  NOT NULL DEFAULT now(),

    CONSTRAINT uq_users_document UNIQUE (document_type, document_number),

-- clientes deben rellenar todo admin no
CONSTRAINT ck_users_customer_data CHECK (
        role = 'admin' OR (
            document_type          IS NOT NULL AND
            document_number        IS NOT NULL AND
            driving_license_number IS NOT NULL AND
            driving_license_expiry IS NOT NULL AND
            birth_date             IS NOT NULL AND
            phone                  IS NOT NULL AND
            address                IS NOT NULL
        )
    )
);

-- 3. BRANCHES sucursales
CREATE TABLE branches (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    postal_code VARCHAR(10) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    opening_time TIME NOT NULL,
    closing_time TIME NOT NULL,
    latitude NUMERIC(9, 6) CHECK (latitude BETWEEN -90 AND 90),
    longitude NUMERIC(9, 6) CHECK (
        longitude BETWEEN -180 AND 180
    ),
    CONSTRAINT ck_branches_hours CHECK (closing_time > opening_time)
);

-- 4. FLOTA
--    car_categories caterogias
--    car_models     modelo
--    cars           coche fisico
CREATE TABLE car_categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE car_models (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    car_category_id BIGINT NOT NULL REFERENCES car_categories (id),
    brand VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    fuel fuel_type NOT NULL,
    transmission transmission_type NOT NULL,
    seats SMALLINT NOT NULL CHECK (seats > 0),
    trunk_capacity_liters INTEGER NOT NULL CHECK (trunk_capacity_liters > 0),
    daily_price NUMERIC(10, 2) NOT NULL CHECK (daily_price >= 0),
    deposit_amount NUMERIC(10, 2) NOT NULL CHECK (deposit_amount >= 0),
    image_url VARCHAR(500), -- foto del modelo
    CONSTRAINT uq_car_models_brand_name UNIQUE (brand, name)
);

CREATE TABLE cars (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    car_model_id BIGINT NOT NULL REFERENCES car_models (id),
    branch_id BIGINT NOT NULL REFERENCES branches (id), -- sucursal donde está ahora
    license_plate VARCHAR(15) NOT NULL UNIQUE,
    color VARCHAR(30) NOT NULL,
    year SMALLINT NOT NULL CHECK (year >= 1990),
    mileage_km INTEGER NOT NULL DEFAULT 0 CHECK (mileage_km >= 0),
    is_available BOOLEAN NOT NULL DEFAULT TRUE -- FALSE = en el taller o retirado, no se puede alquilar
);

-- 5. RESERVATIONS


CREATE TABLE reservations (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id          BIGINT             NOT NULL REFERENCES users (id),
    car_id           BIGINT             NOT NULL REFERENCES cars (id),
    pickup_branch_id BIGINT             NOT NULL REFERENCES branches (id),
    return_branch_id BIGINT             NOT NULL REFERENCES branches (id),
    pickup_at        TIMESTAMPTZ        NOT NULL,
    return_at        TIMESTAMPTZ        NOT NULL,
    status           reservation_status NOT NULL DEFAULT 'pending',
    total_price      NUMERIC(10, 2)     NOT NULL CHECK (total_price >= 0),     -- precio acordado al reservar
    created_at       TIMESTAMPTZ        NOT NULL DEFAULT now(),

    CONSTRAINT ck_reservations_dates CHECK (return_at > pickup_at),

--  mismo coche no puede estar en dos reservas activas a la vez
CONSTRAINT ex_reservations_no_overlap
        EXCLUDE USING gist (
            car_id WITH =,
            tstzrange(pickup_at, return_at) WITH &&
        )
        WHERE (status <> 'cancelled')
);

-- 6. PAYMENTS DEMO IDEA EXTRA PARA IMPLEMENTAR
CREATE TABLE payments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reservation_id BIGINT NOT NULL REFERENCES reservations (id),
    type payment_type NOT NULL,
    amount NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    status payment_status NOT NULL DEFAULT 'pending',
    card_last4 CHAR(4) CHECK (card_last4 ~ '^[0-9]{4}$'), -- regex
    provider_reference VARCHAR(100) UNIQUE, -- id que da la pasarela de pago
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 7. EMAIL_LOGS DEMO IDEA EXTRA PARA IMPLEMENTAR
CREATE TABLE email_logs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users (id),
    reservation_id BIGINT REFERENCES reservations (id),
    subject VARCHAR(255) NOT NULL,
    status email_status NOT NULL,
    sent_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 8. ÍNDICES  DE LAS CLAVES FORANEAS QUE MÁS BUSCAREMOS

CREATE INDEX idx_car_models_category ON car_models (car_category_id);

CREATE INDEX idx_cars_model ON cars (car_model_id);

CREATE INDEX idx_cars_branch ON cars (branch_id);

CREATE INDEX idx_reservations_user ON reservations (user_id);

CREATE INDEX idx_reservations_car ON reservations (car_id);

CREATE INDEX idx_payments_reservation ON payments (reservation_id);