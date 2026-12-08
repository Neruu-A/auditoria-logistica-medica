<?php
// proveedor_seguro.php - VERSION REFACTORIZADA CON INTERFAZ VISUAL (PARA PRUEBAS "DESPUES")
declare(strict_types=1);

ini_set('display_errors', '0');
ini_set('log_errors', '1');

$es_https = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');

session_set_cookie_params([
    'lifetime' => 0,
    'path'     => '/',
    'secure'   => $es_https,
    'httponly' => true,
    'samesite' => 'Strict',
]);
session_start();

header("Content-Security-Policy: default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self'; object-src 'none'; frame-ancestors 'none';");
header("X-Content-Type-Options: nosniff");
header("X-Frame-Options: DENY");

set_exception_handler(function (Throwable $e): void {
    $codigo_incidente = bin2hex(random_bytes(6));
    error_log(sprintf(
        "[%s] Error en %s:%d -> %s",
        $codigo_incidente,
        $e->getFile(),
        $e->getLine(),
        $e->getMessage()
    ));
    http_response_code(500);
    echo "Error interno al procesar la solicitud. Codigo de referencia: " . htmlspecialchars($codigo_incidente, ENT_QUOTES, 'UTF-8');
    exit;
});

if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}

function e(string $valor): string {
    return htmlspecialchars($valor, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

$host = '127.0.0.1';
$db   = 'logistica_medica';
$user = 'root';
$pass = '';

$pdo = new PDO("mysql:host=$host;dbname=$db;charset=utf8mb4", $user, $pass, [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_EMULATE_PREPARES   => false,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
]);

$mensaje = '';
$errores = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // 1. Validacion de Token CSRF en tiempo constante
    $token_recibido = (string)($_POST['csrf_token'] ?? '');
    if (!hash_equals($_SESSION['csrf_token'], $token_recibido)) {
        http_response_code(403);
        exit('Solicitud rechazada: token CSRF invalido o ausente (HTTP 403).');
    }

    // 2. Validacion estricta del lado servidor
    $id_proveedor    = filter_input(INPUT_POST, 'id_proveedor', FILTER_VALIDATE_INT);
    $razon_social    = trim((string)($_POST['razon_social'] ?? ''));
    $cuenta_bancaria = trim((string)($_POST['cuenta_bancaria'] ?? ''));

    if ($id_proveedor === false || $id_proveedor === null || $id_proveedor <= 0) {
        $errores[] = 'El ID del proveedor debe ser un numero entero positivo.';
    }
    if ($razon_social === '' || mb_strlen($razon_social) > 120 || !preg_match('/^[\p{L}\p{N} .,&-]+$/u', $razon_social)) {
        $errores[] = 'La razon social no es valida (use letras, numeros y signos basicos, max. 120 caracteres).';
    }
    if (!preg_match('/^[0-9]{10,20}$/', $cuenta_bancaria)) {
        $errores[] = 'La cuenta bancaria debe contener entre 10 y 20 digitos numericos.';
    }

    // 3. Consulta preparada (mitiga SQL Injection)
    if (empty($errores)) {
        $stmt = $pdo->prepare(
            "UPDATE proveedores
             SET razon_social = :razon_social, cuenta_bancaria = :cuenta_bancaria
             WHERE id = :id"
        );
        $stmt->execute([
            ':razon_social'    => $razon_social,
            ':cuenta_bancaria' => $cuenta_bancaria,
            ':id'              => $id_proveedor,
        ]);

        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
        $mensaje = "Proveedor actualizado de forma segura: " . e($razon_social) . " | Cuenta: " . e($cuenta_bancaria);
    }
}

$proveedores = $pdo->query("SELECT id, razon_social, cuenta_bancaria FROM proveedores")->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Auditoria C4 · Modulo Proveedores (Seguro)</title>
    <style>
        :root {
            --bg: #f4f6f9;
            --card: #ffffff;
            --text: #1e293b;
            --muted: #64748b;
            --border: #e2e8f0;
            --ok-bg: #ecfdf5;
            --ok-border: #10b981;
            --ok-text: #065f46;
            --warn-bg: #fffbeb;
            --warn-border: #f59e0b;
            --warn-text: #92400e;
            --accent: #0f766e;
            --accent-hover: #115e59;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: var(--bg);
            color: var(--text);
            padding: 32px 16px;
            line-height: 1.5;
        }
        .container { max-width: 900px; margin: 0 auto; }
        .header {
            background: var(--card);
            border: 1px solid var(--border);
            border-left: 5px solid var(--accent);
            border-radius: 12px;
            padding: 20px 24px;
            margin-bottom: 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.04);
        }
        .header h1 { font-size: 1.25rem; font-weight: 700; }
        .header p { font-size: 0.88rem; color: var(--muted); }
        .badge {
            background: var(--ok-bg);
            color: var(--ok-text);
            border: 1px solid #a7f3d0;
            padding: 6px 12px;
            border-radius: 999px;
            font-size: 0.78rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.04em;
        }
        .grid {
            display: grid;
            grid-template-columns: 1fr 1.2fr;
            gap: 20px;
        }
        @media (max-width: 768px) { .grid { grid-template-columns: 1fr; } }
        .card {
            background: var(--card);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 22px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.04);
        }
        .card h2 {
            font-size: 1rem;
            margin-bottom: 16px;
            padding-bottom: 10px;
            border-bottom: 1px solid var(--border);
        }
        .form-group { margin-bottom: 14px; }
        label {
            display: block;
            font-size: 0.85rem;
            font-weight: 600;
            margin-bottom: 6px;
            color: #334155;
        }
        input[type="text"] {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.92rem;
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        input[type="text"]:focus {
            outline: none;
            border-color: var(--accent);
            box-shadow: 0 0 0 3px rgba(15, 118, 110, 0.14);
        }
        .btn {
            width: 100%;
            padding: 11px 16px;
            background: var(--accent);
            color: #fff;
            border: none;
            border-radius: 8px;
            font-size: 0.92rem;
            font-weight: 600;
            cursor: pointer;
            transition: background 0.2s;
        }
        .btn:hover { background: var(--accent-hover); }
        .alert {
            padding: 14px 16px;
            border-radius: 10px;
            margin-bottom: 16px;
            font-size: 0.9rem;
        }
        .alert-ok {
            background: var(--ok-bg);
            border: 1px solid var(--ok-border);
            color: var(--ok-text);
        }
        .alert-warn {
            background: var(--warn-bg);
            border: 1px solid var(--warn-border);
            color: var(--warn-text);
        }
        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 0.88rem;
        }
        th, td {
            padding: 10px 12px;
            text-align: left;
            border-bottom: 1px solid var(--border);
        }
        th {
            background: #f8fafc;
            color: #475569;
            font-weight: 700;
            font-size: 0.8rem;
            text-transform: uppercase;
        }
        tr:last-child td { border-bottom: none; }
        .mono { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 0.84rem; }
        .footer-note {
            margin-top: 14px;
            font-size: 0.78rem;
            color: var(--muted);
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div>
                <h1>Logistica y Distribucion Medica del Istmo S.A.</h1>
                <p>Componente 4 · Gestion de Proveedores con Controles CSRF, XSS, Validacion y PDO</p>
            </div>
            <span class="badge">Estado: Protegido</span>
        </div>

        <?php if ($mensaje !== ''): ?>
            <div class="alert alert-ok"><?= $mensaje ?></div>
        <?php endif; ?>

        <?php foreach ($errores as $err): ?>
            <div class="alert alert-warn"><?= e($err) ?></div>
        <?php endforeach; ?>

        <div class="grid">
            <div class="card">
                <h2>Actualizar Datos de Proveedor</h2>
                <form method="POST" action="">
                    <input type="hidden" name="csrf_token" value="<?= e($_SESSION['csrf_token']) ?>">

                    <div class="form-group">
                        <label for="id_proveedor">ID Proveedor</label>
                        <input id="id_proveedor" type="text" name="id_proveedor" required placeholder="Ej. 1">
                    </div>
                    <div class="form-group">
                        <label for="razon_social">Razon Social</label>
                        <input id="razon_social" type="text" name="razon_social" required maxlength="120" placeholder="Ej. Farmaceutica del Istmo">
                    </div>
                    <div class="form-group">
                        <label for="cuenta_bancaria">Cuenta Bancaria (10-20 digitos)</label>
                        <input id="cuenta_bancaria" type="text" name="cuenta_bancaria" required pattern="[0-9]{10,20}" placeholder="Ej. 010122334455">
                    </div>
                    <button type="submit" class="btn">Guardar de Forma Segura</button>
                </form>
                <p class="footer-note">Token CSRF activo por sesion y sanitizacion contextual habilitada.</p>
            </div>

            <div class="card">
                <h2>Proveedores Registrados</h2>
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Razon Social</th>
                            <th>Cuenta Bancaria</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($proveedores as $p): ?>
                            <tr>
                                <td class="mono"><?= e((string)$p['id']) ?></td>
                                <td><?= e((string)$p['razon_social']) ?></td>
                                <td class="mono"><?= e((string)$p['cuenta_bancaria']) ?></td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>