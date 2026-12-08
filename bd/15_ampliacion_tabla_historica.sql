USE db_auditoria_medica;

ALTER TABLE historial_cuentas_bancarias
ADD COLUMN id_transaccion CHAR(36) NULL,
ADD COLUMN ip_origen VARCHAR(45) NULL;

DESCRIBE historial_cuentas_bancarias;