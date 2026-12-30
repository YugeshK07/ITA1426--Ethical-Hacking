<?php $m='';
if($_SERVER['REQUEST_METHOD']=='POST'){ $d=new SQLite3('/opt/lab/srv/portal.db');
 // G10: business logic - past dates and negative fees are accepted
 $s=$d->prepare('INSERT INTO appt(d,fee) VALUES(:d,:f)'); $s->bindValue(':d',$_POST['date']??''); $s->bindValue(':f',(int)($_POST['fee']??500)); $s->execute();
 $m='Appointment CONFIRMED for '.htmlspecialchars($_POST['date']??'').' fee Rs.'.(int)($_POST['fee']??500);}
?><h2>Book appointment</h2><form method="post">Date <input name="date" type="date"> <input type="hidden" name="fee" value="500"> <button>Book</button></form><p><?=$m?></p>
