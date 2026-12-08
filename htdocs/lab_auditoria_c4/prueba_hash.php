<?php
$claveOriginal = 'LogisticaMedica#2026';
$hashGenerado = password_hash($claveOriginal, PASSWORD_DEFAULT);
$verificacionOk = password_verify($claveOriginal, $hashGenerado);
$verificacionFalsa = password_verify('ClaveIncorrecta', $hashGenerado);

header('Content-Type: text/plain; charset=utf-8');
echo "Clave original: " . $claveOriginal . PHP_EOL;
echo "Hash generado (incluye salt aleatorio): " . $hashGenerado . PHP_EOL;
echo "Verificación con clave correcta: " . ($verificacionOk ? 'VÁLIDA' : 'INVÁLIDA') . PHP_EOL;
echo "Verificación con clave incorrecta: " . ($verificacionFalsa ? 'VÁLIDA' : 'INVÁLIDA') . PHP_EOL;