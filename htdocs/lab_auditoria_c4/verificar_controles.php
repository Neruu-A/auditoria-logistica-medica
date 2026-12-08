<?php
// verificar_controles.php
// Verificacion estatica de controles de seguridad. Se ejecuta en el pipeline (local y CI).
// Uso: php verificar_controles.php   (codigo de salida 0 = OK, 1 = fallo)
declare(strict_types=1);

$fallos = 0;

function cargar(string $archivo): string
{
    $ruta = __DIR__ . DIRECTORY_SEPARATOR . $archivo;
    $contenido = is_file($ruta) ? file_get_contents($ruta) : false;
    if ($contenido === false) {
        fwrite(STDERR, "No se pudo leer $archivo\n");
        exit(2);
    }
    return $contenido;
}

function tiene(string $texto, string $aguja): bool
{
    return strpos($texto, $aguja) !== false;
}

function verificar(string $descripcion, bool $cumple): void
{
    global $fallos;
    echo ($cumple ? '[PASA]  ' : '[FALLA] ') . $descripcion . PHP_EOL;
    if (!$cumple) {
        $fallos++;
    }
}

function linea_base(string $descripcion, bool $presente): void
{
    echo ($presente ? '[BASE]  ' : '[AVISO] ') . $descripcion
        . ($presente ? '' : '  <- la linea base "antes" ya no es reproducible') . PHP_EOL;
}

$seguro = cargar('proveedor_seguro.php');
$vuln   = cargar('proveedor_vulnerable.php');

echo "== proveedor_seguro.php: controles obligatorios ==" . PHP_EOL;
verificar('Modo estricto de tipos (declare strict_types)', tiene($seguro, 'declare(strict_types=1)'));
verificar('Token CSRF comparado en tiempo constante (hash_equals)', tiene($seguro, 'hash_equals('));
verificar('Rechazo HTTP 403 ante token invalido o ausente', tiene($seguro, 'http_response_code(403)'));
verificar('Consulta preparada (prepare)', tiene($seguro, '->prepare('));
verificar('Sin exec() directo de SQL', !tiene($seguro, '->exec('));
verificar('Sin variables concatenadas dentro de sentencias SQL', !preg_match('/"\s*(UPDATE|INSERT|DELETE|SELECT)\b[^"]*\$/i', $seguro));
verificar('Codificacion contextual de salida (htmlspecialchars)', tiene($seguro, 'htmlspecialchars('));
verificar('Validacion del lado servidor (FILTER_VALIDATE_INT + preg_match)', tiene($seguro, 'FILTER_VALIDATE_INT') && tiene($seguro, 'preg_match('));
verificar('display_errors desactivado', (bool)preg_match("/ini_set\('display_errors',\s*'0'\)/", $seguro));
verificar('Manejador central de excepciones (set_exception_handler)', tiene($seguro, 'set_exception_handler('));
verificar('No se imprime el detalle de la excepcion al usuario', !tiene($seguro, 'getTraceAsString') && !preg_match('/echo[^;]*\$e->/', $seguro));
verificar('Cookie de sesion HttpOnly y SameSite', tiene($seguro, "'httponly' => true") && tiene($seguro, "'samesite'"));
verificar('Cabeceras Content-Security-Policy y X-Frame-Options', tiene($seguro, 'Content-Security-Policy') && tiene($seguro, 'X-Frame-Options'));
verificar("CSP sin 'unsafe-inline' en default-src", !preg_match("/default-src[^;\"]*'unsafe-inline'/", $seguro));
verificar('Sin texto suelto despues de </html>', preg_match('/<\/html>\s*$/', $seguro) === 1);

echo PHP_EOL . "== proveedor_vulnerable.php: la linea base conserva sus debilidades ==" . PHP_EOL;
linea_base('Sin token CSRF', !tiene($vuln, 'csrf_token'));
linea_base('SQL concatenado con entrada del usuario (SQL Injection)', (bool)preg_match('/"\s*UPDATE\b[^"]*\$/i', $vuln));
linea_base('Salida sin escapar (XSS)', !tiene($vuln, 'htmlspecialchars('));
linea_base('display_errors activo (fuga de stack trace)', tiene($vuln, "ini_set('display_errors', '1')"));

echo PHP_EOL;
if ($fallos > 0) {
    echo "RESULTADO: $fallos verificacion(es) fallida(s)." . PHP_EOL;
    exit(1);
}
echo 'RESULTADO: todos los controles obligatorios estan presentes.' . PHP_EOL;
exit(0);
