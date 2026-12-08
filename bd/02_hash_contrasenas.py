import hashlib
import secrets
import pymysql
from getpass import getpass

# Conexion a la base de datos de laboratorio
conexion = pymysql.connect(
    host="127.0.0.1",
    port=3306,
    user="auditoria_lab",
    password=getpass("Contrasena de MariaDB: "),
    database="db_auditoria_medica"
)

ITERACIONES = 600000

try:
    with conexion.cursor() as cursor:

        cursor.execute("""
            SELECT id_usuario, usuario, contrasena
            FROM usuarios
        """)

        usuarios = cursor.fetchall()

        for id_usuario, usuario, contrasena in usuarios:

            if contrasena.startswith("pbkdf2_sha256$"):
                continue

            salt = secrets.token_bytes(32)

            hash_seguro = hashlib.pbkdf2_hmac(
                "sha256",
                contrasena.encode("utf-8"),
                salt,
                ITERACIONES
            )

            resultado = (
                f"pbkdf2_sha256${ITERACIONES}$"
                f"{salt.hex()}${hash_seguro.hex()}"
            )

            cursor.execute("""
                UPDATE usuarios
                SET contrasena = %s
                WHERE id_usuario = %s
            """, (resultado, id_usuario))

            print(f"[OK] Usuario protegido: {usuario}")

        conexion.commit()

        print("\nProceso completado correctamente.")
        print("Algoritmo: PBKDF2-HMAC-SHA256")
        print("Iteraciones: 600000")
        print("Salt individual: 256 bits")

except Exception as error:
    conexion.rollback()
    print("Error:", error)

finally:
    conexion.close()