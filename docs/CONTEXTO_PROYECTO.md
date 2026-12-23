# Contexto PAE — Planeación Alimentaria
Corte documental: 23 de diciembre de 2026. Sistema de planeación de alimentación escolar: programas, instituciones y sedes, configuración alimentaria, coberturas, rutas, menús, preparaciones, gramajes, calendario, minutas y despachos. Mantener separación de Logística.
## Entorno conocido
- Repositorio local reportado: `E:/proyectos 2026/pae`; verificar ruta real.
- Windows, XAMPP en E:, MariaDB local 10.11.19, base accionpo_pae, localhost:3306, usuario local dedicado y PAE_TESTING=1. No almacenar credenciales.
- PHP CLI de XAMPP (`E:/xampp/php/php.exe`) reportado 8.5.13: solo entorno local.
- Backend productivo: PHP 7.2.34 bajo LiteSpeed. Intérprete de compatibilidad obligatorio: `E:/herramientas/php-7.2.34/php.exe`. Ningún paquete se declara compatible sin lint y pruebas con ese intérprete. No asumir equivalencia entre versiones.
- Credenciales de MariaDB local (usuario `pae_local`): solo por variables de proceso; no documentar ni versionar.
- Producción cPanel, MariaDB 11.4.14-cll-lve reportada. No conectar ni escribir sin autorización.
- Frontend React; servicios PHP bajo backend-reference/servicesPae/PlaneacionAlimentaria según rutas conocidas. Confirmar estructura real.
