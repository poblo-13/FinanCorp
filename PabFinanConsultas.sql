-- caso 1 listado de clientes
SELECT
    -- rut
    TO_CHAR(c.numrun, 'FM999G999G999') || '-' || c.dvrun AS "RUT Cliente",
    -- nombre
    INITCAP(c.pnombre || ' ' || c.appaterno) AS "Nombre Cliente", 
    -- formato oficio
    UPPER(o.nombre_prof_ofic) AS "Profesión Cliente",
    -- formato fecha inscripcion
    TO_CHAR(c.fecha_inscripcion, 'DD-MM-YYYY') AS "Fecha de Inscripción",
    -- direccion cliente
    c.direccion AS "Dirección Cliente"
FROM
    CLIENTE c
JOIN
    PROFESION_OFICIO o ON c.cod_prof_ofic = o.cod_prof_ofic
JOIN
    TIPO_CLIENTE tc ON c.cod_tipo_cliente = tc.cod_tipo_cliente
WHERE
    UPPER(o.nombre_prof_ofic) IN ('CONTADOR', 'VENDEDOR')
    AND UPPER(tc.nombre_tipo_cliente) = 'TRABAJADORES DEPENDIENTES' 
    AND EXTRACT(YEAR FROM c.fecha_inscripcion) > (
        SELECT
            ROUND(AVG(EXTRACT(YEAR FROM fecha_inscripcion)))
        FROM
            CLIENTE
    )
ORDER BY
    c.numrun ASC;

-- caso 2 aumento de credito
DROP TABLE CLIENTES_CUPOS_COMPRA;

CREATE TABLE CLIENTES_CUPOS_COMPRA AS
SELECT
    TO_CHAR(c.numrun, 'FM999999999') || '-' || c.dvrun AS RUT_CLIENTE,
    (TRUNC(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12) + 1) AS EDAD,
    TO_CHAR(tc.cupo_disp_compra, '$999G999G999') AS CUPO_DISPONIBLE_COMPRA,
    UPPER(tp.nombre_tipo_cliente) AS TIPO_CLIENTE
FROM
    CLIENTE c
JOIN
    TARJETA_CLIENTE tc ON c.numrun = tc.numrun 
JOIN
    TIPO_CLIENTE tp ON c.cod_tipo_cliente = tp.cod_tipo_cliente
WHERE
    -- restriccion cupo disponible >= max cupo año anterior
    tc.cupo_disp_compra >= (
        SELECT
            MAX(cupo_disp_compra) 
        FROM
            TARJETA_CLIENTE 
        WHERE
            EXTRACT(YEAR FROM fecha_solic_tarjeta) = EXTRACT(YEAR FROM SYSDATE) - 1
    )
ORDER BY
    EDAD ASC;

-- consulta de verificacion
SELECT
    RUT_CLIENTE,
    EDAD,
    CUPO_DISPONIBLE_COMPRA,
    TIPO_CLIENTE
FROM
    CLIENTES_CUPOS_COMPRA
ORDER BY
    EDAD ASC;