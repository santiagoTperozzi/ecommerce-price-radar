-- Activar soporte de claves foráneas en SQLite
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS categories (
    category_id TEXT PRIMARY KEY,
    category_name TEXT NOT NULL,
    search_query TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS sellers (
    seller_id TEXT PRIMARY KEY,
    nickname TEXT,
    power_seller_status TEXT,     -- Ej: platinum, gold, silver, none
    reputation_level TEXT,        -- Ej: 5_green, 4_light_green, etc.
    city TEXT,
    updated_at DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS products (
    product_id TEXT PRIMARY KEY,  -- ID único de la publicación
    category_id TEXT NOT NULL,
    seller_id TEXT NOT NULL,
    title TEXT NOT NULL,
    brand TEXT,
    condition TEXT,               -- new / used
    permalink TEXT,
    first_seen_date DATE NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (seller_id) REFERENCES sellers(seller_id)
);

CREATE TABLE IF NOT EXISTS daily_snapshots (
    snapshot_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id TEXT NOT NULL,
    captured_date DATE NOT NULL,
    price REAL NOT NULL,
    original_price REAL,          -- Precio tachado antes del descuento (puede ser NULL)
    currency_id TEXT NOT NULL,
    available_quantity INTEGER,
    sold_quantity INTEGER,        -- Estimación o tramo de ventas si la fuente lo provee
    free_shipping BOOLEAN NOT NULL,
    search_rank INTEGER,          -- Posición en los resultados ese día (1, 2, 3...)
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    -- Evita duplicar datos si ejecutás el script dos veces el mismo día
    UNIQUE (product_id, captured_date)
);

-- Índice para acelerar consultas históricas por producto y fecha
CREATE INDEX IF NOT EXISTS idx_snapshots_product_date
ON daily_snapshots (product_id, captured_date);