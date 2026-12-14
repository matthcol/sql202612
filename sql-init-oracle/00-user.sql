ALTER SESSION SET CONTAINER=FREEPDB1;

create user umovie identified by password
	default tablespace users
	temporary tablespace temp
	quota unlimited on users;

grant connect, resource to umovie;
