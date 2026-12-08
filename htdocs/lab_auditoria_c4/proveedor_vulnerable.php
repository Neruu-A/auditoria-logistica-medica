<?php
// proveedor_vulnerable.php - VERSIÓN VULNERABLE CON INTERFAZ VISUAL (PARA PRUEBAS "ANTES")
ini_set('display_errors', '1');
error_reporting(E_ALL);

$host = '127.0.0.1';
$db   = 'logistica_medica';
$user = 'root';$pass = '';

$pdo = new PDO("mysql:host=$host;dbname=$db;charset=utf8mb4", $user,$pass, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
]);

$alerta_html = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $id_proveedor    =$_POST['id_proveedor'] ?? '';
    $razon_social    =$_POST['razon_social'] ?? '';
    $cuenta_bancaria =$_POST['cuenta_bancaria'] ?? '';

    // VULNERABLE A CSRF: no valida token ni origen de petición
    // VULNERABLE A SQL INJECTION: concatena entradas directamente en el SQL
    $sql = "UPDATE proveedores SET razon_social = '$razon_social', cuenta_bancaria = '$cuenta_bancaria' WHERE id =$id_proveedor";
    $pdo->exec($sql);

    // VULNERABLE A XSS: renderiza entrada sin escapar
    $alerta_html = "<div class='alert alert-danger'>"
        . "<strong>Actualización ejecutada (sin validar):</strong> "
        . "Proveedor: " . $razon_social . " | Cuenta: " . $cuenta_bancaria
        . "</div>";
}

$proveedores =$pdo->query("SELECT id, razon_social, cuenta_bancaria FROM proveedores")->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Auditoría C4 · Módulo Proveedores (Vulnerable)</title>
    <style>
        :root {
            --bg: #f4f6f9;
            --card: #ffffff;
            --text: #1e293b;
            --muted: #64748b;
            --border: #e2e8f0;
            --danger-bg: #fef2f2;
            --danger-border: #ef4444;
            --danger-text: #991b1b;
            --accent: #dc2626;
            --accent-hover: #b91c1c;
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
            background: var(--danger-bg);
            color: var(--danger-text);
            border: 1px solid #fecaca;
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
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.12);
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
            margin-bottom: 20px;
            font-size: 0.9rem;
        }
        .alert-danger {
            background: var(--danger-bg);
            border: 1px solid var(--danger-border);
            color: var(--danger-text);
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
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div>
                <h1>Logística y Distribución Médica del Istmo S.A.</h1>
                <p>Componente 4 · Gestión de Proveedores y Cuentas Bancarias (Entorno de Prueba)</p>
            </div>
            <span class="badge">Estado: Vulnerable</span>
        </div>

        <?= $alerta_html ?>

        <div class="grid">
            <div class="card">
                <h2>Actualizar Datos de Proveedor</h2>
                <form method="POST" action="">
                    <div class="form-group">
                        <label for="id_proveedor">ID Proveedor</label>
                        <input id="id_proveedor" type="text" name="id_proveedor" placeholder="Ej. 1 o 1 OR 1=1">
                    </div>
                    <div class="form-group">
                        <label for="razon_social">Razón Social</label>
                        <input id="razon_social" type="text" name="razon_social" placeholder="Ej. <script>alert('XSS')</script>">
                    </div>
                    <div class="form-group">
                        <label for="cuenta_bancaria">Cuenta Bancaria</label>
                        <input id="cuenta_bancaria" type="text" name="cuenta_bancaria" placeholder="Ej. 999900001111">
                    </div>
                    <button type="submit" class="btn">Guardar Cambios</button>
                </form>
            </div>

            <div class="card">
                <h2>Proveedores Registrados</h2>
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Razón Social</th>
                            <th>Cuenta Bancaria</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($proveedores as$p): ?>
                            <tr>
                                <td class="mono"><?= $p['id'] ?></td>
                                <td><?= $p['razon_social'] ?></td>
                                <td class="mono"><?= $p['cuenta_bancaria'] ?></td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>