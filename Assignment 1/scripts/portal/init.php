<?php $d=new SQLite3('/opt/lab/srv/portal.db');
$d->exec("CREATE TABLE users(id INTEGER PRIMARY KEY,u TEXT,p TEXT,role TEXT);
INSERT INTO users VALUES(1,'admin','admin','admin'),(2,'ravi','ravi@123','patient'),(3,'meena','meena@123','patient');
CREATE TABLE reports(id INTEGER PRIMARY KEY,owner INT,body TEXT);
INSERT INTO reports VALUES(1,2,'DUMMY report: Ravi - blood test normal'),(2,3,'DUMMY report: Meena - ECG review');
CREATE TABLE appt(id INTEGER PRIMARY KEY,d TEXT,fee INT);");
