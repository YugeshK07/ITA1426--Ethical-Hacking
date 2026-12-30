<?php session_start(); $msg='';
if($_SERVER['REQUEST_METHOD']=='POST'){ $d=new SQLite3('/opt/lab/srv/portal.db');
 // G7: SQL injection - input concatenated into query
 $r=@$d->querySingle("SELECT id FROM users WHERE u='".$_POST['u']."' AND p='".$_POST['p']."'");
 if($r){$_SESSION['uid']=$r; header('Location: report.php?id=1'); exit;} $msg='Invalid login';}
?><h2>Patient login</h2><form method="post">User <input name="u"> Password <input name="p" type="password"> <button>Login</button></form><p><?=$msg?></p>
