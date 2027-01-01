INSERT INTO units_of_measure (code, name, decimal_scale) VALUES
                                                             ('szt.', 'Sztuka', 0),
                                                             ('m',    'Metr',   2)
    ON CONFLICT (code) DO NOTHING;

INSERT INTO vat_rates (code, rate, is_default) VALUES
                                                   ('23%', 23.00, TRUE),
                                                   ('8%',   8.00, FALSE)
    ON CONFLICT (code) DO NOTHING;

INSERT INTO payment_methods (code, name, type, default_payment_days, allows_due_date_change, print_as_settled, description) VALUES
                                                                                                                                ('CASH',       'Gotówka',         'CASH',       0,  FALSE, TRUE,  'Płatność gotówką przy odbiorze'),
                                                                                                                                ('CARD',       'Karta płatnicza', 'CARD',       0,  FALSE, TRUE,  'Płatność kartą / terminalem'),
                                                                                                                                ('TRANSFER',   'Przelew 14 dni',  'TRANSFER',   14, TRUE,  FALSE, 'Przelew bankowy z terminem 14 dni'),
                                                                                                                                ('PREPAYMENT', 'Przedpłata',      'PREPAYMENT', 0,  FALSE, TRUE,  'Płatność z góry przed wydaniem towaru')
    ON CONFLICT (code) DO NOTHING;

INSERT INTO shipping_methods (code, name, description) VALUES
                                                           ('PICKUP',  'Odbiór osobisty', 'Odbiór własny z magazynu'),
                                                           ('COURIER', 'Kurier',          'Wysyłka firmą kurierską')
    ON CONFLICT (code) DO NOTHING;

INSERT INTO warehouses (warehouse_number, code, name, notes, is_active) VALUES
    (1, 'MAGAZYN1', 'Magazyn Główny', 'Domyślny magazyn centralny', TRUE)
    ON CONFLICT (code) DO NOTHING;

INSERT INTO price_definitions (
    name, currency, warehouse_id, is_net_based, calculation_type,
    default_percentage, rounding_scale, auto_recalculate_on_pz, is_active
)
SELECT
    p.name, 'PLN', w.id, p.is_net_based, 'MARKUP',
    p.default_percentage, 2, FALSE, TRUE
FROM warehouses w
         CROSS JOIN (VALUES
                         ('Cena A', FALSE, 40.0000),
                         ('Cena B', FALSE, 30.0000),
                         ('Cena C', TRUE,  15.0000)
) AS p(name, is_net_based, default_percentage)
WHERE w.code = 'MAGAZYN1'
    ON CONFLICT (name) DO NOTHING;

INSERT INTO document_definitions (code, name, numbering_prefix, document_group, stock_effect, affects_reservations, creates_receivable_payable, check_credit_limit, requires_approval, is_active) VALUES
                                                                                                                                                                                                      ('PZ',    'Przyjęcie zewnętrzne',    'PZ',    'WAREHOUSE',  1, FALSE, FALSE, FALSE, FALSE, TRUE),
                                                                                                                                                                                                      ('WZ',    'Wydanie zewnętrzne',      'WZ',    'WAREHOUSE', -1, FALSE, FALSE, FALSE, FALSE, TRUE),
                                                                                                                                                                                                      ('PW',    'Przyjęcie wewnętrzne',    'PW',    'WAREHOUSE',  1, FALSE, FALSE, FALSE, FALSE, TRUE),
                                                                                                                                                                                                      ('RW',    'Rozchód wewnętrzny',      'RW',    'WAREHOUSE', -1, FALSE, FALSE, FALSE, FALSE, TRUE),
                                                                                                                                                                                                      ('MM',    'Przesunięcie międzymag.', 'MM',    'WAREHOUSE',  0, FALSE, FALSE, FALSE, FALSE, TRUE),
                                                                                                                                                                                                      ('ZK',    'Zamówienie od klienta',   'ZK',    'ORDER',      0, TRUE,  FALSE, TRUE,  FALSE, TRUE),
                                                                                                                                                                                                      ('FS',    'Faktura sprzedaży',       'FS',    'SALES',      0, FALSE, TRUE,  TRUE,  FALSE, TRUE),
                                                                                                                                                                                                      ('FZ',    'Faktura zakupu',          'FZ',    'PURCHASE',   0, FALSE, TRUE,  FALSE, FALSE, TRUE),
                                                                                                                                                                                                      ('KFVAT', 'Korekta faktury VAT',     'KFVAT', 'SALES',      0, FALSE, TRUE,  FALSE, FALSE, TRUE)
    ON CONFLICT (code) DO NOTHING;