DECLARE
    -- DATOS DE ENTRADA (JULIAN)
    v_run_cliente       NUMBER := 14169726;
    v_nro_solic         NUMBER := 2004;
    v_cant_posterg      NUMBER := 1;

    -- VARIABLES INTERNAS
    v_num_cuota_ultima    NUMBER;
    v_fecha_venc_ultima   DATE;
    v_valor_cuota_ultima  NUMBER;
    v_nombre_tipo_credito VARCHAR2(100);
    v_tasa_interes        NUMBER := 0; 
    v_nuevo_valor_cuota   NUMBER;
    v_nueva_fecha_venc    DATE;
    v_nuevo_num_cuota     NUMBER;
    v_cant_creditos_ant   NUMBER;
BEGIN
    SELECT TC.NOMBRE_CREDITO INTO v_nombre_tipo_credito
    FROM CREDITO_CLIENTE CC JOIN TIPO_CREDITO TC ON CC.COD_TIPO_CREDITO = TC.COD_TIPO_CREDITO
    WHERE CC.NRO_SOLIC_CREDITO = v_nro_solic;

    SELECT MAX(NUM_CUOTA) INTO v_num_cuota_ultima
    FROM CUOTA_CREDITO_CLIENTE WHERE NRO_SOLIC_CREDITO = v_nro_solic;

    SELECT FECHA_VENC, VALOR_CUOTA INTO v_fecha_venc_ultima, v_valor_cuota_ultima
    FROM CUOTA_CREDITO_CLIENTE WHERE NRO_SOLIC_CREDITO = v_nro_solic AND NUM_CUOTA = v_num_cuota_ultima;

    IF UPPER(v_nombre_tipo_credito) LIKE '%HIPOTECARIO%' THEN v_tasa_interes := 0.5;
    ELSIF UPPER(v_nombre_tipo_credito) LIKE '%CONSUMO%' THEN v_tasa_interes := 1.0;
    ELSIF UPPER(v_nombre_tipo_credito) LIKE '%AUTOMOTRIZ%' THEN v_tasa_interes := 2.0;
    END IF;

    v_nuevo_valor_cuota := ROUND(v_valor_cuota_ultima * (1 + v_tasa_interes / 100));

    FOR i IN 1 .. v_cant_posterg LOOP
        v_nuevo_num_cuota := v_num_cuota_ultima + i;
        v_nueva_fecha_venc := ADD_MONTHS(v_fecha_venc_ultima, i);
        INSERT INTO CUOTA_CREDITO_CLIENTE (NRO_SOLIC_CREDITO, NUM_CUOTA, FECHA_VENC, VALOR_CUOTA, SALDO_POR_PAGAR)
        VALUES (v_nro_solic, v_nuevo_num_cuota, v_nueva_fecha_venc, v_nuevo_valor_cuota, v_nuevo_valor_cuota);
    END LOOP;

    SELECT COUNT(*) INTO v_cant_creditos_ant FROM CREDITO_CLIENTE
    WHERE NUMRUN = v_run_cliente AND EXTRACT(YEAR FROM FECHA_SOLIC_CREDITO) = EXTRACT(YEAR FROM SYSDATE) - 1;

    IF v_cant_creditos_ant > 1 THEN
        UPDATE CUOTA_CREDITO_CLIENTE
        SET FECHA_PAGO = FECHA_VENC, MONTO_PAGO = VALOR_CUOTA, SALDO_POR_PAGAR = 0
        WHERE NRO_SOLIC_CREDITO = v_nro_solic AND NUM_CUOTA = v_num_cuota_ultima;
    END IF;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Proceso Julian Arriagada Terminado.');
END;
/

SELECT 
    NRO_SOLIC_CREDITO, 
    NUM_CUOTA, 
    FECHA_VENC, 
    VALOR_CUOTA, 
    FECHA_PAGO, 
    MONTO_PAGO,
    SALDO_POR_PAGAR
FROM CUOTA_CREDITO_CLIENTE 
ORDER BY NRO_SOLIC_CREDITO, NUM_CUOTA;