-- ============================================
-- ACTIVIDAD SEMANA 4 - JOINS
-- ============================================

-- CASO 1: LISTADO DE TRABAJADORES

SELECT 
    t.numrut || '-' || t.dvrut AS "RUT",
    UPPER(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS "NOMBRE COMPLETO",
    t.sueldo_base AS "SUELDO",
    c.nombre_ciudad AS "CIUDAD",
    NVL(i.nombre_isapre, 'SIN SISTEMA') AS "SALUD"
FROM trabajador t
JOIN comuna_ciudad c 
    ON t.id_ciudad = c.id_ciudad
JOIN isapre i 
    ON t.cod_isapre = i.cod_isapre
WHERE t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY c.nombre_ciudad DESC, t.sueldo_base ASC;


-- CASO 2: LISTADO DE CAJEROS

SELECT 
    t.numrut || '-' || t.dvrut AS "RUT",
    UPPER(t.nombre || ' ' || t.appaterno) AS "NOMBRE",
    COUNT(tc.nro_ticket) AS "CANT_TICKETS",
    SUM(tc.monto_ticket) AS "TOTAL_VENDIDO",
    SUM(ct.valor_comision) AS "COMISION_TOTAL",
    c.nombre_ciudad AS "COMUNA"
FROM trabajador t
JOIN tipo_trabajador tt 
    ON t.id_categoria_t = tt.id_categoria
JOIN tickets_concierto tc 
    ON t.numrut = tc.numrut_t
JOIN comisiones_ticket ct 
    ON tc.nro_ticket = ct.nro_ticket
JOIN comuna_ciudad c 
    ON t.id_ciudad = c.id_ciudad
WHERE tt.desc_categoria = 'CAJERO'
GROUP BY 
    t.numrut, t.dvrut, t.nombre, t.appaterno, c.nombre_ciudad
HAVING SUM(tc.monto_ticket) > 50000
ORDER BY "TOTAL_VENDIDO" DESC;


-- CASO 3: LISTADO DE BONIFICACIONES

SELECT 
    t.numrut || '-' || t.dvrut AS "RUT",
    EXTRACT(YEAR FROM t.fecing) AS "AÑO_INGRESO",

    ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing)/12) AS "AÑOS_TRABAJADOS",

    COUNT(af.numrut_carga) AS "CARGAS_FAMILIARES",

    i.nombre_isapre AS "SALUD",

    t.sueldo_base AS "SUELDO",

    CASE 
        WHEN ROUND(MONTHS_BETWEEN(SYSDATE, t.fecing)/12) <= 10 
            THEN ROUND(t.sueldo_base * 0.10)
        ELSE ROUND(t.sueldo_base * 0.15)
    END AS "BONO_ANTIGUEDAD",

    CASE 
        WHEN i.nombre_isapre = 'FONASA' 
            THEN ROUND(t.sueldo_base * 0.01)
        ELSE 0
    END AS "BONO_FONASA"

FROM trabajador t
LEFT JOIN asignacion_familiar af 
    ON t.numrut = af.numrut_t
JOIN isapre i 
    ON t.cod_isapre = i.cod_isapre
JOIN est_civil ec 
    ON t.numrut = ec.numrut_t

WHERE ec.fecter_estcivil IS NULL 
   OR ec.fecter_estcivil > SYSDATE

GROUP BY 
    t.numrut, t.dvrut, t.fecing, t.sueldo_base, i.nombre_isapre

ORDER BY t.numrut ASC;