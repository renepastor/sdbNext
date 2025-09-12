DROP TABLE ganado.registro_diario;
drop  TABLE ganado.ciclos_engorde;
begin;
CREATE TABLE ganado.registro_diario (
    id bigserial PRIMARY KEY,
    id_usuario int NOT NULL,
    id_ciclo bigint NOT NULL,
    dia_del_ciclo int NOT NULL,
    peso_vivo_promedio_kg numeric,
    ganancia_peso_diaria_kg numeric,
    consumo_materia_seca_diario_kg numeric,
    costo_alimentacion_diario numeric,
    costo_sanidad_diario numeric,
    costo_operacion_diario numeric,
    costo_total_diario numeric,
    costo_acumulado_total numeric,
    costo_unitario_kg_pv_acumulado numeric,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);

CREATE INDEX idx_registro_diario_ciclo_dia ON ganado.registro_diario (id_ciclo, dia_del_ciclo);

CREATE TABLE ganado.ciclos_engorde (
    id bigserial PRIMARY KEY,
    id_usuario int NOT NULL,
    nro_cabezas int NOT NULL,
    peso_entrada_kg numeric,
    costo_compra_total numeric,
    dias_confinamiento int,
    consumo_materia_seca_promedio numeric,
    costo_total_insumos numeric,
    costo_total_operacion numeric,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


CREATE OR REPLACE FUNCTION ganado.generar_y_registrar_produccion(
    p_parametros jsonb
)
RETURNS SETOF jsonb
LANGUAGE plpgsql AS
$$
DECLARE
    v_id_usuario int := (p_parametros->>'id_usuario')::int;
    v_nro_cabezas int := (p_parametros->>'nro_cabezas')::int;
    v_dias_confinamiento int := (p_parametros->>'dias_confinamiento')::int;
    v_peso_entrada numeric := (p_parametros->>'peso_entrada_kg')::numeric;
    v_costo_compra_animal_unitario numeric := (p_parametros->>'costo_compra_animal_unitario')::numeric;
    
    v_id_ciclo bigint;
    v_peso_vivo_actual numeric := v_peso_entrada;
    v_ganancia_diaria numeric;
    v_costo_acumulado numeric := v_nro_cabezas * v_costo_compra_animal_unitario; -- Costo inicial de los semovientes
    v_consumo_diario numeric;
    v_costo_insumos_diario numeric;
    v_costo_operacion_diario numeric;
    v_costo_total_diario numeric;
    v_costo_unitario_kg_pv numeric;
    v_dia int;
BEGIN
    -- 1. Crear un nuevo ciclo de engorde
    INSERT INTO ganado.ciclos_engorde (id_usuario, nro_cabezas, peso_entrada_kg, costo_compra_total, dias_confinamiento)
    VALUES (v_id_usuario, v_nro_cabezas, v_peso_entrada, v_nro_cabezas * v_costo_compra_animal_unitario, v_dias_confinamiento)
    RETURNING id INTO v_id_ciclo;

    -- 2. Bucle para calcular y registrar la producción día a día
    FOR v_dia IN 1..v_dias_confinamiento
    LOOP
        -- a. Calcular la ganancia de peso diaria (GPD)
        v_ganancia_diaria := ganado.calcular_ganancia_peso(v_peso_vivo_actual, p_parametros);

        -- b. Actualizar el peso vivo promedio
        v_peso_vivo_actual := v_peso_vivo_actual + v_ganancia_diaria;

        -- c. Calcular el consumo de materia seca (CMS)
        v_consumo_diario := ganado.calcular_consumo_materia_seca(v_peso_vivo_actual, p_parametros);

        -- d. Calcular los costos diarios
        v_costo_insumos_diario := ganado.calcular_costo_insumos_diario(v_nro_cabezas, v_consumo_diario, p_parametros);
        v_costo_operacion_diario := ganado.calcular_costo_operacion_diario(p_parametros);

        v_costo_total_diario := v_costo_insumos_diario + v_costo_operacion_diario;

        -- e. Actualizar el costo acumulado
        v_costo_acumulado := v_costo_acumulado + v_costo_total_diario;

        -- f. Calcular el costo unitario por kg de peso vivo acumulado
        v_costo_unitario_kg_pv := v_costo_acumulado / (v_nro_cabezas * (v_peso_vivo_actual - v_peso_entrada));

        -- g. Insertar el registro diario
        INSERT INTO ganado.registro_diario (
            id_usuario,
            id_ciclo,
            dia_del_ciclo,
            peso_vivo_promedio_kg,
            ganancia_peso_diaria_kg,
            consumo_materia_seca_diario_kg,
            costo_alimentacion_diario,
            costo_operacion_diario,
            costo_total_diario,
            costo_acumulado_total,
            costo_unitario_kg_pv_acumulado
        ) VALUES (
            v_id_usuario,
            v_id_ciclo,
            v_dia,
            v_peso_vivo_actual,
            v_ganancia_diaria,
            v_consumo_diario,
            v_costo_insumos_diario,
            v_costo_operacion_diario,
            v_costo_total_diario,
            v_costo_acumulado,
            v_costo_unitario_kg_pv
        );
    END LOOP;

    -- 3. Devolver los resultados finales si es necesario
    RETURN QUERY SELECT jsonb_build_object(
        'id_ciclo', v_id_ciclo,
        'costo_final', v_costo_acumulado,
        'peso_final', v_peso_vivo_actual,
        'costo_unitario_final_kg_pv', v_costo_unitario_kg_pv
    );
END;
$$;

CREATE OR REPLACE FUNCTION ganado.calcular_ganancia_peso(
    p_peso_actual numeric,
    p_parametros jsonb
)
RETURNS numeric
LANGUAGE plpgsql AS
$$
DECLARE
    v_ganancia_diaria_promedio numeric := (p_parametros->>'ganancia_diaria_promedio')::numeric;
BEGIN
    -- Una lógica más avanzada podría usar el peso_actual para una ganancia decreciente
    RETURN v_ganancia_diaria_promedio;
END;
$$;


CREATE OR REPLACE FUNCTION ganado.calcular_consumo_materia_seca(
    p_peso_actual numeric,
    p_parametros jsonb
)
RETURNS numeric
LANGUAGE plpgsql AS
$$
DECLARE
    v_porcentaje_materia_seca numeric := (p_parametros->>'porcentaje_materia_seca')::numeric;
BEGIN
    RETURN p_peso_actual * (v_porcentaje_materia_seca / 100);
END;
$$;


CREATE OR REPLACE FUNCTION ganado.calcular_costo_insumos_diario(
    p_nro_cabezas int,
    p_consumo_diario numeric,
    p_parametros jsonb
)
RETURNS numeric
LANGUAGE plpgsql AS
$$
DECLARE
    v_costo_insumos numeric := 0;
    v_costo_alimento_balanceado numeric := (p_parametros->>'costo_alimento_balanceado')::numeric;
    v_costo_pasto_picado numeric := (p_parametros->>'costo_pasto_picado')::numeric;
    v_costo_sal_mineral numeric := (p_parametros->>'costo_sal_mineral')::numeric;
    v_costo_melaza numeric := (p_parametros->>'costo_melaza')::numeric;
    v_porcentaje_alimento_balanceado numeric := (p_parametros->>'porcentaje_alimento_balanceado')::numeric;
    v_porcentaje_pasto_picado numeric := (p_parametros->>'porcentaje_pasto_picado')::numeric;
    v_porcentaje_sal_mineral numeric := (p_parametros->>'porcentaje_sal_mineral')::numeric;
    v_porcentaje_melaza numeric := (p_parametros->>'porcentaje_melaza')::numeric;
BEGIN
    v_costo_insumos := (
        (p_consumo_diario * (v_porcentaje_alimento_balanceado/100) * v_costo_alimento_balanceado) +
        (p_consumo_diario * (v_porcentaje_pasto_picado/100) * v_costo_pasto_picado) +
        (p_consumo_diario * (v_porcentaje_sal_mineral/100) * v_costo_sal_mineral) +
        (p_consumo_diario * (v_porcentaje_melaza/100) * v_costo_melaza)
    ) * p_nro_cabezas;
    
    RETURN v_costo_insumos;
END;
$$;



CREATE OR REPLACE FUNCTION ganado.calcular_costo_operacion_diario(
    p_parametros jsonb
)
RETURNS numeric
LANGUAGE plpgsql AS
$$
DECLARE
    v_costo_personal numeric := (p_parametros->>'costo_personal')::numeric;
    v_costo_luz numeric := (p_parametros->>'costo_luz')::numeric;
    v_otros_gastos numeric := (p_parametros->>'otros_gastos')::numeric;
    v_dias_confinamiento int := (p_parametros->>'dias_confinamiento')::int;
BEGIN
    RETURN (v_costo_personal + v_costo_luz + v_otros_gastos) / v_dias_confinamiento;
END;
$$;







select * from ganado.generar_y_registrar_produccion('{
  "id_usuario": 123,
  "nro_cabezas": 400,
  "dias_confinamiento": 100,
  "peso_entrada_kg": 350,
  "costo_compra_animal_unitario": 7700,
  "ganancia_diaria_promedio": 1.98,
  "porcentaje_materia_seca": 3,
  "costo_alimento_balanceado": 2750,
  "porcentaje_alimento_balanceado": 56.33,
  "costo_pasto_picado": 1000,
  "porcentaje_pasto_picado": 43.66,
  "costo_sal_mineral": 8,
  "porcentaje_sal_mineral": 0.1,
  "costo_melaza": 1.6,
  "porcentaje_melaza": 0,
  "costo_personal": 16050,
  "costo_luz": 1000,
  "otros_gastos": 50000 
}'::jsonb)


commit;


select * from ganado.registro_diario;
select * from ganado.ciclos_engorde;
