-- =====================================================================
-- Commodity Product Onboarding QA: LME Aluminium futures
-- Stage 1: Static data (products) and trade capture (trades)
--
-- The desk already trades LME copper and NYMEX crude oil.
-- It is onboarding LME aluminium (product code AH).
--
-- This data contains PLANTED DEFECTS, the kind a QA analyst would
-- find in a test environment. Your job is to write SQL checks that
-- find them. The Jira tests NPO-2 to NPO-6 and NPO-18 to NPO-24
-- describe what "correct" looks like.
--
-- Run this whole file once in DB Browser: Execute SQL tab, paste, run.
-- =====================================================================

DROP TABLE IF EXISTS trades;
DROP TABLE IF EXISTS product_mappings;
DROP TABLE IF EXISTS products;

-- ---------------------------------------------------------------------
-- products: the static data set up in the trading system (ETRM)
-- ---------------------------------------------------------------------
CREATE TABLE products (
    product_code     TEXT PRIMARY KEY,   -- e.g. AH = LME aluminium
    product_name     TEXT NOT NULL,
    exchange         TEXT NOT NULL,      -- LME or NYMEX
    lot_size         REAL NOT NULL,      -- size of one contract
    lot_unit         TEXT NOT NULL,      -- tonnes or barrels
    currency         TEXT NOT NULL,      -- price currency
    tick_size        REAL NOT NULL,      -- smallest price step for an outright
    settlement_type  TEXT NOT NULL,      -- PHYSICAL or CASH
    upi              TEXT                -- Unique Product Identifier, needed for UK EMIR
);

INSERT INTO products VALUES
('CA', 'LME Copper',          'LME',   25,   'tonnes',  'USD', 0.50, 'PHYSICAL', 'QZ0000000001'),
('CL', 'NYMEX WTI Crude Oil', 'NYMEX', 1000, 'barrels', 'USD', 0.01, 'PHYSICAL', 'QZ0000000002'),
('AH', 'LME Aluminium',       'LME',   25,   'tonnes',  'USD', 0.50, 'PHYSICAL', NULL);

-- ---------------------------------------------------------------------
-- product_mappings: is each product set up in each downstream system?
-- One row per product per system it has been mapped in.
-- ---------------------------------------------------------------------
CREATE TABLE product_mappings (
    product_code  TEXT NOT NULL,
    system        TEXT NOT NULL,   -- RISK, SETTLEMENTS, GL, REG_REPORTING
    PRIMARY KEY (product_code, system)
);

INSERT INTO product_mappings VALUES
('CA', 'RISK'), ('CA', 'SETTLEMENTS'), ('CA', 'GL'), ('CA', 'REG_REPORTING'),
('CL', 'RISK'), ('CL', 'SETTLEMENTS'), ('CL', 'GL'), ('CL', 'REG_REPORTING'),
('AH', 'RISK'), ('AH', 'SETTLEMENTS'),                 ('AH', 'REG_REPORTING');

-- ---------------------------------------------------------------------
-- trades: what the traders booked in the ETRM
-- quantity is in the product's lot_unit (tonnes for metals, barrels for crude)
-- carry_id links the two legs of a carry (buy one prompt, sell another)
-- external_ref is the ID the booking interface sends; it should be unique
-- ---------------------------------------------------------------------
CREATE TABLE trades (
    trade_id      TEXT PRIMARY KEY,
    external_ref  TEXT NOT NULL,
    version       INTEGER NOT NULL DEFAULT 1,
    carry_id      TEXT,
    trade_date    TEXT NOT NULL,   -- YYYY-MM-DD
    product_code  TEXT NOT NULL,
    direction     TEXT NOT NULL,   -- BUY or SELL
    lots          INTEGER NOT NULL,
    quantity      REAL NOT NULL,
    price         REAL NOT NULL,
    currency      TEXT NOT NULL,
    prompt_date   TEXT NOT NULL,   -- YYYY-MM-DD, when the contract is due
    counterparty  TEXT NOT NULL,
    status        TEXT NOT NULL    -- BOOKED, AMENDED, CANCELLED
);

INSERT INTO trades VALUES
-- Existing products (copper and crude)
('T1001', 'EXT-5001', 1, NULL, '2026-12-14', 'CA', 'BUY',  4,   100,   11250.00, 'USD', '2027-03-15', 'Broker A', 'BOOKED'),
('T1002', 'EXT-5002', 1, NULL, '2026-12-14', 'CA', 'SELL', 2,   50,    11300.50, 'USD', '2027-03-15', 'Broker B', 'BOOKED'),
('T1003', 'EXT-5003', 1, NULL, '2026-12-15', 'CL', 'BUY',  10,  10000, 71.42,    'USD', '2027-02-17', 'Broker C', 'BOOKED'),
('T1004', 'EXT-5004', 1, NULL, '2026-12-15', 'CL', 'SELL', 5,   5000,  71.55,    'USD', '2027-02-17', 'Broker C', 'BOOKED'),

-- New product: LME aluminium
('T2001', 'EXT-6001', 1, NULL,   '2026-12-16', 'AH', 'BUY',  4,  100, 2600.00, 'USD', '2027-03-16', 'Broker A', 'BOOKED'),
('T2002', 'EXT-6002', 1, NULL,   '2026-12-16', 'AH', 'SELL', 2,  50,  2650.00, 'USD', '2027-03-16', 'Broker B', 'BOOKED'),
('T2003', 'EXT-6003', 1, NULL,   '2026-12-16', 'AH', 'BUY',  1,  25,  2580.00, 'USD', '2026-12-18', 'Broker A', 'BOOKED'),
('T2004', 'EXT-6004', 2, NULL,   '2026-12-16', 'AH', 'BUY',  6,  150, 2600.00, 'USD', '2027-04-21', 'Broker A', 'AMENDED'),
('T2005', 'EXT-6005', 1, NULL,   '2026-12-16', 'AH', 'BUY',  1,  30,  2605.00, 'USD', '2027-03-16', 'Broker B', 'BOOKED'),
('T2006', 'EXT-6006', 1, NULL,   '2026-12-16', 'AH', 'BUY',  4,  90,  2602.50, 'USD', '2027-03-16', 'Broker A', 'BOOKED'),
('T2007', 'EXT-6007', 1, NULL,   '2026-12-16', 'AH', 'SELL', 2,  50,  2410.00, 'EUR', '2027-03-16', 'Broker B', 'BOOKED'),
('T2008', 'EXT-6008', 1, NULL,   '2026-12-16', 'AH', 'BUY',  1,  25,  2598.00, 'USD', '2026-12-10', 'Broker A', 'BOOKED'),
('T2009', 'EXT-6009', 1, NULL,   '2026-12-16', 'AH', 'BUY',  1,  25,  2601.00, 'USD', '2027-01-16', 'Broker A', 'BOOKED'),
('T2010', 'EXT-6010', 1, NULL,   '2026-12-16', 'AH', 'SELL', 1,  25,  2600.25, 'USD', '2027-03-16', 'Broker B', 'BOOKED'),
('T2011', 'EXT-6011', 1, NULL,   '2026-12-16', 'AH', 'BUY',  2,  50,  2900.00, 'USD', '2027-03-16', 'Broker A', 'BOOKED'),
('T2012', 'EXT-6012', 1, 'C001', '2026-12-16', 'AH', 'BUY',  10, 250, 2590.00, 'USD', '2026-12-18', 'Broker C', 'BOOKED'),
('T2013', 'EXT-6013', 1, 'C001', '2026-12-16', 'AH', 'SELL', 10, 250, 2612.37, 'USD', '2027-03-16', 'Broker C', 'BOOKED'),
('T2014', 'EXT-6014', 1, 'C002', '2026-12-16', 'AH', 'BUY',  8,  200, 2591.00, 'USD', '2026-12-18', 'Broker C', 'BOOKED'),
('T2015', 'EXT-6015', 1, 'C002', '2026-12-16', 'AH', 'SELL', 6,  150, 2613.10, 'USD', '2027-03-16', 'Broker C', 'BOOKED'),
('T2016', 'EXT-6001', 1, NULL,   '2026-12-16', 'AH', 'BUY',  4,  100, 2600.00, 'USD', '2027-03-16', 'Broker A', 'BOOKED'),
('T2017', 'EXT-6017', 1, NULL,   '2026-12-16', 'AH', 'SELL', 3,  75,  2620.00, 'USD', '2027-09-15', 'Broker B', 'BOOKED'),
('T2018', 'EXT-6018', 1, NULL,   '2026-12-16', 'AH', 'BUY',  1,  25,  2615.00, 'USD', '2027-04-22', 'Broker A', 'BOOKED');
