-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 07-12-2026 a las 06:21:13
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `logistica_medica`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auditoria_proveedores`
--

CREATE TABLE `auditoria_proveedores` (
  `id_auditoria` int(11) NOT NULL,
  `id_proveedor` int(11) NOT NULL,
  `razon_social_anterior` varchar(150) DEFAULT NULL,
  `razon_social_nueva` varchar(150) DEFAULT NULL,
  `cuenta_anterior` varchar(30) DEFAULT NULL,
  `cuenta_nueva` varchar(30) DEFAULT NULL,
  `usuario_bd` varchar(100) DEFAULT NULL,
  `fecha_cambio` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `auditoria_proveedores`
--

INSERT INTO `auditoria_proveedores` (`id_auditoria`, `id_proveedor`, `razon_social_anterior`, `razon_social_nueva`, `cuenta_anterior`, `cuenta_nueva`, `usuario_bd`, `fecha_cambio`) VALUES
(1, 1, 'Farmaceutica del Istmo', 'Farmaceutica del Istmo', 'caraterinvalido', '010122334455', 'root@localhost', '2026-12-06 19:40:11'),
(2, 1, 'Farmaceutica del Istmo', 'Farmaceutica del Istmo', '010122334455', 'caraterinvalido', 'root@localhost', '2026-12-06 19:40:23'),
(3, 1, 'Farmaceutica del Istmo', 'Farmaceutica del ivan', 'caraterinvalido', '010122334455', 'root@localhost', '2026-12-06 19:40:42'),
(4, 1, 'Farmaceutica del ivan', 'Farmaceutica del ivan', '010122334455', '1', 'root@localhost', '2026-12-06 19:43:44'),
(5, 1, 'Farmaceutica del ivan', 'Farmaceutica del ivan', '1', '010122334455', 'root@localhost', '2026-12-06 19:43:59'),
(6, 1, 'Farmaceutica del ivan', 'Farmaceutica del ivan', '010122334455', '999988887777', 'root@localhost', '2026-12-06 19:47:22'),
(7, 1, 'Farmaceutica del ivan', 'pruebadefalla', '999988887777', '080119941905', 'root@localhost', '2026-12-06 19:52:36'),
(8, 1, 'pruebadefalla', 'Farmaceutica del Istmo', '080119941905', '010122334455', 'root@localhost', '2026-12-06 19:53:31'),
(9, 1, 'Farmaceutica del Istmo', 'Farmaceutica del Istmo', '010122334455', '999988887777', 'root@localhost', '2026-12-06 20:52:36'),
(10, 1, 'Farmaceutica del Istmo', 'sintoken', '999988887777', '010122334450', 'root@localhost', '2026-12-06 20:52:46'),
(11, 1, 'sintoken', 'sintoken', '010122334450', '0101223319054', 'root@localhost', '2026-12-06 20:53:56'),
(12, 1, 'sintoken', 'Farmaceutica del Istmo', '0101223319054', '01012230101', 'root@localhost', '2026-12-06 20:55:43'),
(13, 1, 'Farmaceutica del Istmo', 'Farmaceutica del Istmo', '01012230101', '999988887777', 'root@localhost', '2026-12-06 21:21:36'),
(14, 1, 'Farmaceutica del Istmo', 'pruebaerror', '999988887777', '1', 'root@localhost', '2026-12-06 21:21:57'),
(15, 1, 'pruebaerror', 'sintoken', '1', '1212121212', 'root@localhost', '2026-12-06 21:29:56'),
(16, 2, 'Farmaceutica del ivan', 'Farmaceutica del ivan', '0101223344584', '99999999999999', 'root@localhost', '2026-12-06 21:37:21'),
(17, 1, 'sintoken', 'Farmaceutica del ivan', '1212121212', '010122334455', 'root@localhost', '2026-12-06 21:37:34'),
(18, 2, 'Farmaceutica del ivan', 'Prueba CSRF', '99999999999999', '99999999999999', 'root@localhost', '2026-12-06 21:47:33'),
(19, 1, 'Farmaceutica del ivan', 'SQLi', '010122334455', '1', 'root@localhost', '2026-12-06 21:47:33'),
(20, 2, 'Prueba CSRF', 'SQLi', '99999999999999', '1', 'root@localhost', '2026-12-06 21:47:33'),
(21, 2, 'SQLi', '<img src=x onerror=alert(1)>', '1', '1111111111', 'root@localhost', '2026-12-06 21:47:33'),
(22, 2, '<img src=x onerror=alert(1)>', 'Farmaceutica del ivan', '1111111111', '0101223344584', 'root@localhost', '2026-12-06 21:47:34'),
(23, 2, 'Farmaceutica del ivan', 'Prueba CSRF', '99999999999999', '99999999999999', 'root@localhost', '2026-12-06 22:47:13'),
(24, 1, 'Farmaceutica del ivan', 'SQLi', '010122334455', '1', 'root@localhost', '2026-12-06 22:47:13'),
(25, 2, 'Prueba CSRF', 'SQLi', '99999999999999', '1', 'root@localhost', '2026-12-06 22:47:13'),
(26, 2, 'SQLi', '<img src=x onerror=alert(1)>', '1', '1111111111', 'root@localhost', '2026-12-06 22:47:13'),
(27, 2, '<img src=x onerror=alert(1)>', 'Farmaceutica del ivan', '1111111111', '0101223344584', 'root@localhost', '2026-12-06 22:47:13'),
(28, 2, 'Farmaceutica del ivan', 'Prueba CSRF', '99999999999999', '99999999999999', 'root@localhost', '2026-12-06 22:48:51'),
(29, 1, 'Farmaceutica del ivan', 'SQLi', '010122334455', '1', 'root@localhost', '2026-12-06 22:48:51'),
(30, 2, 'Prueba CSRF', 'SQLi', '99999999999999', '1', 'root@localhost', '2026-12-06 22:48:51'),
(31, 2, 'SQLi', '<img src=x onerror=alert(1)>', '1', '1111111111', 'root@localhost', '2026-12-06 22:48:51'),
(32, 2, '<img src=x onerror=alert(1)>', 'Farmaceutica del ivan', '1111111111', '0101223344584', 'root@localhost', '2026-12-06 22:48:52'),
(33, 2, 'Farmaceutica del ivan', 'Prueba CSRF', '99999999999999', '99999999999999', 'root@localhost', '2026-12-06 22:50:22'),
(34, 1, 'Farmaceutica del ivan', 'SQLi', '010122334455', '1', 'root@localhost', '2026-12-06 22:50:22'),
(35, 2, 'Prueba CSRF', 'SQLi', '99999999999999', '1', 'root@localhost', '2026-12-06 22:50:22'),
(36, 2, 'SQLi', '<img src=x onerror=alert(1)>', '1', '1111111111', 'root@localhost', '2026-12-06 22:50:22'),
(37, 2, '<img src=x onerror=alert(1)>', 'Farmaceutica del ivan', '1111111111', '0101223344584', 'root@localhost', '2026-12-06 22:50:23'),
(38, 2, 'Farmaceutica del ivan', 'Prueba CSRF', '99999999999999', '99999999999999', 'root@localhost', '2026-12-06 22:50:57'),
(39, 1, 'Farmaceutica del ivan', 'SQLi', '010122334455', '1', 'root@localhost', '2026-12-06 22:50:57'),
(40, 2, 'Prueba CSRF', 'SQLi', '99999999999999', '1', 'root@localhost', '2026-12-06 22:50:57'),
(41, 2, 'SQLi', '<img src=x onerror=alert(1)>', '1', '1111111111', 'root@localhost', '2026-12-06 22:50:57'),
(42, 2, '<img src=x onerror=alert(1)>', 'Farmaceutica del ivan', '1111111111', '0101223344584', 'root@localhost', '2026-12-06 22:50:58'),
(43, 1, 'Farmaceutica del ivan', '', '010122334455', '1111111111111111111', 'root@localhost', '2026-12-06 22:53:21');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `proveedores`
--

CREATE TABLE `proveedores` (
  `id` int(11) NOT NULL,
  `razon_social` varchar(150) NOT NULL,
  `cuenta_bancaria` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `proveedores`
--

INSERT INTO `proveedores` (`id`, `razon_social`, `cuenta_bancaria`) VALUES
(1, 'Farmaceutica del ivan', '010122334455'),
(2, 'Farmaceutica del ivan', '99999999999999');

--
-- Disparadores `proveedores`
--
DELIMITER $$
CREATE TRIGGER `trg_auditoria_proveedores_update` AFTER UPDATE ON `proveedores` FOR EACH ROW BEGIN
    IF OLD.razon_social <> NEW.razon_social OR OLD.cuenta_bancaria <> NEW.cuenta_bancaria THEN
        INSERT INTO auditoria_proveedores (
            id_proveedor,
            razon_social_anterior,
            razon_social_nueva,
            cuenta_anterior,
            cuenta_nueva,
            usuario_bd
        ) VALUES (
            NEW.id,
            OLD.razon_social,
            NEW.razon_social,
            OLD.cuenta_bancaria,
            NEW.cuenta_bancaria,
            CURRENT_USER()
        );
    END IF;
END
$$
DELIMITER ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `auditoria_proveedores`
--
ALTER TABLE `auditoria_proveedores`
  ADD PRIMARY KEY (`id_auditoria`);

--
-- Indices de la tabla `proveedores`
--
ALTER TABLE `proveedores`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `auditoria_proveedores`
--
ALTER TABLE `auditoria_proveedores`
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;

--
-- AUTO_INCREMENT de la tabla `proveedores`
--
ALTER TABLE `proveedores`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
