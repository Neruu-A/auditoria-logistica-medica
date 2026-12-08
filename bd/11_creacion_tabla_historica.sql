USE db_auditoria_medica;

CREATE TABLE IF NOT EXISTS historial_cuentas_bancarias (
    id_historial INT AUTO_INCREMENT PRIMARY KEY,
    id_proveedor INT NOT NULL,
    cuenta_anterior VARCHAR(50) NOT NULL,
    cuenta_nueva VARCHAR(50) NOT NULL,
    usuario_modificacion VARCHAR(255) NOT NULL,
    fecha_modificacion DATETIME DEFAULT CURRENT_TIMESTAMP
);

DESCRIBE historial_cuentas_bancarias;