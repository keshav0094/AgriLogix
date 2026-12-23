CREATE DATABASE IF NOT EXISTS agrilogix_db;
USE agrilogix_db;

CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uk_users_email (email),
    CONSTRAINT chk_users_role CHECK (role IN ('FARMER', 'BUYER', 'DRIVER'))
);

CREATE TABLE IF NOT EXISTS listings (
    listing_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    farmer_id BIGINT UNSIGNED NOT NULL,
    crop_name VARCHAR(50) NOT NULL,
    quantity_quintals DECIMAL(10, 2) NOT NULL,
    price_per_quintal DECIMAL(10, 2) NOT NULL,
    latitude DECIMAL(9, 6) NOT NULL,
    longitude DECIMAL(9, 6) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (listing_id),
    CONSTRAINT fk_listings_farmer FOREIGN KEY (farmer_id) REFERENCES users (user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS transactions (
    transaction_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    buyer_id BIGINT UNSIGNED NOT NULL,
    listing_id BIGINT UNSIGNED NOT NULL,
    total_amount DECIMAL(12, 2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'LOCKED',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (transaction_id),
    CONSTRAINT fk_transactions_buyer FOREIGN KEY (buyer_id) REFERENCES users (user_id),
    CONSTRAINT fk_transactions_listing FOREIGN KEY (listing_id) REFERENCES listings (listing_id),
    CONSTRAINT chk_transactions_status CHECK (status IN ('PENDING', 'LOCKED', 'RELEASED', 'CANCELLED'))
);

CREATE TABLE IF NOT EXISTS routes (
    route_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    truck_capacity_quintals DECIMAL(10, 2),
    total_distance_km DECIMAL(10, 2),
    co2_saved_kg DECIMAL(10, 2),
    waypoint_sequence JSON NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (route_id)
);
