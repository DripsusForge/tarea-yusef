-- TABLA: categorias
CREATE TABLE categorias (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL
);

-- TABLA: productos
CREATE TABLE productos (
-- identificador unico
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio NUMERIC(10,2) NOT NULL,
    categoria_id INT,
    etiquetas TEXT[],
    detalles JSONB,
	-- la categoria_id debe existir en categorias si se borra una categoria no se borran solo pasan hacer nulos
    FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE SET NULL
);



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


-- Consulta básica de todos los productos
SELECT * FROM productos;

-- Consulta con INNER JOIN para asociar producto y su categoría
SELECT
    p.id,
    p.nombre AS producto,
    p.precio,
    c.nombre AS categoria
FROM productos p
-- cruza ambas tablas hace que categoria_id coincida con el id
INNER JOIN categorias c ON p.categoria_id = c.id;


-- Actualizar el precio del Mouse Gamer (id: 1)
UPDATE productos
SET precio = 95000.00
WHERE id = 1;

-- Eliminar el Teclado Mecánico (id: 2)
DELETE FROM productos
WHERE id = 2;


-- Filtrar productos que contengan la etiqueta 'gaming' dentro del ARRAY
SELECT id, nombre, etiquetas
FROM productos
WHERE 'gaming' = ANY(etiquetas);

-- Filtrar productos buscando una clave/valor específica dentro del objeto JSONB
SELECT id, nombre, detalles
FROM productos
WHERE detalles->>'marca' = 'Logitech';