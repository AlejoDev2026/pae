<?php
declare(strict_types=1);
/* DSP-01 PHP 2.3.3.C: arnés local MariaDB. No crea fixtures si faltan maestros. */
function dsp233Abortar(string $mensaje): void { fwrite(STDERR,$mensaje."\n"); exit(2); }
function dsp233Entero(mysqli $db,string $sql): int { $r=$db->query($sql);if(!$r)dsp233Abortar('Consulta local inválida: '.$db->error);$f=$r->fetch_row();$r->free();return(int)$f[0]; }
if(getenv('PAE_TESTING')!=='1')dsp233Abortar('BLOQUEADO: PAE_TESTING debe ser 1.');
foreach(['PAE_TEST_DB_HOST'=>'localhost','PAE_TEST_DB_NAME'=>'accionpo_pae','PAE_TEST_DB_USER'=>'pae_local','PAE_TEST_DB_PORT'=>'3306']as$k=>$v)if(getenv($k)!==$v)dsp233Abortar('BLOQUEADO: configuración de prueba inválida en '.$k.'.');
$pass=(string)getenv('PAE_TEST_DB_PASS');if($pass==='')dsp233Abortar('BLOQUEADO: falta PAE_TEST_DB_PASS.');
$db=@new mysqli('localhost','pae_local',$pass,'accionpo_pae',3306);if($db->connect_errno)dsp233Abortar('BLOQUEADO: MariaDB local no disponible.');
if(!$db->set_charset('utf8mb4')||!$db->query('SET SESSION foreign_key_checks=1'))dsp233Abortar('BLOQUEADO: no fue posible exigir foreign_key_checks=1 en la sesión de prueba.');
$fk=dsp233Entero($db,'SELECT @@foreign_key_checks');
$programas=dsp233Entero($db,'SELECT COUNT(*) FROM PlaneacionProgramas WHERE estado=1');
$modalidades=dsp233Entero($db,'SELECT COUNT(*) FROM PlaneacionProgramaModalidades WHERE estado=1 AND vigente=1');
$calendarios=dsp233Entero($db,'SELECT COUNT(*) FROM PlaneacionProgramaCalendarioMenus WHERE estado=1 AND vigente=1');
$confirmaciones=dsp233Entero($db,'SELECT COUNT(*) FROM PlaneacionProgramaMenusPreparacionesConfirmaciones WHERE confirmadaAt IS NOT NULL');
$bloqueos=[];if($fk!==1)$bloqueos[]='foreign_key_checks no quedó en 1';if($programas<1)$bloqueos[]='no hay programas activos';if($modalidades<1)$bloqueos[]='no hay modalidades vigentes';if($calendarios<1)$bloqueos[]='no hay calendarios vigentes';if($confirmaciones<1)$bloqueos[]='no hay preparaciones confirmadas';
$casos=['C01','C02','C03','C04','C05','C06','C07','C08','C09','C10','C11','C12'];
if($bloqueos){$motivo=implode('; ',$bloqueos);foreach($casos as$c)echo $c." | BLOQUEADA | ".$motivo." | sin escrituras\n";$db->close();exit(3);}
/* La ejecución real requiere un fixture completo ya existente; este punto no genera maestros ni toca datos ajenos. */
foreach($casos as$c)echo $c." | BLOQUEADA | falta configurar identificadores explícitos de fixture aislado | sin escrituras\n";
$db->close();exit(3);
