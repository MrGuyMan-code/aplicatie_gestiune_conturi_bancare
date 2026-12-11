-- ============================================================
-- SCRIPT COMPLET: ȘTERGE TOT, RECREEAZĂ SCHEMA, POPULEAZĂ
-- (include toate cele 3 seed-uri: bază + clienți noi + tranzacții)
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;
START TRANSACTION;

DROP TABLE IF EXISTS ledger_entries;
DROP TABLE IF EXISTS transactions_hot;
DROP TABLE IF EXISTS transactions_cold;
DROP TABLE IF EXISTS account_balance_snapshots;
DROP TABLE IF EXISTS users_app;
DROP TABLE IF EXISTS contacte;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS clienti;
DROP TABLE IF EXISTS persoane_juridice;
DROP TABLE IF EXISTS persoane_fizice;
DROP TABLE IF EXISTS metode_contact;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- CREAREA SCHEMEI
-- ============================================================

CREATE TABLE persoane_fizice (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nume VARCHAR(50) NOT NULL,
    prenume VARCHAR(50) NOT NULL,
    cnp CHAR(13) NOT NULL,
    adresa VARCHAR(255) NULL,
    data_nasterii DATE NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_pf_cnp (cnp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE persoane_juridice (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    denumire VARCHAR(255) NOT NULL,
    cui VARCHAR(20) NOT NULL,
    adresa VARCHAR(255) NULL,
    reprezentant_id BIGINT UNSIGNED NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_pj_cui (cui),
    CONSTRAINT fk_pj_reprezentant FOREIGN KEY (reprezentant_id) REFERENCES persoane_fizice(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE metode_contact (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    cod VARCHAR(20) NOT NULL,
    descriere VARCHAR(100) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_metode_cod (cod)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE clienti (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    client_code VARCHAR(32) NOT NULL,
    tip_client VARCHAR(10) NOT NULL,
    persoana_fizica_id BIGINT UNSIGNED NULL,
    persoana_juridica_id BIGINT UNSIGNED NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_clienti_code (client_code),
    CONSTRAINT fk_clienti_pf FOREIGN KEY (persoana_fizica_id) REFERENCES persoane_fizice(id) ON DELETE RESTRICT,
    CONSTRAINT fk_clienti_pj FOREIGN KEY (persoana_juridica_id) REFERENCES persoane_juridice(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE contacte (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    client_id BIGINT UNSIGNED NOT NULL,
    metoda_contact_id BIGINT UNSIGNED NOT NULL,
    element_contact VARCHAR(255) NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_contacte_client FOREIGN KEY (client_id) REFERENCES clienti(id) ON DELETE CASCADE,
    CONSTRAINT fk_contacte_metoda FOREIGN KEY (metoda_contact_id) REFERENCES metode_contact(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE accounts (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    iban VARCHAR(34) NOT NULL,
    client_id BIGINT UNSIGNED NULL,
    account_type VARCHAR(16) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'RON',
    balance DECIMAL(20,4) NOT NULL DEFAULT 0.0000,
    status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE',
    opened_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    closed_at DATETIME(6) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_accounts_iban (iban),
    CONSTRAINT fk_accounts_client FOREIGN KEY (client_id) REFERENCES clienti(id) ON DELETE RESTRICT,
    CONSTRAINT chk_accounts_type CHECK (account_type IN ('CURRENT', 'SAVINGS', 'CREDIT', 'INTERNAL')),
    CONSTRAINT chk_accounts_balance CHECK (balance >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE transactions_cold (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    transaction_ref VARCHAR(64) NOT NULL,
    transaction_type VARCHAR(16) NOT NULL,
    amount DECIMAL(20,4) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'RON',
    source_account_id BIGINT UNSIGNED NULL,
    target_account_id BIGINT UNSIGNED NULL,
    description TEXT NULL,
    entry_datetime DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    value_date DATE NOT NULL,
    idempotency_key VARCHAR(64) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_transactions_cold_ref (transaction_ref),
    UNIQUE KEY uq_transactions_cold_idempotency (idempotency_key),
    CONSTRAINT fk_transactions_cold_source FOREIGN KEY (source_account_id) REFERENCES accounts(id) ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_cold_target FOREIGN KEY (target_account_id) REFERENCES accounts(id) ON DELETE RESTRICT,
    CONSTRAINT chk_transactions_cold_type CHECK (transaction_type IN ('TRF', 'DEP_CASH', 'WDR_CASH', 'DEP_ATM', 'WDR_ATM', 'FEE', 'INT', 'REV')),
    CONSTRAINT chk_transactions_cold_amount CHECK (amount > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE transactions_hot (
    transaction_id BIGINT UNSIGNED NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'PENDING',
    posting_datetime DATETIME(6) NULL,
    failure_reason VARCHAR(255) NULL,
    reversed_by_transaction_id BIGINT UNSIGNED NULL,
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (transaction_id),
    CONSTRAINT fk_transactions_hot_cold FOREIGN KEY (transaction_id) REFERENCES transactions_cold(id) ON DELETE RESTRICT,
    CONSTRAINT chk_transactions_hot_status CHECK (status IN ('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED', 'REVERSED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE ledger_entries (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    transaction_id BIGINT UNSIGNED NOT NULL,
    account_id BIGINT UNSIGNED NOT NULL,
    amount DECIMAL(20,4) NOT NULL,
    entry_type VARCHAR(8) NOT NULL,
    currency CHAR(3) NOT NULL,
    deleted TINYINT(1) NOT NULL DEFAULT 0,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    CONSTRAINT fk_ledger_transaction FOREIGN KEY (transaction_id) REFERENCES transactions_cold(id) ON DELETE RESTRICT,
    CONSTRAINT fk_ledger_account FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE RESTRICT,
    CONSTRAINT chk_ledger_entry_type CHECK (entry_type IN ('DEBIT', 'CREDIT')),
    CONSTRAINT chk_ledger_amount_nonzero CHECK (amount <> 0),
    CONSTRAINT chk_ledger_amount_sign CHECK ((entry_type = 'DEBIT' AND amount < 0) OR (entry_type = 'CREDIT' AND amount > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE users_app (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    client_id BIGINT UNSIGNED NULL,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE',
    role VARCHAR(16) NOT NULL DEFAULT 'CLIENT',
    last_login_at DATETIME(6) NULL,
    failed_login_count INT UNSIGNED NOT NULL DEFAULT 0,
    locked_until DATETIME(6) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_email (email),
    UNIQUE KEY uq_users_client (client_id),
    CONSTRAINT fk_users_client FOREIGN KEY (client_id) REFERENCES clienti(id) ON DELETE RESTRICT,
    CONSTRAINT chk_users_status CHECK (status IN ('ACTIVE', 'BLOCKED', 'CLOSED')),
    CONSTRAINT chk_users_role CHECK (role IN ('CLIENT', 'ADMIN', 'OPERATOR'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE account_balance_snapshots (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    account_id BIGINT UNSIGNED NOT NULL,
    snapshot_datetime DATETIME(6) NOT NULL,
    snapshot_type VARCHAR(16) NOT NULL DEFAULT 'DAILY',
    balance DECIMAL(20,4) NOT NULL,
    currency CHAR(3) NOT NULL,
    last_ledger_entry_id BIGINT UNSIGNED NULL,
    last_ledger_created_at DATETIME(6) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_abs_account_date_type (account_id, snapshot_datetime, snapshot_type),
    CONSTRAINT fk_abs_account FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- SEED 1: DATELE DE BAZĂ (Ion, Tech Solutions, Admin, Conturi interne)
-- ============================================================

-- 1. Persoane fizice
INSERT INTO persoane_fizice (id, nume, prenume, cnp, adresa, data_nasterii) VALUES
(1, 'Popescu', 'Ion', '1900101123456', 'Str. Victoriei 10, Bucuresti', '1990-01-01'),
(2, 'Ionescu', 'Maria', '2850505123456', 'Str. Florilor 12, Cluj-Napoca', '1985-05-05'),
(3, 'Georgescu', 'Andrei', '1920303123457', 'Bd. Republicii 3, Timisoara', '1992-03-03'),
(4, 'Dumitrescu', 'Elena', '1980707123458', 'Str. Mihai Viteazu 8, Iasi', '1998-07-07');

-- 2. Persoane juridice
INSERT INTO persoane_juridice (id, denumire, cui, adresa, reprezentant_id) VALUES
(1, 'Tech Solutions SRL', 'RO12345678', 'Bd. Unirii 5, Bucuresti', 1),
(2, 'Global Logistics SRL', 'RO87654321', 'Str. Portului 1, Constanta', 2),
(3, 'Creative Studio SA', 'RO11223344', 'Bd. Unirii 15, Bucuresti', 3),
(4, 'AgroTech SRL', 'RO55667788', 'Str. Campului 5, Brasov', 4);

-- 3. Clienți
INSERT INTO clienti (id, client_code, tip_client, persoana_fizica_id, persoana_juridica_id, status) VALUES
(1, 'CLI-001', 'FIZIC', 1, NULL, 'ACTIVE'),
(2, 'CLI-002', 'JURIDIC', NULL, 1, 'ACTIVE'),
(3, 'CLI-003', 'FIZIC', 2, NULL, 'ACTIVE'),
(4, 'CLI-004', 'FIZIC', 3, NULL, 'ACTIVE'),
(5, 'CLI-005', 'FIZIC', 4, NULL, 'ACTIVE'),
(6, 'CLI-006', 'JURIDIC', NULL, 2, 'ACTIVE'),
(7, 'CLI-007', 'JURIDIC', NULL, 3, 'ACTIVE'),
(8, 'CLI-008', 'JURIDIC', NULL, 4, 'ACTIVE');

-- 4. Conturi clienți
INSERT INTO accounts (id, iban, client_id, account_type, currency, balance, status) VALUES
(1, 'RO49AAAA1B31007593840000', 1, 'CURRENT', 'RON', 0, 'ACTIVE'),
(2, 'RO12BBBB2C42008604951111', 1, 'SAVINGS', 'EUR', 0, 'ACTIVE'),
(3, 'RO88CCCC3D53009715062222', 2, 'CURRENT', 'RON', 0, 'ACTIVE'),
(6, 'RO11MARIA000000000000001', 3, 'CURRENT', 'RON', 0, 'ACTIVE'),
(7, 'RO22MARIA000000000000002', 3, 'SAVINGS', 'EUR', 0, 'ACTIVE'),
(8, 'RO33ANDREI000000000000003', 4, 'CURRENT', 'RON', 0, 'ACTIVE'),
(9, 'RO44ELENA0000000000000004', 5, 'CURRENT', 'RON', 0, 'ACTIVE'),
(10, 'RO55ELENA0000000000000005', 5, 'SAVINGS', 'EUR', 0, 'ACTIVE'),
(11, 'RO66GLOBAL000000000000006', 6, 'CURRENT', 'RON', 0, 'ACTIVE'),
(12, 'RO77CREATIVE000000000007', 7, 'CURRENT', 'RON', 0, 'ACTIVE'),
(13, 'RO88CREATIVE000000000008', 7, 'SAVINGS', 'EUR', 0, 'ACTIVE'),
(14, 'RO99AGRO0000000000000009', 8, 'CURRENT', 'RON', 0, 'ACTIVE');

-- 5. Conturi interne (Casierie RON/EUR + ATM RON/EUR)
INSERT INTO accounts (id, iban, client_id, account_type, currency, balance, status) VALUES
(4, 'RO99BANK0000000000000001', NULL, 'INTERNAL', 'RON', 1000000, 'ACTIVE'),
(5, 'RO99BANK0000000000000002', NULL, 'INTERNAL', 'EUR', 100000, 'ACTIVE'),
(15, 'RO99BANKATM000000000000001', NULL, 'INTERNAL', 'RON', 100000, 'ACTIVE'),
(16, 'RO99BANKATM000000000000002', NULL, 'INTERNAL', 'EUR', 100000, 'ACTIVE');

-- 6. Utilizatori
INSERT INTO users_app (id, client_id, email, password_hash, status, role) VALUES
(1, 1, 'ion.popescu@email.com', '$2a$12$vJkIJeJJnPOlBtFUr3Ws7u3icF.6aEPjUut8CzalZSXfKH4hL7.JG', 'ACTIVE', 'CLIENT'),
(2, 2, 'contact@techsolutions.ro', '$2a$12$vJkIJeJJnPOlBtFUr3Ws7u3icF.6aEPjUut8CzalZSXfKH4hL7.JG', 'ACTIVE', 'CLIENT'),
(3, NULL, 'admin@banca.ro', '$2a$12$vJkIJeJJnPOlBtFUr3Ws7u3icF.6aEPjUut8CzalZSXfKH4hL7.JG', 'ACTIVE', 'ADMIN'),
(4, 4, 'andrei.georgescu@email.com', '$2a$12$vJkIJeJJnPOlBtFUr3Ws7u3icF.6aEPjUut8CzalZSXfKH4hL7.JG', 'ACTIVE', 'CLIENT'),
(5, 5, 'elena.dumitrescu@email.com', '$2a$12$vJkIJeJJnPOlBtFUr3Ws7u3icF.6aEPjUut8CzalZSXfKH4hL7.JG', 'ACTIVE', 'CLIENT'),
(6, 6, 'contact@globallogistics.ro', '$2a$12$vJkIJeJJnPOlBtFUr3Ws7u3icF.6aEPjUut8CzalZSXfKH4hL7.JG', 'ACTIVE', 'CLIENT'),
(7, 7, 'office@creativestudio.ro', '$2a$12$vJkIJeJJnPOlBtFUr3Ws7u3icF.6aEPjUut8CzalZSXfKH4hL7.JG', 'ACTIVE', 'CLIENT'),
(8, 8, 'contact@agrotech.ro', '$2a$12$vJkIJeJJnPOlBtFUr3Ws7u3icF.6aEPjUut8CzalZSXfKH4hL7.JG', 'ACTIVE', 'CLIENT');

-- 7. Metode de contact
INSERT INTO metode_contact (id, cod, descriere) VALUES
(1, 'EMAIL', 'Adresă de email'),
(2, 'TELEFON', 'Număr de telefon'),
(3, 'FAX', 'Număr de fax'),
(4, 'ADRESA', 'Adresă poștală');

-- 8. Contacte
INSERT INTO contacte (client_id, metoda_contact_id, element_contact) VALUES
(1, 1, 'ion.popescu@email.com'),
(1, 2, '+40712345678'),
(2, 1, 'contact@techsolutions.ro'),
(3, 1, 'maria.ionescu@email.com'),
(3, 2, '+40722334455'),
(4, 1, 'andrei.georgescu@email.com'),
(5, 1, 'elena.dumitrescu@email.com'),
(5, 2, '+40733445566'),
(6, 1, 'contact@globallogistics.ro'),
(7, 1, 'office@creativestudio.ro'),
(8, 1, 'contact@agrotech.ro');

-- ============================================================
-- SEED 2: DEPUNERI INIȚIALE (toate conturile primesc bani)
-- ============================================================

-- Ion Popescu RON (cont 1): 1500.50 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0001', 'DEP_CASH', 1500.50, 'RON', 4, 1, 'Depunere initiala numerar', NOW(), CURDATE(), NOW());
SET @tx1 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx1, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx1, 4, -1500.50, 'DEBIT', 'RON', 0, NOW()),
(@tx1, 1, 1500.50, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 1500.50 WHERE id = 4;
UPDATE accounts SET balance = balance + 1500.50 WHERE id = 1;

-- Ion Popescu EUR (cont 2): 320.00 EUR
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0002', 'DEP_CASH', 320.00, 'EUR', 5, 2, 'Depunere initiala numerar EUR', NOW(), CURDATE(), NOW());
SET @tx2 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx2, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx2, 5, -320.00, 'DEBIT', 'EUR', 0, NOW()),
(@tx2, 2, 320.00, 'CREDIT', 'EUR', 0, NOW());
UPDATE accounts SET balance = balance - 320.00 WHERE id = 5;
UPDATE accounts SET balance = balance + 320.00 WHERE id = 2;

-- Tech Solutions RON (cont 3): 5000.00 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0003', 'DEP_CASH', 5000.00, 'RON', 4, 3, 'Depunere initiala numerar', NOW(), CURDATE(), NOW());
SET @tx3 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx3, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx3, 4, -5000.00, 'DEBIT', 'RON', 0, NOW()),
(@tx3, 3, 5000.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 5000.00 WHERE id = 4;
UPDATE accounts SET balance = balance + 5000.00 WHERE id = 3;

-- Maria Ionescu RON (cont 6): 2000 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0004', 'DEP_CASH', 2000.00, 'RON', 4, 6, 'Depunere initiala numerar', NOW(), CURDATE(), NOW());
SET @tx4 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx4, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx4, 4, -2000.00, 'DEBIT', 'RON', 0, NOW()),
(@tx4, 6, 2000.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 2000.00 WHERE id = 4;
UPDATE accounts SET balance = balance + 2000.00 WHERE id = 6;

-- Maria Ionescu EUR (cont 7): 500 EUR
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0005', 'DEP_CASH', 500.00, 'EUR', 5, 7, 'Depunere initiala numerar EUR', NOW(), CURDATE(), NOW());
SET @tx5 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx5, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx5, 5, -500.00, 'DEBIT', 'EUR', 0, NOW()),
(@tx5, 7, 500.00, 'CREDIT', 'EUR', 0, NOW());
UPDATE accounts SET balance = balance - 500.00 WHERE id = 5;
UPDATE accounts SET balance = balance + 500.00 WHERE id = 7;

-- Andrei Georgescu (cont 8): 1200 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0006', 'DEP_CASH', 1200.00, 'RON', 4, 8, 'Depunere initiala numerar', NOW(), CURDATE(), NOW());
SET @tx6 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx6, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx6, 4, -1200.00, 'DEBIT', 'RON', 0, NOW()),
(@tx6, 8, 1200.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 1200.00 WHERE id = 4;
UPDATE accounts SET balance = balance + 1200.00 WHERE id = 8;

-- Elena Dumitrescu RON (cont 9): 3000 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0007', 'DEP_CASH', 3000.00, 'RON', 4, 9, 'Depunere initiala numerar', NOW(), CURDATE(), NOW());
SET @tx7 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx7, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx7, 4, -3000.00, 'DEBIT', 'RON', 0, NOW()),
(@tx7, 9, 3000.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 3000.00 WHERE id = 4;
UPDATE accounts SET balance = balance + 3000.00 WHERE id = 9;

-- Elena Dumitrescu EUR (cont 10): 800 EUR
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0008', 'DEP_CASH', 800.00, 'EUR', 5, 10, 'Depunere initiala numerar EUR', NOW(), CURDATE(), NOW());
SET @tx8 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx8, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx8, 5, -800.00, 'DEBIT', 'EUR', 0, NOW()),
(@tx8, 10, 800.00, 'CREDIT', 'EUR', 0, NOW());
UPDATE accounts SET balance = balance - 800.00 WHERE id = 5;
UPDATE accounts SET balance = balance + 800.00 WHERE id = 10;

-- Global Logistics (cont 11): 15000 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0009', 'DEP_CASH', 15000.00, 'RON', 4, 11, 'Depunere initiala numerar', NOW(), CURDATE(), NOW());
SET @tx9 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx9, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx9, 4, -15000.00, 'DEBIT', 'RON', 0, NOW()),
(@tx9, 11, 15000.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 15000.00 WHERE id = 4;
UPDATE accounts SET balance = balance + 15000.00 WHERE id = 11;

-- Creative Studio RON (cont 12): 8000 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0010', 'DEP_CASH', 8000.00, 'RON', 4, 12, 'Depunere initiala numerar', NOW(), CURDATE(), NOW());
SET @tx10 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx10, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx10, 4, -8000.00, 'DEBIT', 'RON', 0, NOW()),
(@tx10, 12, 8000.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 8000.00 WHERE id = 4;
UPDATE accounts SET balance = balance + 8000.00 WHERE id = 12;

-- Creative Studio EUR (cont 13): 2000 EUR
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0011', 'DEP_CASH', 2000.00, 'EUR', 5, 13, 'Depunere initiala numerar EUR', NOW(), CURDATE(), NOW());
SET @tx11 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx11, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx11, 5, -2000.00, 'DEBIT', 'EUR', 0, NOW()),
(@tx11, 13, 2000.00, 'CREDIT', 'EUR', 0, NOW());
UPDATE accounts SET balance = balance - 2000.00 WHERE id = 5;
UPDATE accounts SET balance = balance + 2000.00 WHERE id = 13;

-- AgroTech (cont 14): 12000 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-DEP-20261210-0012', 'DEP_CASH', 12000.00, 'RON', 4, 14, 'Depunere initiala numerar', NOW(), CURDATE(), NOW());
SET @tx12 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx12, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx12, 4, -12000.00, 'DEBIT', 'RON', 0, NOW()),
(@tx12, 14, 12000.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 12000.00 WHERE id = 4;
UPDATE accounts SET balance = balance + 12000.00 WHERE id = 14;

-- ============================================================
-- SEED 3: TRANSFERURI ÎNTRE CLIENȚI
-- ============================================================

-- Ion Popescu (cont 1) -> Maria Ionescu (cont 6), 200 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-TRF-20261210-0013', 'TRF', 200.00, 'RON', 1, 6, 'Plata servicii', NOW(), CURDATE(), NOW());
SET @tx13 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx13, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx13, 1, -200.00, 'DEBIT', 'RON', 0, NOW()),
(@tx13, 6, 200.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 200.00 WHERE id = 1;
UPDATE accounts SET balance = balance + 200.00 WHERE id = 6;

-- Maria Ionescu (cont 6) -> Andrei Georgescu (cont 8), 300 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-TRF-20261210-0014', 'TRF', 300.00, 'RON', 6, 8, 'Transfer cadou', NOW(), CURDATE(), NOW());
SET @tx14 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx14, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx14, 6, -300.00, 'DEBIT', 'RON', 0, NOW()),
(@tx14, 8, 300.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 300.00 WHERE id = 6;
UPDATE accounts SET balance = balance + 300.00 WHERE id = 8;

-- Global Logistics (cont 11) -> Creative Studio (cont 12), 5000 RON
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-TRF-20261210-0015', 'TRF', 5000.00, 'RON', 11, 12, 'Plata factura', NOW(), CURDATE(), NOW());
SET @tx15 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx15, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx15, 11, -5000.00, 'DEBIT', 'RON', 0, NOW()),
(@tx15, 12, 5000.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 5000.00 WHERE id = 11;
UPDATE accounts SET balance = balance + 5000.00 WHERE id = 12;

-- ============================================================
-- RETRAGERE NUMERAR ATM
-- ============================================================
-- Elena Dumitrescu (cont 9) retrage 500 RON de la ATM (cont 4)
INSERT INTO transactions_cold (transaction_ref, transaction_type, amount, currency, source_account_id, target_account_id, description, entry_datetime, value_date, created_at)
VALUES ('BANK-WDR-20261210-0016', 'WDR_ATM', 500.00, 'RON', 9, 4, 'Retragere numerar ATM', NOW(), CURDATE(), NOW());
SET @tx16 = LAST_INSERT_ID();
INSERT INTO transactions_hot (transaction_id, status, posting_datetime, updated_at) VALUES (@tx16, 'COMPLETED', NOW(), NOW());
INSERT INTO ledger_entries (transaction_id, account_id, amount, entry_type, currency, deleted, created_at) VALUES
(@tx16, 9, -500.00, 'DEBIT', 'RON', 0, NOW()),
(@tx16, 4, 500.00, 'CREDIT', 'RON', 0, NOW());
UPDATE accounts SET balance = balance - 500.00 WHERE id = 9;
UPDATE accounts SET balance = balance + 500.00 WHERE id = 4;

-- ============================================================
-- COMMIT
-- ============================================================
COMMIT;