USE db_auditoria_medica;

DELIMITER $$

CREATE OR REPLACE TRIGGER trg_auditoria_cuentas_bancarias
AFTER UPDATE ON proveedores
FOR EACH ROW
BEGIN
    IF OLD.cuenta_bancaria <> NEW.cuenta_bancaria THEN
        INSERT INTO historial_cuentas_bancarias (
            id_proveedor,
            cuenta_anterior,
            cuenta_nueva,
            usuario_modificacion,
            fecha_modificacion,
            id_transaccion,
            ip_origen
        )
        VALUES (
            OLD.id_proveedor,
            OLD.cuenta_bancaria,
            NEW.cuenta_bancaria,
            USER(),
            NOW(),
            UUID(),
            SUBSTRING_INDEX(USER(), '@', -1)
        );
    END IF;
END$$

DELIMITER ;

SHOW TRIGGERS FROM db_auditoria_medica;