
-- =========================================================================================
-- SCRIPT DE BASE DE DATOS PARA EL PROYECTO DE ENGORDE DE GANADO
-- Autor: Gemini
-- Fecha: 19 de agosto de 2025
-- Descripción: Este script crea la base de datos completa para el proyecto, incluyendo
--              dominios personalizados, tablas, datos paramétricos y funciones de cálculo.
-- =========================================================================================
-- Crear el esquema para organizar las tablas

DROP SCHEMA IF EXISTS ganado CASCADE;

CREATE SCHEMA IF NOT EXISTS ganado;

-- Establecer el esquema por defecto para las nuevas tablas
--SET search_path TO ganado;

begin;
-- =========================================================================================
-- TABLAS PARA DATOS PARAMÉTRICOS
-- =========================================================================================

-- Tabla para tipos de costo de inversión (Infraestructura, Equipos, etc.)
CREATE TABLE ganado.tipo_tbl (
    id              bigserial PRIMARY KEY,
    dependiente_id  dFKey,
    nombre          dText,
    descripcion     dTextArea,
    validador       dJson,
    asset           dAsset,
    created_at      dDateTime,
    updated_at      dDateTime,
    updated_by      dUser
);
COMMENT ON TABLE ganado.tipo_tbl IS 'Clasificación de los tipos de costo de inversión (ej. infraestructura, equipos).';
COMMENT ON COLUMN ganado.tipo_tbl.id IS 'Identificador único del tipo de inversión.';
COMMENT ON COLUMN ganado.tipo_tbl.dependiente_id IS 'Identificador del padre.';
COMMENT ON COLUMN ganado.tipo_tbl.nombre IS 'Nombre del tipo de inversión.';

/*
    -- Tabla para tipos de costo de operación (Personal, Logística, etc.)
    CREATE TABLE tipo_operacion (
        id          bigserial PRIMARY KEY,
        nombre      dText,
        descripcion dTextArea,
        asset       dAsset,
        created_at  dDateTime,
        updated_at  dDateTime,
        updated_by  dUser
    );
    COMMENT ON TABLE tipo_operacion IS 'Clasificación de los tipos de costo de operación (ej. personal, transporte).';
    COMMENT ON COLUMN tipo_operacion.id IS 'Identificador único del tipo de operación.';
    COMMENT ON COLUMN tipo_operacion.nombre IS 'Nombre del tipo de operación.';

    -- Tabla para tipos de insumo (Alimento, Farmacológicos, etc.)
    CREATE TABLE tipo_insumo (
        id          bigserial PRIMARY KEY,
        nombre      dText,
        descripcion dTextArea,
        asset       dAsset,
        created_at  dDateTime,
        updated_at  dDateTime,
        updated_by  dUser
    );
    COMMENT ON TABLE tipo_insumo IS 'Clasificación de los tipos de insumos (ej. alimento, farmacológicos).';
    COMMENT ON COLUMN tipo_insumo.id IS 'Identificador único del tipo de insumo.';
    COMMENT ON COLUMN tipo_insumo.nombre IS 'Nombre del tipo de insumo.';

    -- =========================================================================================
    -- INSERCIÓN DE DATOS PARAMÉTRICOS
    -- =========================================================================================
*/
INSERT INTO ganado.tipo_tbl(id, dependiente_id, nombre, descripcion, asset) VALUES
(0, 0, '--inicio--', '--origen--', false);


INSERT INTO ganado.tipo_tbl (id, dependiente_id, nombre, descripcion) VALUES
(1, 0, 'INVERSION', 'tipos de Inversión en la construcción');

INSERT INTO ganado.tipo_tbl(id, dependiente_id, nombre, descripcion) VALUES
(2, 1, 'INFRAESTRUCTURA', 'Inversión en la construcción de corrales, tinglados, etc.'),
(3, 1, 'INFRAESTRUCTURA COMPLEMENTARIA', 'Inversión en comederos, bebederos, etc.'),
(4, 1, 'EQUIPOS Y MAQUINARIAS', 'Inversión en tractor, mixer, trituradora, etc.'),
(5, 1, 'HERRAMIENTAS Y OTROS', 'Inversión en herramientas menores y equipos varios.'),
(6, 1, 'ASESORIA', 'Inversión en asesoría técnica y profesional.');

INSERT INTO ganado.tipo_tbl (id, dependiente_id, nombre, descripcion) VALUES
(20, 0, 'OPERACION', 'tipos de Operaciones');
INSERT INTO ganado.tipo_tbl (id, dependiente_id, nombre, descripcion) VALUES
(21, 20, 'PERSONAL TECNICO ADMINISTRATIVO', 'Costo de salarios para personal técnico y administrativo.'),
(22, 20, 'PERSONAL OPERARIO', 'Costo de salarios para el personal operativo.'),
(23, 20, 'LOGISTICIA Y TRANSPORTE', 'Costo de transporte de ganado, alimentos y otros.');

INSERT INTO ganado.tipo_tbl (id, dependiente_id, nombre, descripcion) VALUES
(40, 0, 'INSUMO', 'tipos de Insumos');
INSERT INTO ganado.tipo_tbl (id, dependiente_id, nombre, descripcion) VALUES
(41, 40, 'ALIMENTO BALANCEADO', 'Costo de los insumos para la alimentación del ganado.'),
(42, 40, 'FARMACOLOGICOS', 'Costo de medicamentos y productos veterinarios.'),
(43, 40, 'SEMOVIENTES', 'Costo del ganado para engorde.');



CREATE TABLE ganado.items (
    id                bigserial PRIMARY KEY,
    id_tipo           dFKey,
    detalle           dText,
    variables         dTextN,
    unidad            dText,
    costo_unitario    dDecimal,
    formula           dTextN,
    vigencia          dDate,
    asset             dAsset,
    created_at        dDateTime,
    updated_at        dDateTime,
    updated_by        dUser,
    CONSTRAINT fk_tipo_items FOREIGN KEY (id_tipo) REFERENCES ganado.tipo_tbl(id)
);


INSERT INTO ganado.items (id_tipo, detalle, unidad, costo_unitario, costo_base, formula) VALUES
(2, 'Corral de engorde 25 * 40', 'CORRAL', 14000, 1, 'json_build_object(''cantidad'', $nroCavezas / $cavezasXCorral,''total'', ($nroCavezas / $cavezasXCorral) * _costo_unitario)'),
(2, 'Tinglado o techo de corrales (25 x 7,5 m = 187,5 m2 x corral)', 'M2', 450, 187.5, 'json_build_object(''cantidad'',($nroCavezas / $cavezasXCorral) * _costo_base,''total'', (($nroCavezas / $cavezasXCorral) * _costo_base) * _costo_unitario)'),
(2, 'Piso para el area del comedero (25 x 5,6 m = 140 m2 x corral)', 'M2', 210, 140, 'json_build_object(''cantidad'', ($nroCavezas / $cavezasXCorral) * _costo_base,''total'', (($nroCavezas / $cavezasXCorral) * _costo_base) * _costo_unitario)'),
(2, 'Piso para el bebedero 1,6 x 1,5 m', 'M2', 210, 2.4, 'json_build_object(''cantidad'', ($nroCavezas / $cavezasXCorral) * _costo_base,''total'', ($nroCavezas / $cavezasXCorral) * _costo_base * _costo_unitario)'),
(2, 'Corrales de brete, cajon, mas callejon, embudo, embarcadero 40 * 40 m global', 'M', 145000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', _costo_base * _costo_unitario)'),
(2, 'Pozo de agua de 150 m 2" de salida (5 mil lit agua/hora)', 'M', 600, 150, 'json_build_object(''cantidad'', _costo_base,''total'', _costo_base * _costo_unitario)'),
(2, 'Tanque australiano para almacenar agua para 5 dias con base de concreto forrado de geomenbrana, sobre terraplen compactado con altura de 8 metros', 'M3', 1250, 5, 'json_build_object(''cantidad'', ((((50 * $diasConfinamiento)::dDecimal / 1000) * $nroCavezas)::dDecimal / $diasConfinamiento) * $diasAguaTanque,''total'', _costo_base * _costo_unitario)'),
(2, 'Planta y deposito de alimentos (15 m x 25m)', 'M2', 1260, 375, 'json_build_object(''cantidad'', _costo_base,''total'', _costo_base * _costo_unitario)'),
(2, 'Desposito de pasto picado (12 m x 35 m)', 'M2', 770, 420, 'json_build_object(''cantidad'', _costo_base,''total'', _costo_base * _costo_unitario)'),
(3, 'Comederos de concreto 2 m largo x 0,60 m de ancho en J', 'comedero', 800, 25, 'json_build_object(''cantidad'', (($nroCavezas / $cavezasXCorral) * _costo_base)/2,''total'', #cantidad * _costo_unitario)'),
(3, 'Bebedero de fibro cemento de 1,6 m x 0,50 x 0,45 concavo', 'bebero', 950, 1, 'json_build_object(''cantidad'', ($nroCavezas / $cavezasXCorral),''total'', #cantidad * _costo_unitario)'),
(3, 'Matriz de distrubucion de agua 1" mas instalacion a los bebederos', 'ml', 40, 25, 'json_build_object(''cantidad'', ( * _costo_base)+ 100,''total'', #cantidad * _costo_unitario)'),
(3, 'Equipamiento del pozo', 'global', 23934, 25, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(3, 'Callejones 20 x 3 m', 'ml', 160, 40, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(3, 'Lateral del callejon', 'ml', 80, 25, 'json_build_object(''cantidad'', (($nroCavezas / $cavezasXCorral) * _costo_base),''total'', #cantidad * _costo_unitario)'),
(4, 'Tractor de 140 hp', 'tractor', 606390, 1, 'json_build_object(''cantidad'', $tractores,''total'', #cantidad * _costo_unitario)'),
(4, 'Mixer de 4 cubos', 'mixer', 70000, 1, 'json_build_object(''cantidad'', $mixer,''total'', #cantidad * _costo_unitario)'),
(4, 'Trituradora de pasto', 'equipo', 44608, 1, 'json_build_object(''cantidad'', $trituradora,''total'', #cantidad * _costo_unitario)'),
(4, 'Cepo balanza hidraulico + baston', 'equipo', 84387, 1, 'json_build_object(''cantidad'', $cepoBaston,''total'', #cantidad * _costo_unitario)'),
(4, 'Bodcat de 2000 cc (semi nuevo)', 'equipo', 108500, 1, 'json_build_object(''cantidad'', $bodcat,''total'', #cantidad * _costo_unitario)'),
(4, 'Tolva de recepcion de granos de 2 m3', 'tolva', 10000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Prelimpiadora o zaranda vibratoria (2tn/ hora)', 'zaranda', 50000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Molino de martillo (2 tn/hora) (potencia 20 hp)', 'molino', 18000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Tolva de grano molino con balanza (2 tn de capacidad)', 'tolva', 40000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Tolva mezcladora vertical de grano de 2 tn motor de 10 hp con tiempo de mezcla de 10 minutos', 'mezcladora', 110000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Tolva de ensacado o envasado de 2 tn', 'tolva', 12000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Chimango de 24 metros sinfín de 8" de los silos a la tolva de granos motor de 7,5 hp', 'ml', 2345, 24, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Chimango de 6 metros sinfín de 8" del molino a tolva de grano molido motor de 5 hp', 'ml', 2345, 6, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Chimango de 6 metros sinfín de 8" de tolva de gano molido a mezcladora motor de 5 hp', 'ml', 2345, 6, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Chimango de 6 metros sinfín de 8" de mezcladora a Tolva envasarora motor de 5 hp', 'ml', 2345, 6, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Chimango de 8 metros sinfín de 8" de tolva envasadora a carga de mixer motor de 7,5 hp', 'ml', 2345, 8, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Chimango de 16 metros sinfín de 8" para carga a silos con ruedas motor de 10 hp', 'ml', 1995, 16, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(4, 'Cinta tranportadora de 12 metros con motor de 5 hp', 'equipo', 42000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(5, 'Carretillas', 'unid', 440, 1, 'json_build_object(''cantidad'', $carretillas,''total'', #cantidad * _costo_unitario)'),
(5, 'Herramientas menores palas, rastrillos y otros', 'global', 500, 1, 'json_build_object(''cantidad'', $herramientasMenores,''total'', #cantidad * _costo_unitario)'),
(5, 'Instalacion del sistema electrico de la planta y sus equipos (incluye transformador de 50 kva trifasico )', 'global', 80000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(5, 'Pallet de madera para base de almacenamiento (1*1)', 'paller', 12, 400, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(5, 'Costuradora manual de bolsas', 'equipo', 1990, 2, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(5, 'Compresora de aire de 20 lb (sopladora)', 'equipo', 3550, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(6, 'Asesoria en nutricion', 'mes', 5000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(21, 'Administrador', 'mes', 1000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(22, 'Veterniario Zootecnista', 'mes', 2000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(22, 'Operador de tractor', 'mes', 3800, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(22, 'Ayudante', 'mes', 2750, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(22, 'Vaquero 1', 'mes', 3500, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(22, 'Cocinero', 'mes', 3000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Alimentacion', 'mes', 2500, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Herramientas menores', 'mes', 500, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Transporte de compra', 'cabeza', 80, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Transporte de venta', 'cabeza', 40, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Guias de moviento de animal', 'viaje', 25, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Pago luz', 'mes', 1000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Manetenimiento pozo', 'global', 1000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Pago mantenimiento maquinaria', 'global', 1500, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Combustible para maquinaria', 'global', 5000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(23, 'Gastos Varios', 'global', 4500, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(41, 'Soya Solvente', 'tn', 3600, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(41, 'Maiz', 'tn', 2500, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(41, 'Germen de maiz', 'tn', 1956.52, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(41, 'Sorgo', 'tn', 1956.52, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(41, 'Urea', 'tn', 3800, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(41, 'Arroz', 'tn', 1521.74, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(41, 'Nucleo', 'tn', 5520, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(41, 'Secuestrantes', 'tn', 14000, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(42, 'Hilos de costurar bolsa', 'caja', 438, 1, 'json_build_object(''cantidad'', _costo_base,''total'', #cantidad * _costo_unitario)'),
(42, 'Bolsas de ensacar (50 kg)', 'pza', 1.8, 1, 'json_build_object(''cantidad'', _costo_base,''total'', $nroCavezas * _costo_unitario)'),
(43, 'Aceites para costuradora', 'lt', 240, 1, 'json_build_object(''cantidad'', $nroCavezas,''total'', $nroCavezas * _costo_unitario)');



-- =========================================================================================
-- CREACIÓN DE TABLAS PRINCIPALES
-- =========================================================================================

-- Tabla para el costo de inversión
CREATE TABLE ganado.costo_inversion (
    id               bigserial PRIMARY KEY,
    id_tipo_inversion dFKey,
    detalle           dText,
    unidad            dText,
    cantidad          dDecimal,
    costo_unitario    dDecimal,
    costo_total       dDecimal,
    asset             dAsset,
    created_at        dDateTime,
    updated_at        dDateTime,
    updated_by        dUser,
    CONSTRAINT fk_tipo_inversion FOREIGN KEY (id_tipo_inversion) REFERENCES ganado.tipo_tbl(id)
);
COMMENT ON TABLE ganado.costo_inversion IS 'Almacena el detalle del costo de inversión del proyecto.';
COMMENT ON COLUMN ganado.costo_inversion.id IS 'Identificador único.';
COMMENT ON COLUMN ganado.costo_inversion.id_tipo_inversion IS 'Llave foránea al tipo de inversión.';
COMMENT ON COLUMN ganado.costo_inversion.detalle IS 'Descripción del item de inversión.';

-- Tabla para el costo de operación
CREATE TABLE ganado.costo_operacion (
    id               bigserial PRIMARY KEY,
    id_tipo_operacion dFKey,
    detalle           dText,
    unidad            dText,
    cantidad          dDecimal,
    costo_unitario    dDecimal,
    costo_total       dDecimal,
    asset             dAsset,
    created_at        dDateTime,
    updated_at        dDateTime,
    updated_by        dUser,
    CONSTRAINT fk_tipo_operacion FOREIGN KEY (id_tipo_operacion) REFERENCES ganado.tipo_tbl(id)
);
COMMENT ON TABLE ganado.costo_operacion IS 'Almacena el detalle del costo de operación del proyecto.';
COMMENT ON COLUMN ganado.costo_operacion.id IS 'Identificador único.';
COMMENT ON COLUMN ganado.costo_operacion.id_tipo_operacion IS 'Llave foránea al tipo de operación.';
COMMENT ON COLUMN ganado.costo_operacion.detalle IS 'Descripción del item de operación.';

-- Tabla para el costo de insumos
CREATE TABLE ganado.costo_insumos (
    id               bigserial PRIMARY KEY,
    id_tipo_insumo   dFKey,
    detalle          dText,
    unidad           dText,
    cantidad         dDecimal,
    costo_unitario   dDecimal,
    costo_total      dDecimal,
    asset            dAsset,
    created_at       dDateTime,
    updated_at       dDateTime,
    updated_by       dUser,
    CONSTRAINT fk_tipo_insumo FOREIGN KEY (id_tipo_insumo) REFERENCES ganado.tipo_tbl(id)
);
COMMENT ON TABLE ganado.costo_insumos IS 'Almacena el detalle del costo de insumos del proyecto.';
COMMENT ON COLUMN ganado.costo_insumos.id IS 'Identificador único.';
COMMENT ON COLUMN ganado.costo_insumos.id_tipo_insumo IS 'Llave foránea al tipo de insumo.';
COMMENT ON COLUMN ganado.costo_insumos.detalle IS 'Descripción del item de insumo.';

-- Tabla para la depreciación de activos
CREATE TABLE ganado.depreciacion (
    id                 bigserial PRIMARY KEY,
    detalle            dText,
    costo_total        dDecimal,
    vida_util_anios    dNumber,
    depreciacion_anual dDecimal,
    asset              dAsset,
    created_at         dDateTime,
    updated_at         dDateTime,
    updated_by         dUser
);
COMMENT ON TABLE ganado.depreciacion IS 'Almacena los datos de depreciación de los activos del proyecto.';
COMMENT ON COLUMN ganado.depreciacion.id IS 'Identificador único.';
COMMENT ON COLUMN ganado.depreciacion.detalle IS 'Descripción del activo.';

-- Tabla para el flujo de caja
CREATE TABLE ganado.flujo_de_caja (
    id                       bigserial PRIMARY KEY,
    anio                     dNumber,
    ingresos                 dDecimal,
    costos_fijos             dDecimal,
    costos_variables         dDecimal,
    total_egresos            dDecimal,
    flujo_neto               dDecimal,
    flujo_neto_acumulado     dDecimal,
    tasa_mercado             dDecimal,
    van                      dDecimal,
    tir                      dDecimal,
    asset                    dAsset,
    created_at               dDateTime,
    updated_at               dDateTime,
    updated_by               dUser
);
COMMENT ON TABLE ganado.flujo_de_caja IS 'Almacena los datos del flujo de caja por año, incluyendo VAN y TIR.';
COMMENT ON COLUMN ganado.flujo_de_caja.id IS 'Identificador único.';
COMMENT ON COLUMN ganado.flujo_de_caja.anio IS 'Año del flujo de caja.';

-- Tabla para la producción y parámetros generales
CREATE TABLE ganado.produccion (
    id               bigserial PRIMARY KEY,
    nro_cabezas      dNumber,
    peso_entrada     dDecimal,
    ganancia_diaria  dDecimal,
    peso_promedio    dDecimal,
    peso_salida      dDecimal,
    asset            dAsset,
    created_at       dDateTime,
    updated_at       dDateTime,
    updated_by       dUser
);
COMMENT ON TABLE ganado.produccion IS 'Almacena los parámetros generales de la producción de ganado.';
COMMENT ON COLUMN ganado.produccion.id IS 'Identificador único.';
COMMENT ON COLUMN ganado.produccion.nro_cabezas IS 'Número de cabezas de ganado del lote.';
COMMENT ON COLUMN ganado.produccion.peso_entrada IS 'Peso promedio de entrada del ganado en kg.';

-- Tabla para el costeo por lote
CREATE TABLE ganado.lote (
    id                      bigserial PRIMARY KEY,
    nro_lote                dText,
    cantidad_cabezas        dNumber,
    rendimiento_canal       dDecimal,
    peso_vivo_entrada       dDecimal,
    peso_vivo_salida        dDecimal,
    kg_total_producidos     dDecimal,
    costo_fijo_lote         dDecimal,
    costo_variable_unitario dDecimal,
    ingresos_ventas         dDecimal,
    utilidades              dDecimal,
    asset                   dAsset,
    created_at              dDateTime,
    updated_at              dDateTime,
    updated_by              dUser
);
COMMENT ON TABLE ganado.lote IS 'Almacena los datos de costeo y utilidades por cada lote de ganado.';
COMMENT ON COLUMN ganado.lote.id IS 'Identificador único.';
COMMENT ON COLUMN ganado.lote.nro_lote IS 'Número o identificador del lote.';

-- =========================================================================================
-- FUNCIONES DE CÁLCULO
-- =========================================================================================

-- Función para calcular el costo total de inversión
CREATE OR REPLACE FUNCTION ganado.calcular_costo_total_inversion()
RETURNS dDecimal AS $$
DECLARE
    total_costo dDecimal;
BEGIN
    -- Suma todos los costos totales de la tabla de inversión
    SELECT SUM(costo_total) INTO total_costo FROM ganado.costo_inversion;
    RETURN total_costo;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION ganado.calcular_costo_total_inversion() IS 'Calcula la suma total de los costos de inversión del proyecto.';

-- Función para calcular el costo total de operación
CREATE OR REPLACE FUNCTION ganado.calcular_costo_total_operacion()
RETURNS dDecimal AS $$
DECLARE
    total_costo dDecimal;
BEGIN
    -- Suma todos los costos totales de la tabla de operación
    SELECT SUM(costo_total) INTO total_costo FROM ganado.costo_operacion;
    RETURN total_costo;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION ganado.calcular_costo_total_operacion() IS 'Calcula la suma total de los costos de operación del proyecto.';

-- Función para calcular el costo total de insumos
CREATE OR REPLACE FUNCTION ganado.calcular_costo_total_insumos()
RETURNS dDecimal AS $$
DECLARE
    total_costo dDecimal;
BEGIN
    -- Suma todos los costos totales de la tabla de insumos
    SELECT SUM(costo_total) INTO total_costo FROM ganado.costo_insumos;
    RETURN total_costo;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION ganado.calcular_costo_total_insumos() IS 'Calcula la suma total de los costos de insumos del proyecto.';

-- Función para calcular la depreciación anual total
CREATE OR REPLACE FUNCTION ganado.calcular_depreciacion_anual_total()
RETURNS dDecimal AS $$
DECLARE
    total_depreciacion dDecimal;
BEGIN
    -- Suma la depreciación anual de todos los activos
    SELECT SUM(depreciacion_anual) INTO total_depreciacion FROM ganado.depreciacion;
    RETURN total_depreciacion;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION ganado.calcular_depreciacion_anual_total() IS 'Calcula la suma total de la depreciación anual de todos los activos.';

-- Función para calcular el peso de salida de un animal
CREATE OR REPLACE FUNCTION ganado.calcular_peso_salida(peso_entrada dDecimal, ganancia_diaria dDecimal, dias dNumber)
RETURNS dDecimal AS $$
BEGIN
    -- El peso de salida es el peso de entrada más la ganancia diaria multiplicada por el número de días
    RETURN peso_entrada + (ganancia_diaria * dias);
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION ganado.calcular_peso_salida(peso_entrada dDecimal, ganancia_diaria dDecimal, dias dNumber) IS 'Calcula el peso de salida de un animal a partir de su peso de entrada, ganancia diaria y número de días.';

-- Función para calcular el flujo de caja neto
CREATE OR REPLACE FUNCTION ganado.calcular_flujo_neto(ingresos dDecimal, egresos dDecimal)
RETURNS dDecimal AS $$
BEGIN
    -- El flujo neto es la diferencia entre ingresos y egresos
    RETURN ingresos - egresos;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION ganado.calcular_flujo_neto(ingresos dDecimal, egresos dDecimal) IS 'Calcula el flujo de caja neto (ingresos - egresos).';

commit;

/*

{
  "idProyecto": "confinamiento_400_cabezas_ejemplo",
  "idUsuario": "uid_del_usuario",
  "nombreProyecto": "Análisis de Confinamiento de 400 Cabezas",
  "fechaCreacion": "2025-08-19",
  "parametros": {
    "general": {
      "numeroCabezas": 400,
      "pesoPromedioEntradaKg": 350,
      "consumoMateriaSeca": 0.03
    },
    "precios": {
      "precioVentaKgVivo": 24,
      "precioVentaKgGancho": 39,
      "costoCompraKgVaquiila": 22
    },
    "financieros": {
      "tasaMercado": 0.12,
      "prestamoInversion": 3233331
    }
  },
  "resultados": {
    "flujoCaja": [
      { "anio": 0, "flujoNetoBs": -3233331 },
      { "anio": 1, "flujoNetoBs": 915814.12 },
      { "anio": 2, "flujoNetoBs": 946351.14 },
      // ... más años
    ],
    "resumenFinanciero": {
      "van": 2671707.22,
      "tir": "N/A" // Se calcularía en la aplicación
    },
    "rentabilidad": {
      "puntoEquilibrioKg": 64080.39,
      "utilidadesKgVivo": "...",
      "utilidadesKgGancho": "..."
    }
  }
}

Cómo funcionaría
Entrada de datos: El usuario ingresa o modifica los valores en la sección "parametros" (los equivalentes a los datos de color amarillo).

Cálculo: La aplicación toma estos parámetros, ejecuta todas las fórmulas y cálculos necesarios (que estarían programados en el código de la aplicación, no en la base de datos).

Almacenamiento y Visualización: La aplicación guarda los resultados calculados en la sección "resultados" del mismo documento. Luego, muestra estos datos en la interfaz de usuario para que el cliente pueda ver el análisis completo de manera clara y organizada.

Esta estructura hace que el sistema sea mucho más flexible y eficiente, ya que no se necesita recalcular manualmente todo en una hoja de cálculo cada vez que se cambia un valor.
*/

