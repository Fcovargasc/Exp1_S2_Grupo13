--caso 1
SELECT 
  numfactura AS "N° Factura",
  TO_CHAR(fecha, 'DD "de" Month YYYY', 'NLS_DATE_LANGUAGE=SPANISH') AS "Fecha Emision",
  LPAD(rutcliente, 10, '0') AS "RUT Cliente",
  neto AS "Monto Neto",
  iva AS "Monto IVA",
  total AS "Total Factura",
  CASE 
    WHEN total <= 50000 THEN 'Bajo'
    WHEN total BETWEEN 50001 AND 100000 THEN 'Medio'
    ELSE 'Alto'
  END AS "Categoria Monto",
  CASE 
    WHEN codpago = 1 THEN 'EFECTIVO'
    WHEN codpago = 2 THEN 'TARJETA DEBITO'
    WHEN codpago = 3 THEN 'TARJETA CREDITO'
    ELSE 'CHEQUE'
  END AS "Forma de Pago"
FROM 
  factura
WHERE 
  EXTRACT(YEAR FROM fecha) = EXTRACT(YEAR FROM SYSDATE) - 1
ORDER BY 
  fecha DESC,
  neto DESC;
  
  -- caso 2
  SELECT 
    LPAD((rutcliente), 12, '*') AS "RUT",
    INITCAP (nombre) AS "Cliente",
    NVL(TO_CHAR(telefono), 'Sin teléfono') AS "Teléfono",
    NVL(TO_CHAR(codcomuna), 'Sin comuna') AS "Comuna",
    estado AS "Estado",
    
    CASE 
        WHEN (saldo / credito) < 0.5 
             THEN 'Bueno / Saldo:' || TO_CHAR(credito - saldo, '$99G999G990')
        WHEN (saldo / credito) BETWEEN 0.5 AND 0.8 
             THEN 'Regular / Saldo:' || TO_CHAR(saldo, '$99G999G990')
        WHEN (saldo / credito) > 0.8 
             THEN 'Crítico'
    END AS "Estado Crédito",
    
    CASE 
        WHEN mail IS NOT NULL AND INSTR(mail, '@') > 0 
        THEN SUBSTR(mail, INSTR(mail, '@') + 1)
        ELSE 'Sin dominio'
    END AS "Dominio"
    
FROM 
    Cliente

WHERE 
    estado = 'A'
    AND credito > 0

ORDER BY 
    nombre ASC;
    
--caso 3
DEFINE DOLAR = 1000;
DEFINE UMBRAL_BAJO = 30;
DEFINE UMBRAL_ALTO = 70;


SELECT 
  codproducto AS "ID",
 INITCAP (descripcion) AS "Descripcion de Producto",
  NVL(TO_CHAR(valorcompradolar) || ' USD', 'Sin registro') AS "Compra en USD",
  NVL(TO_CHAR(valorcompradolar * &DOLAR) || ' pesos', 'Sin registro') AS "USD convertido",
  totalstock AS "Stock",
  CASE 
    WHEN totalstock IS NULL THEN 'Sin datos'
    WHEN totalstock < &UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
    WHEN totalstock BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN '¡Reabastecer pronto!'
    ELSE 'OK'
  END AS "Alerta stock",
  CASE 
    WHEN totalstock > 80 THEN TO_CHAR(vunitario * 0.9)
    ELSE 'N/A'
  END AS "Precio oferta"
FROM 
  producto 
WHERE 
  UPPER(descripcion) LIKE '%ZAPATO%' AND procedencia = 'I'
  ORDER BY 
    codproducto DESC;
