-------------------------------------------------------------------------------
-- 1. CREACIÓN DE TABLAS
-------------------------------------------------------------------------------

-- TABLA: categorias
CREATE TABLE categorias (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL
);

-- TABLA: productos
CREATE TABLE productos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio NUMERIC(10,2) NOT NULL,
    categoria_id INT,
    etiquetas TEXT[],
    detalles JSONB,
    -- Si se borra una categoría, los productos pasan a ser NULL en esa columna
    FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE SET NULL
);


-------------------------------------------------------------------------------
-- 2. INSERCIÓN DE DATOS DE PRUEBA
-------------------------------------------------------------------------------

-- Insertar registros en categorias
INSERT INTO categorias (nombre) VALUES
('Tecnología'),
('Accesorios');

-- Insertar registros en productos
INSERT INTO productos (nombre, precio, categoria_id, etiquetas, detalles) VALUES
(
    'Mouse Gamer',
    85000.00,
    1,
    ARRAY['gaming', 'rgb'],
    '{"marca": "Logitech", "color": "Negro"}'
),
(
    'Teclado Mecánico',
    120000.00,
    2,
    ARRAY['gaming', 'mecanico'],
    '{"marca": "Redragon", "color": "Blanco"}'
);


-------------------------------------------------------------------------------
-- 3. CONSULTAS BÁSICAS Y JOINS
-------------------------------------------------------------------------------

-- Consulta básica de todos los productos
SELECT * FROM productos;

-- Consulta con INNER JOIN para asociar producto y su categoría
SELECT
    p.id,
    p.nombre AS producto,
    p.precio,
    c.nombre AS categoria
FROM productos p
INNER JOIN categorias c ON p.categoria_id = c.id;


-------------------------------------------------------------------------------
-- 4. OPERACIONES DE ACTUALIZACIÓN Y ELIMINACIÓN
-------------------------------------------------------------------------------

-- Actualizar el precio del Mouse Gamer (id: 1)
UPDATE productos
SET precio = 95000.00
WHERE id = 1;

-- Eliminar el Teclado Mecánico (id: 2)
DELETE FROM productos
WHERE id = 2;


-------------------------------------------------------------------------------
-- 5. CONSULTAS ORIGINALES (ARRAY Y JSONB)
-------------------------------------------------------------------------------

-- Filtrar productos que contengan la etiqueta 'gaming' dentro del ARRAY
SELECT id, nombre, etiquetas
FROM productos
WHERE 'gaming' = ANY(etiquetas);

-- Filtrar productos buscando una clave/valor específica dentro del objeto JSONB
SELECT id, nombre, detalles
FROM productos
WHERE detalles->>'marca' = 'Logitech';


-------------------------------------------------------------------------------
-- [NUEVO] 6. AGREGADO: CONSULTAS AVANZADAS Y OPTIMIZADAS (ARRAY Y JSONB)
-------------------------------------------------------------------------------

--- ==========================================
--- NUEVAS CONSULTAS PARA ARRAYS (etiquetas)
--- ==========================================

-- Consulta A: Filtrar usando el operador de contención (@>)
-- Es más eficiente que ANY() y aprovecha mejor los índices GIN.
SELECT id, nombre, etiquetas
FROM productos
WHERE etiquetas @> ARRAY['gaming'];

-- Consulta B: Filtrar si contiene CUALQUIERA de las etiquetas especificadas (Operador &&)
-- Trae productos que tengan 'gaming' O 'rgb' (intersección).
SELECT id, nombre, etiquetas
FROM productos
WHERE etiquetas && ARRAY['gaming', 'rgb'];


--- ==========================================
--- NUEVAS CONSULTAS PARA JSONB (detalles)
--- ==========================================

-- Consulta C: Extraer campos del JSONB directamente como columnas de texto
SELECT 
    id, 
    nombre, 
    detalles->>'marca' AS marca, 
    detalles->>'color' AS color
FROM productos;

-- Consulta D: Filtrar usando el operador de contención JSONB (@>)
-- Verifica si el documento JSON contiene el par clave/valor exacto. Muy veloz.
SELECT id, nombre, detalles
FROM productos
WHERE detalles @> '{"marca": "Logitech"}';

-- Consulta E: Verificar si una clave existe dentro del JSON (Operador ?)
-- Trae los productos que tengan definida la clave 'color', sin importar su valor.
SELECT id, nombre, detalles
FROM productos
WHERE detalles ? 'color';


--- ==========================================
--- BONUS: INDEXACIÓN PARA MÁXIMO RENDIMIENTO
--- ==========================================
-- Si tu tabla crece a miles de registros, estos índices harán que los SELECT 
-- de arriba (los que usan @>, && y ?) se ejecuten de forma instantánea.

CREATE INDEX idx_productos_etiquetas ON productos USING gin (etiquetas);
CREATE INDEX idx_productos_detalles ON productos USING gin (detalles);
