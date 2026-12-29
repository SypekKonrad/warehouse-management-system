CREATE TABLE units_of_measure (
                                  id            BIGSERIAL PRIMARY KEY,
                                  code          VARCHAR(10) NOT NULL UNIQUE,
                                  name          VARCHAR(50) NOT NULL,
                                  decimal_scale SMALLINT    NOT NULL DEFAULT 0,
                                  CONSTRAINT chk_uom_scale CHECK (decimal_scale >= 0 AND decimal_scale <= 4)
);

CREATE TABLE vat_rates (
                           id         BIGSERIAL PRIMARY KEY,
                           code       VARCHAR(10)   NOT NULL UNIQUE,
                           rate       NUMERIC(4, 2) NOT NULL,
                           is_default BOOLEAN       NOT NULL DEFAULT FALSE,
                           CONSTRAINT chk_vat_rate_non_neg CHECK (rate >= 0)
);

CREATE TABLE payment_methods (
                                 id                     BIGSERIAL PRIMARY KEY,
                                 code                   VARCHAR(30)  NOT NULL UNIQUE,
                                 name                   VARCHAR(35)  NOT NULL UNIQUE,
                                 type                   VARCHAR(20)  NOT NULL DEFAULT 'TRANSFER',
                                 default_payment_days   INTEGER      NOT NULL DEFAULT 0,
                                 allows_due_date_change BOOLEAN      NOT NULL DEFAULT FALSE,
                                 print_as_settled       BOOLEAN      NOT NULL DEFAULT FALSE,
                                 description            VARCHAR(500),
                                 notes                  TEXT,
                                 is_active              BOOLEAN      NOT NULL DEFAULT TRUE,
                                 CONSTRAINT chk_payment_method_type CHECK (type IN ('CASH', 'TRANSFER', 'CARD', 'PREPAYMENT')),
                                 CONSTRAINT chk_payment_days_non_neg CHECK (default_payment_days >= 0)
);

CREATE INDEX idx_payment_methods_active ON payment_methods (is_active);

CREATE TABLE shipping_methods (
                                  id          BIGSERIAL PRIMARY KEY,
                                  code        VARCHAR(30)  NOT NULL UNIQUE,
                                  name        VARCHAR(60)  NOT NULL UNIQUE,
                                  description VARCHAR(255),
                                  is_active   BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE INDEX idx_shipping_methods_active ON shipping_methods (is_active);


CREATE TABLE warehouses (
                            id                         BIGSERIAL PRIMARY KEY,
                            warehouse_number           INTEGER     NOT NULL UNIQUE,
                            code                       VARCHAR(10) NOT NULL UNIQUE,
                            name                       VARCHAR(40) NOT NULL,
                            is_external                BOOLEAN     NOT NULL DEFAULT FALSE,
                            contractor_id              BIGINT,
                            deliveries_blocked         BOOLEAN     NOT NULL DEFAULT FALSE,
                            update_last_purchase_price BOOLEAN     NOT NULL DEFAULT TRUE,
                            notes                      TEXT,
                            is_active                  BOOLEAN     NOT NULL DEFAULT TRUE,
                            opened_at                  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                            closed_at                  TIMESTAMPTZ
);

CREATE TABLE price_definitions (
                                   id                     BIGSERIAL PRIMARY KEY,
                                   name                   VARCHAR(50)   NOT NULL UNIQUE,
                                   currency               VARCHAR(3)    NOT NULL DEFAULT 'PLN',
                                   warehouse_id           BIGINT        REFERENCES warehouses(id),
                                   is_net_based           BOOLEAN       NOT NULL DEFAULT TRUE,
                                   calculation_type       VARCHAR(20)   NOT NULL DEFAULT 'MARKUP',
                                   default_percentage     NUMERIC(7, 4) NOT NULL DEFAULT 0.0000,
                                   rounding_scale         SMALLINT      NOT NULL DEFAULT 2,
                                   auto_recalculate_on_pz BOOLEAN       NOT NULL DEFAULT FALSE,
                                   is_active              BOOLEAN       NOT NULL DEFAULT TRUE,
                                   CONSTRAINT chk_calc_type CHECK (calculation_type IN ('MARKUP', 'MARGIN'))
);

CREATE TABLE product_categories (
                                    id        BIGSERIAL PRIMARY KEY,
                                    parent_id BIGINT       REFERENCES product_categories(id) ON DELETE RESTRICT,
                                    code      VARCHAR(10)  NOT NULL,
                                    name      VARCHAR(50)  NOT NULL,
                                    full_code VARCHAR(50)  NOT NULL UNIQUE,
                                    full_name VARCHAR(255) NOT NULL,
                                    is_active BOOLEAN      NOT NULL DEFAULT TRUE,
                                    CONSTRAINT uq_parent_category_code UNIQUE (parent_id, code)
);

CREATE INDEX idx_categories_parent ON product_categories (parent_id);


CREATE TABLE contractors (
                             id                         BIGSERIAL PRIMARY KEY,
                             contractor_number          INTEGER        NOT NULL UNIQUE,
                             short_name                 VARCHAR(60)    NOT NULL,
                             name                       VARCHAR(200)   NOT NULL,
                             tax_id                     VARCHAR(20)    UNIQUE,
                             is_customer                BOOLEAN        NOT NULL DEFAULT TRUE,
                             is_supplier                BOOLEAN        NOT NULL DEFAULT FALSE,
                             price_definition_id        BIGINT         REFERENCES price_definitions(id),
                             default_shipping_method_id BIGINT         REFERENCES shipping_methods(id),
                             default_payment_method_id  BIGINT         REFERENCES payment_methods(id),
                             payment_days               INTEGER        NOT NULL DEFAULT 14,
                             credit_limit               NUMERIC(18, 4) NOT NULL DEFAULT 0.0000,
                             default_discount_percent   NUMERIC(5, 2)  NOT NULL DEFAULT 0.00,
                             phone                      VARCHAR(50),
                             email                      VARCHAR(200),
                             website                    VARCHAR(200),
                             notes                      TEXT,
                             warnings                   TEXT,
                             sales_blocked              BOOLEAN        NOT NULL DEFAULT FALSE,
                             purchases_blocked          BOOLEAN        NOT NULL DEFAULT FALSE,
                             e_invoice_enabled          BOOLEAN        NOT NULL DEFAULT TRUE,
                             is_active                  BOOLEAN        NOT NULL DEFAULT TRUE,
                             created_at                 TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
                             CONSTRAINT chk_contractor_role CHECK (is_customer OR is_supplier)
);

ALTER TABLE warehouses
    ADD CONSTRAINT fk_warehouses_contractor
        FOREIGN KEY (contractor_id) REFERENCES contractors(id);

CREATE TABLE contractor_addresses (
                                      id               BIGSERIAL PRIMARY KEY,
                                      contractor_id    BIGINT       NOT NULL REFERENCES contractors(id) ON DELETE CASCADE,
                                      address_type     VARCHAR(20)  NOT NULL DEFAULT 'SHIPPING',
                                      branch_name      VARCHAR(240),
                                      tax_id           VARCHAR(25),
                                      regon            VARCHAR(40),
                                      is_vat_payer     BOOLEAN      NOT NULL DEFAULT TRUE,
                                      street           VARCHAR(60)  NOT NULL,
                                      building_number  VARCHAR(10)  NOT NULL,
                                      apartment_number VARCHAR(10),
                                      postal_code      VARCHAR(20)  NOT NULL,
                                      city             VARCHAR(255) NOT NULL,
                                      country_code     VARCHAR(3)   NOT NULL DEFAULT 'PL',
                                      phone            VARCHAR(50),
                                      e_invoice_email  VARCHAR(200),
                                      is_default       BOOLEAN      NOT NULL DEFAULT FALSE,
                                      CONSTRAINT chk_address_type CHECK (address_type IN ('HEADQUARTERS', 'SHIPPING'))
);

CREATE INDEX idx_contractor_addresses_contractor
    ON contractor_addresses (contractor_id, address_type);

CREATE UNIQUE INDEX uq_contractor_default_addr
    ON contractor_addresses (contractor_id, address_type)
    WHERE is_default = TRUE;

CREATE TABLE users (
                       id            BIGSERIAL PRIMARY KEY,
                       username      VARCHAR(50)  NOT NULL UNIQUE,
                       email         VARCHAR(200) NOT NULL UNIQUE,
                       password_hash VARCHAR(255) NOT NULL,
                       full_name     VARCHAR(120) NOT NULL,
                       role          VARCHAR(20)  NOT NULL DEFAULT 'CLIENT',
                       contractor_id BIGINT       REFERENCES contractors(id),
                       is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
                       created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
                       updated_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
                       CONSTRAINT chk_user_role CHECK (role IN ('ADMIN', 'CLIENT'))
);

CREATE INDEX idx_users_contractor ON users (contractor_id);

CREATE TABLE products (
                          id                  BIGSERIAL PRIMARY KEY,
                          sku                 VARCHAR(40)    NOT NULL UNIQUE,
                          short_name          VARCHAR(50)    NOT NULL,
                          name                VARCHAR(360)   NOT NULL,
                          ean                 VARCHAR(20)    UNIQUE,
                          product_type        VARCHAR(20)    NOT NULL DEFAULT 'GOODS',
                          category_id         BIGINT         REFERENCES product_categories(id),
                          unit_id             BIGINT         NOT NULL REFERENCES units_of_measure(id),
                          vat_rate_id         BIGINT         NOT NULL REFERENCES vat_rates(id),
                          default_supplier_id BIGINT         REFERENCES contractors(id),
                          last_purchase_price NUMERIC(18, 4) NOT NULL DEFAULT 0,
                          last_purchase_date  TIMESTAMPTZ,
                          notes               TEXT,
                          warnings            TEXT,
                          is_active           BOOLEAN        NOT NULL DEFAULT TRUE,
                          created_at          TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
                          updated_at          TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
                          CONSTRAINT chk_product_type CHECK (product_type IN ('GOODS', 'SERVICE'))
);

CREATE INDEX idx_products_category ON products (category_id);

CREATE TABLE inventory_stocks (
                                  id                  BIGSERIAL PRIMARY KEY,
                                  warehouse_id        BIGINT         NOT NULL REFERENCES warehouses(id),
                                  product_id          BIGINT         NOT NULL REFERENCES products(id),
                                  quantity            NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                  reserved_quantity   NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                  blocked_quantity    NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                  ordered_quantity    NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                  min_stock_level     NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                  max_stock_level     NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                  last_purchase_price NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                  last_purchase_date  TIMESTAMPTZ,
                                  last_zero_stock_at  TIMESTAMPTZ,
                                  receipts_blocked    BOOLEAN        NOT NULL DEFAULT FALSE,
                                  issues_blocked      BOOLEAN        NOT NULL DEFAULT FALSE,
                                  is_active           BOOLEAN        NOT NULL DEFAULT TRUE,
                                  version             BIGINT         NOT NULL DEFAULT 0,
                                  updated_at          TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
                                  CONSTRAINT uq_warehouse_product   UNIQUE (warehouse_id, product_id),
                                  CONSTRAINT chk_qty_non_negative   CHECK (quantity >= 0),
                                  CONSTRAINT chk_res_non_negative   CHECK (reserved_quantity >= 0),
                                  CONSTRAINT chk_blk_non_negative   CHECK (blocked_quantity >= 0),
                                  CONSTRAINT chk_alloc_lte_physical CHECK (reserved_quantity + blocked_quantity <= quantity)
);

-- -----------------------------------------------------------------------------
-- 5. Documents, Links, Line Items & Delivery Details
-- -----------------------------------------------------------------------------

CREATE TABLE document_definitions (
                                      id                          BIGSERIAL PRIMARY KEY,
                                      code                        VARCHAR(10)  NOT NULL UNIQUE, -- 'PZ', 'WZ', 'PW', 'RW', 'MM', 'ZK', 'FS', 'FZ'
                                      name                        VARCHAR(50)  NOT NULL,
                                      numbering_prefix            VARCHAR(10)  NOT NULL,
                                      document_group              VARCHAR(20)  NOT NULL,
                                      stock_effect                SMALLINT     NOT NULL DEFAULT 0, -- +1 (PZ/PW), -1 (WZ/RW), 0 (MM/ZK/FS/FZ)
                                      affects_reservations        BOOLEAN      NOT NULL DEFAULT FALSE,
                                      default_target_def_id       BIGINT       REFERENCES document_definitions(id),
                                      default_warehouse_def_id    BIGINT       REFERENCES document_definitions(id),
                                      default_price_definition_id BIGINT       REFERENCES price_definitions(id),
                                      default_payment_method_id   BIGINT       REFERENCES payment_methods(id),
                                      creates_receivable_payable  BOOLEAN      NOT NULL DEFAULT FALSE,
                                      check_credit_limit          BOOLEAN      NOT NULL DEFAULT FALSE,
                                      requires_approval           BOOLEAN      NOT NULL DEFAULT FALSE,
                                      is_active                   BOOLEAN      NOT NULL DEFAULT TRUE,
                                      CONSTRAINT chk_defdok_group  CHECK (document_group IN ('WAREHOUSE', 'SALES', 'PURCHASE', 'ORDER')),
                                      CONSTRAINT chk_defdok_effect CHECK (stock_effect IN (-1, 0, 1))
);

CREATE TABLE documents (
                           id                    BIGSERIAL PRIMARY KEY,
                           definition_id         BIGINT         NOT NULL REFERENCES document_definitions(id),
                           warehouse_id          BIGINT         NOT NULL REFERENCES warehouses(id),
                           target_warehouse_id   BIGINT         REFERENCES warehouses(id), -- MM
                           contractor_id         BIGINT         REFERENCES contractors(id), -- nullable for PW/RW/MM
                           contractor_address_id BIGINT         REFERENCES contractor_addresses(id),
                           recipient_id          BIGINT         REFERENCES contractors(id),
                           recipient_address_id  BIGINT         REFERENCES contractor_addresses(id),
                           price_definition_id   BIGINT         REFERENCES price_definitions(id),
                           payment_method_id     BIGINT         REFERENCES payment_methods(id),
                           created_by_user_id    BIGINT         NOT NULL REFERENCES users(id),
                           sequence_number       INTEGER        NOT NULL,
                           document_number       VARCHAR(50)    NOT NULL UNIQUE,
                           external_doc_number   VARCHAR(50),
                           issue_date            DATE           NOT NULL DEFAULT CURRENT_DATE,
                           external_doc_date     DATE,
                           sale_or_delivery_date DATE           NOT NULL DEFAULT CURRENT_DATE,
                           payment_days          INTEGER        NOT NULL DEFAULT 0,
                           due_date              DATE,
                           status                VARCHAR(20)    NOT NULL DEFAULT 'DRAFT',
                           payment_status        VARCHAR(20)    NOT NULL DEFAULT 'NOT_APPLICABLE',
                           is_paid_cash          BOOLEAN        NOT NULL DEFAULT FALSE,
                           total_net_goods       NUMERIC(18, 4) NOT NULL DEFAULT 0,
                           total_vat             NUMERIC(18, 4) NOT NULL DEFAULT 0,
                           total_gross           NUMERIC(18, 4) NOT NULL DEFAULT 0,
                           notes                 TEXT,
                           print_notes           TEXT,
                           created_at            TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
                           confirmed_at          TIMESTAMPTZ,
                           updated_at            TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
                           CONSTRAINT chk_doc_status     CHECK (status IN ('DRAFT', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'CANCELLED')),
                           CONSTRAINT chk_payment_status CHECK (payment_status IN ('NOT_APPLICABLE', 'UNPAID', 'PARTIALLY_PAID', 'PAID')),
                           CONSTRAINT chk_mm_different_warehouses CHECK (target_warehouse_id IS NULL OR target_warehouse_id <> warehouse_id)
);

CREATE INDEX idx_documents_def_status_date ON documents (definition_id, status, issue_date);
CREATE INDEX idx_documents_contractor      ON documents (contractor_id);
CREATE INDEX idx_documents_due_date        ON documents (payment_status, due_date);

CREATE TABLE document_links (
                                id                 BIGSERIAL PRIMARY KEY,
                                source_document_id BIGINT      NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
                                target_document_id BIGINT      NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
                                relation_type      VARCHAR(30) NOT NULL,
                                CONSTRAINT uq_doc_link UNIQUE (source_document_id, target_document_id, relation_type),
                                CONSTRAINT chk_no_self_link CHECK (source_document_id <> target_document_id)
);

CREATE TABLE document_items (
                                id                      BIGSERIAL PRIMARY KEY,
                                document_id             BIGINT         NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
                                product_id              BIGINT         NOT NULL REFERENCES products(id),
                                warehouse_id            BIGINT         REFERENCES warehouses(id),
                                vat_rate_id             BIGINT         NOT NULL REFERENCES vat_rates(id),
                                line_number             INTEGER        NOT NULL,
                                quantity                NUMERIC(18, 4) NOT NULL,
                                requested_quantity      NUMERIC(18, 4),
                                delivered_quantity      NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                catalog_price_net       NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                discount_percentage     NUMERIC(5, 2)  NOT NULL DEFAULT 0,
                                unit_net_price          NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                unit_gross_price        NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                net_value               NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                vat_value               NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                gross_value             NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                purchase_unit_price_net NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                profit_value            NUMERIC(18, 4) NOT NULL DEFAULT 0,
                                notes                   TEXT,
                                CONSTRAINT uq_doc_line_number  UNIQUE (document_id, line_number),
                                CONSTRAINT chk_line_number_pos CHECK (line_number > 0),
                                CONSTRAINT chk_poz_qty_pos     CHECK (quantity > 0)
);

CREATE INDEX idx_document_items_document ON document_items (document_id, line_number);
CREATE INDEX idx_document_items_product  ON document_items (product_id);

CREATE TABLE document_delivery_details (
                                           document_id            BIGINT PRIMARY KEY REFERENCES documents(id) ON DELETE CASCADE,
                                           delivery_contractor_id BIGINT REFERENCES contractors(id),
                                           delivery_address_id    BIGINT REFERENCES contractor_addresses(id),
                                           additional_address_id  BIGINT REFERENCES contractor_addresses(id),
                                           contact_user_id        BIGINT REFERENCES users(id),
                                           shipping_method_id     BIGINT REFERENCES shipping_methods(id),
                                           delivery_deadline      TIMESTAMPTZ
);

CREATE INDEX idx_doc_delivery_contractor         ON document_delivery_details (delivery_contractor_id);
CREATE INDEX idx_doc_delivery_address            ON document_delivery_details (delivery_address_id);
CREATE INDEX idx_doc_delivery_additional_address ON document_delivery_details (additional_address_id);
CREATE INDEX idx_doc_delivery_contact            ON document_delivery_details (contact_user_id);
CREATE INDEX idx_doc_delivery_method             ON document_delivery_details (shipping_method_id);
CREATE INDEX idx_doc_delivery_deadline           ON document_delivery_details (delivery_deadline);


CREATE TABLE stock_movements (
                                 id                 BIGSERIAL PRIMARY KEY,
                                 warehouse_id       BIGINT         NOT NULL REFERENCES warehouses(id),
                                 product_id         BIGINT         NOT NULL REFERENCES products(id),
                                 document_id        BIGINT         REFERENCES documents(id),
                                 created_by_user_id BIGINT         NOT NULL REFERENCES users(id),
                                 movement_type      VARCHAR(30)    NOT NULL, -- 'PZ', 'WZ', 'PW', 'RW', 'MM_OUT', 'MM_IN', 'RESERVE', 'RELEASE', 'ADJUSTMENT'
                                 quantity_delta     NUMERIC(18, 4) NOT NULL, -- positive for inflow, negative for outflow
                                 balance_after      NUMERIC(18, 4) NOT NULL,
                                 notes              TEXT,
                                 created_at         TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
                                 CONSTRAINT chk_movement_type CHECK (movement_type IN ('PZ', 'WZ', 'PW', 'RW', 'MM_OUT', 'MM_IN', 'RESERVE', 'RELEASE', 'ADJUSTMENT'))
);

CREATE INDEX idx_stock_movements_product_wh ON stock_movements (product_id, warehouse_id, created_at DESC);
CREATE INDEX idx_stock_movements_document   ON stock_movements (document_id);

CREATE TABLE attachments (
                             id                  BIGSERIAL PRIMARY KEY,
                             entity_type         VARCHAR(30)  NOT NULL, -- 'PRODUCT', 'DOCUMENT', 'CONTRACTOR'
                             entity_id           BIGINT       NOT NULL,
                             file_name           VARCHAR(255) NOT NULL,
                             content_type        VARCHAR(100) NOT NULL,
                             size_bytes          BIGINT       NOT NULL,
                             storage_path        VARCHAR(500) NOT NULL,
                             uploaded_by_user_id BIGINT       NOT NULL REFERENCES users(id),
                             created_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
                             CONSTRAINT chk_attachment_entity CHECK (entity_type IN ('PRODUCT', 'DOCUMENT', 'CONTRACTOR')),
                             CONSTRAINT chk_attachment_size   CHECK (size_bytes >= 0)
);

CREATE INDEX idx_attachments_entity ON attachments (entity_type, entity_id);