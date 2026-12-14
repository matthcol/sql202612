-- 
-- Oracle : https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/index.html
-- Postgresql : https://www.postgresql.org/docs/19/index.html
-- Microsoft SQL Server : https://learn.microsoft.com/en-us/sql/sql-server/?view=sql-server-ver17


-- SQL : queries
select * from person;
select count(*) from person; -- 49658

select * from movie;
select count(*) from movie; -- 1191

select * from play;

select * from have_genre;


-- filtrage : selection
select * from movie where year = 1984;

select * from movie where title = 'The Terminator';
select * from movie where title = 'the terminator';  -- no result, postgresql is CS (Case Sensitive)

select * from movie where title like '%Terminator%';
select * from movie where title like '%terminator%'; -- no result, postgresql is CS (Case Sensitive)
select * from movie where title ilike '%terminator%'; -- operator Postgresql CI (hors standard)
select * from movie where lower(title) like '%terminator%'; -- idem en mode standard

-- opérateurs de comparaison: 
--   =  <> !=
--   >  >=  <=  <  BETWEEN
select * from movie where year >= 2020;

select * 
from movie 
where 
	year >= 2020
	and year <> 2021  -- different
;

select * 
from movie 
where 
	year >= 2020
	and year != 2021  -- different
;

select * 
from movie 
where year between 1980 and 1989
order by year, title
;


-- prédicat opposé (NOT)
select * 
from movie 
where year not between 1920 and 2019
order by year, title
;

select *
from movie
where 
	year = 1984
	and title not like '%Terminator%'
;


select *
from movie
where duration is null;  -- duration non renseignée

-- films de 1983 dont la durée est renseignée
select * from movie where year = 1983 and duration is not null
;

-- films sans réalisateur
select * from movie where director_id is null;


-- apparté DML : ajout et modification
insert into movie (title, year) values ('Dune: Part Three', 2026);
select * from movie where year = 2026; -- id = 30825739
select * from movie where director_id is null;  -- Dune 3 is here

update movie 
set
	director_id = 999999999,
	duration = 150
where 
	id = 30825739
;
-- ERROR:  insert or update on table "movie" violates foreign key constraint "fk_movie_director"
-- Key (director_id)=(999999999) is not present in table "person". 

select * from person where name like '%Vill%';
-- 898288,	"Denis Villeneuve"

update movie 
set
	director_id = 898288,
	duration = 150
where 
	id = 30825739
;
select * from movie where year = 2026;


select
	title,
	year
from 
	movie
where
	year in (1998, 2001, 1956)
order by year, title
;

select
	title,
	year
from 
	movie
where
	year between 1990 and 1999
	and year not in (1994, 1997)
order by year, title
;


-- expressions régulières, regexp
select * 
from person
where name ~* '^ren[ée]e?( |$)'  -- operator PostgreSQL
;

select * 
from person
where regexp_like(name,'^ren[ée]e?( |$)', 'i')  -- fonction standard
;


-- équivalent avec OR et plain de like
select * 
from person
where 
	name like 'René %'
	or name like 'Rene %'
	or name like 'Renée %'
	or name like 'Renée %'
;


-- fonctions SQL en ligne
select
	title,
	lower(title) as title_lower,
	year
from movie
where year = 1984
;


select
	title,
	substring(title, 1, 3) as title3,
	year
from movie
where 
	substring(title, 1, 3) = 'The'
;

-- fonctions sur les textes
-- https://www.postgresql.org/docs/19/functions-string.html
-- * length
-- * lower / upper
-- * substring, left, right
-- * trim, replace, regexp_replace
-- * position
-- * concat (ou operator ||)

select trim('    123     soleil   ');  -- "123     soleil"
select replace('123     soleil', '  ', ' '); -- "123   soleil"
select regexp_replace('123     soleil', '[ ]{2,}', ' ');  -- "123 soleil"
select regexp_replace('+33 7 68-123.456', '[ .-]', '', 'g');


select 
	title,
	concat(title, ' (', year, ')') as title_year,
	title || ' (' ||  year ||  ')' as title_year2, -- ok PostgreSQL / Oracle / MariaDB (pas MSSQL)
	left(title, 4) as title_l4,
	right(title, 4) as title_r4,
	length(title) as title_length,
	position('the' in title) as pos_the
from movie
where year = 1984
;

-- fonctions et operateurs numériques
-- * opérateurs : + - * /
-- * abs
-- * round, flooor, ceil
-- * (trigo)
select
	title,
	year,
	year / 10 as decade,  -- postgresl => resultat entier, oracle resultat decimal
	year / 10.0 as year_div_10,
	floor(year / 10.0) as decade_standard,
	ceil(year / 10.0) as year_div_10_arrondi_sup,
	round(year / 10.0, 2) as year_div_10_arrondi_proche
from movie
where year in (1984, 1989, 2007, 2015)
;

-- fonctions sur les données temporelles
select * from person;

-- Oracle, type DATE en legacy a des heures, minutes et secondes
select sysdate; -- 14/12/26
alter session set nls_date_format = 'DD/MM/YYYY';
select sysdate; -- 14/12/2026
alter session set nls_date_format = 'HH24:MI:SS DD/MM/YYYY';
select sysdate; -- 14:44:12 14/12/2026

select
	current_date,
	current_timestamp,
	current_time
;

select
	current_date,
	truncate(current_date)
	current_timestamp
	-- current_time -- pas de type time en Oracle
from dual
;


-- NB
-- * extract : standard SQL (OK: PostgreSQL, Mariadb, Oracle ; KO: SQL Server)
-- * date_part / datepart : non standard (PostgreSQL, MSSQL)
select 
	id,
	name,
	birthdate,
	extract(year from birthdate) as birth_year,
	extract(month from birthdate) as birth_month,
	extract(day from birthdate) as birth_day,
	extract(hour from current_timestamp) as hour_now,
	date_part('year', birthdate) as birth_year2
from person
where extract(year from birthdate) = 1930
;

-- personnes qui auraient entre 90 et 100 ans aujourd'hui
SELECT -- 3 : projection
    *,
	AGE(CURRENT_DATE, birthdate) as age_interval,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, birthdate)) AS age_accompli,
	extract(year from current_date) - extract(year from birthdate) as age_fin_annee
FROM person  -- 1 : source
WHERE -- 2 : filtre 248 / 50000
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, birthdate))
    	BETWEEN 90 AND 100
	-- age_accompli between 90 and 100 -- ERROR:  column "age_accompli" does not exist
order by -- 4 : tri
	-- extract(month from birthdate) desc
	age_interval desc
;

-- films récents (année courante)
select 
	title,
	year
	-- extract(year from current_date) as current_year
from movie
where year = extract(year from current_date) ;

select 
	m.title,
	m.year
from movie m
where m.year = extract(year from current_date) ;


select *
from person
where 
	-- conversion implicite text => date
	-- birthdate between '1930-03-01' and '1930-06-30' 
	-- birthdate between '01/03/1930' and '30/06/1930' 

	-- conversion explicite
	birthdate between to_date('01/03/1930', 'DD/MM/YYYY') and to_date('30/06/1930', 'DD/MM/YYYY') 
order by birthdate
;

select * from person where name ~* 'fernandel|louis de';
insert into person (name, birthdate) values ('Louis de Funès', '1914-07-31');
insert into person (name, birthdate) values ('Fernandel', '08/05/1903');

-- PostgreSQL
show datestyle; -- "ISO, MDY"
set datestyle = DMY;
show datestyle; -- "ISO, DMY"

-- Oracle
SELECT * FROM NLS_SESSION_PARAMETERS;
alter session set nls_date_format = 'YYYY-MM-DD';
alter session set nls_date_format = 'DD/MM/YYYY';

-- fonction d'agrégation : mode vertical, réduction vers 1 valeur
select count(*) from movie;

select 
	count(*) as nb_movie,  -- 1192 : compte les lignes
	count(id) as nb_id, -- 1192 : nb de valeurs sur 1 colonne
	count(duration) as nb_duration, -- 1186 : nb de valeurs sur 1 colonne
	count(distinct year), -- 108  : compte les valeurs distinctes sur 1 colonne
	min(year) as first_year,
	max(year) as last_year,
	sum(duration) as total_duration,
	min(duration) as min_duration,
	max(duration) as max_duration,
	round(avg(duration), 2) as average_duration,
	round(stddev(duration), 2) as std_duration,
	round(variance(duration), 2) as var_duration,
	percentile_cont(0.25) within group (order by duration) as duration_quartile_1 -- 91
from movie;

select count(*) from movie where duration <= 91; -- 310
select count(*) from movie where duration >= 91; -- 896



select 
	string_agg(title, ', ') as titles,
	count(*) as nb_movie,
	min(year) as first_year,
	max(year) as last_year
from movie
where director_id = 898288;

select 
	string_agg(title, ', ' order by year) as titles,
	count(*) as nb_movie,
	min(year) as first_year,
	max(year) as last_year
from movie
where director_id = 898288;


select 
	year,
	count(*) as nb_movie,
	sum(duration) as total_duration
from movie
where year between 1980 and 1989
group by year
order by year;


select -- 5
	year,
	count(*) as nb_movie,
	sum(duration) as total_duration
from movie  -- 1
where year between 1980 and 1989  -- 2
group by year  -- 3
having count(*) >= 10  -- 4
order by nb_movie desc; -- 6


















































