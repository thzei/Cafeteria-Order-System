-- ============================================================================
-- Cafeteria Order System — Auth Module SQL (Team Edler)
-- Shared users table inside cafeteria_db for all user roles.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS cafeteria_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE cafeteria_db;

CREATE TABLE IF NOT EXISTS users (
    user_id        VARCHAR(36)  NOT NULL,
    username       VARCHAR(60)  NOT NULL,
    email          VARCHAR(120) NOT NULL,
    phone_no       VARCHAR(30)  DEFAULT NULL,
    password       VARCHAR(255) NOT NULL,
    role           VARCHAR(20)  NOT NULL DEFAULT 'CUSTOMER',
    account_status VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE',
    is_verified    TINYINT(1)   NOT NULL DEFAULT 0,
    created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_username (username),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
