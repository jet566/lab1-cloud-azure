CREATE TABLE lab_entries (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL,
    details text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO lab_entries (title, details) VALUES
    ('IaaS', 'Maszyna wirtualna, system Linux, sieć i oprogramowanie zarządzane przez studenta.'),
    ('Baza danych', 'Aplikacja odczytuje te przykładowe rekordy z PostgreSQL.'),
    ('Wdrożenie', 'Nginx przekazuje ruch HTTP do aplikacji Flask.');
