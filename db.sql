-- Database Schema for Accounting & Project Management System
-- Generated based on codebase analysis
-- Dialect: MySQL / MariaDB

-- -----------------------------------------------------------------------------
-- Users & Authentication
-- -----------------------------------------------------------------------------

-- Users table
-- Stores system users with their roles and authentication details
CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(36) PRIMARY KEY,
    username VARCHAR(255) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL CHECK (role IN ('manager', 'accountant', 'employee')),
    active TINYINT(1) NOT NULL DEFAULT 1,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sessions table
-- Stores active user sessions
CREATE TABLE IF NOT EXISTS sessions (
    token VARCHAR(255) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sessions_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- General Accounting
-- -----------------------------------------------------------------------------

-- Transactions table
-- Records all financial transactions (revenue, expense, salaries)
CREATE TABLE IF NOT EXISTS transactions (
    id VARCHAR(36) PRIMARY KEY,
    date DATE NOT NULL,
    type VARCHAR(50) NOT NULL CHECK (type IN ('revenue', 'expense', 'salaries')),
    description TEXT NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    approved TINYINT(1) NOT NULL DEFAULT 0,
    created_by VARCHAR(36) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transactions_user FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Index for reporting by date and type
CREATE INDEX idx_transactions_date_type ON transactions(date, type);

-- -----------------------------------------------------------------------------
-- Inventory Management
-- -----------------------------------------------------------------------------

-- Inventory Items table
-- Stores catalog of inventory items
CREATE TABLE IF NOT EXISTS inventory_items (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    quantity DECIMAL(15, 2) NOT NULL DEFAULT 0,
    unit VARCHAR(50) NOT NULL,
    min DECIMAL(15, 2) NOT NULL DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Inventory Movements table
-- Tracks stock in/out movements
CREATE TABLE IF NOT EXISTS inventory_movements (
    id VARCHAR(36) PRIMARY KEY,
    item_id VARCHAR(36) NOT NULL,
    kind VARCHAR(10) NOT NULL CHECK (kind IN ('in', 'out')),
    qty DECIMAL(15, 2) NOT NULL,
    unit_price DECIMAL(15, 2) NOT NULL,
    total DECIMAL(15, 2) NOT NULL,
    party VARCHAR(255) NOT NULL COMMENT 'Supplier or Project Name',
    date DATE NOT NULL,
    created_by VARCHAR(36) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_movements_item FOREIGN KEY (item_id) REFERENCES inventory_items(id) ON DELETE CASCADE,
    CONSTRAINT fk_movements_user FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Index for tracking item history
CREATE INDEX idx_movements_item_date ON inventory_movements(item_id, date);

-- -----------------------------------------------------------------------------
-- Project Management
-- -----------------------------------------------------------------------------

-- Projects table
-- Stores construction project details
CREATE TABLE IF NOT EXISTS projects (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    location VARCHAR(255) NOT NULL,
    floors INT NOT NULL DEFAULT 0,
    units INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Project Costs table
-- Tracks expenses specific to a project
CREATE TABLE IF NOT EXISTS project_costs (
    id VARCHAR(36) PRIMARY KEY,
    project_id VARCHAR(36) NOT NULL,
    type VARCHAR(50) NOT NULL CHECK (type IN ('construction', 'operation', 'expense', 'other')),
    amount DECIMAL(15, 2) NOT NULL,
    date DATE NOT NULL,
    note TEXT,
    created_by VARCHAR(36) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_costs_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    CONSTRAINT fk_costs_user FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Index for project cost reporting
CREATE INDEX idx_project_costs_project_date ON project_costs(project_id, date);

-- Project Sales table
-- Records sales of project units
CREATE TABLE IF NOT EXISTS project_sales (
    id VARCHAR(36) PRIMARY KEY,
    project_id VARCHAR(36) NOT NULL,
    unit_no VARCHAR(50) NOT NULL,
    buyer VARCHAR(255) NOT NULL,
    price DECIMAL(15, 2) NOT NULL,
    date DATE NOT NULL,
    terms TEXT,
    area VARCHAR(50),
    payment_method VARCHAR(50),
    created_by VARCHAR(36) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sales_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    CONSTRAINT fk_sales_user FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- Installments & Payments
-- -----------------------------------------------------------------------------

-- Project Installments table
-- Tracks scheduled payments for project sales
CREATE TABLE IF NOT EXISTS project_installments (
    id VARCHAR(36) PRIMARY KEY,
    project_id VARCHAR(36) NOT NULL,
    sale_id VARCHAR(36) NOT NULL,
    unit_no VARCHAR(50) NOT NULL,
    buyer VARCHAR(255) NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    due_date DATE NOT NULL,
    paid TINYINT(1) NOT NULL DEFAULT 0,
    paid_at TIMESTAMP NULL,
    CONSTRAINT fk_installments_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    CONSTRAINT fk_installments_sale FOREIGN KEY (sale_id) REFERENCES project_sales(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Index for finding due installments
CREATE INDEX idx_installments_due_paid ON project_installments(paid, due_date);

-- Installment Reminders table
-- Log of reminders sent for installments
CREATE TABLE IF NOT EXISTS installment_reminders (
    id VARCHAR(36) PRIMARY KEY,
    installment_id VARCHAR(36) NOT NULL,
    note TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reminders_installment FOREIGN KEY (installment_id) REFERENCES project_installments(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
