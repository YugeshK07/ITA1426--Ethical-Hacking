<?php session_start(); if(empty($_SESSION['uid'])){header('Location: login.php');exit;}
$d=new SQLite3('/opt/lab/srv/portal.db');
// G8: IDOR - no check that the report belongs to the logged-in patient
echo "<h2>Medical report</h2><p>Logged in as user ".(int)$_SESSION['uid']."</p><p>".$d->querySingle("SELECT body FROM reports WHERE id=".(int)($_GET['id']??1))."</p>";
