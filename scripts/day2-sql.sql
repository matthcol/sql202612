select count(distinct year) as nb_year from movie;

select 
	*
from movie
where title like 'The Man%'
order by title;

select 
	title
from movie
where title like 'The Man%'
order by title;

select distinct
	title
from movie
where title like 'The Man%'
order by title;


select distinct
	year, duration
from movie
where year between 1980 and 1989
order by year, duration;

-- produit cartesien
select 
	m.id,
	m.title,
	m.year,
	m.duration,
	m.director_id,
	p.name
from 
	movie m,
	person p
where m.year = 1970
;

-- jointure interne: JOIN ou INNER JOIN
select 
	m.id,
	m.title,
	m.year,
	m.duration,
	m.director_id,
	p.name
from 
	movie m 
	join person p on m.director_id = p.id
where m.year = 1970
;

-- filmographie de Clint Eastwood en tant que réalisateur
select 
	m.title, 
	m.year, 
	p.name
from 
	movie m 
	join person p on m.director_id = p.id
where
	p.name = 'Clint Eastwood'
order by m.year desc;

select *
from person
where name = 'Clint Eastwood';


-- filmographie de Clint Eastwood en tant qu'acteur
select 
	p.name,
	m.year,
	m.title,
	pl.character
from 
	person p
	join play pl on p.id = pl.actor_id
	join movie m on m.id = pl.movie_id
where
	p.name = 'Clint Eastwood'
order by m.year
;

-- réduire la filmographie sur l'Inspecteur Harry
select
	p.name,
	m.year,
	m.title,
	pl.character
from
	person p
	join play pl on p.id = pl.actor_id
	join movie m on m.id = pl.movie_id
where
	p.name = 'Clint Eastwood'
	and pl.character like '%Harry%'
order by m.year
;

-- qui a joué James Bond (+ films) ?
select 
	p.name, 
	m.year,
	m.title, 
	pl.character
from 
	person p
	join play pl on p.id = pl.actor_id
	join movie m on m.id = pl.movie_id
where
	pl.character like '%James Bond%'
order by m.year;

-- idem, nom des acteurs uniquement
select distinct
    p.name
from person p
	join play pl on p.id = pl.actor_id
where
	pl.character like '%James Bond%'
order by
	p.name
;

-- idem, nb de films par acteurs (+ 1ère année et dernière année)
select
    p.name,
	-- count(distinct pl.movie_id) as nb_films,
	count(pl.movie_id) as nb_films,  -- l'association n'est pas répétée, le distinct n'est pas nécessaire ici
	min(m.year) as first_year,
	max(m.year) as last_year,
	max(m.year) - min(m.year) as delta_year
from
	person p
	join play pl on p.id = pl.actor_id
	join movie m on m.id = pl.movie_id
where
	pl.character like '%James Bond%'
	and p.name not in ('Bob Simmons', 'John Ketteringham', 'Frank Cousins')
group by
	p.id,
	p.name
order by
	nb_films desc
;

-- simplification PostgreSQL
select
	p.id, -- critère de groupage (primary key)
    p.name,  -- colonne de la même table en DF (dépendance fonctionnelle) avec la PK
	p.birthdate, -- colonne de la même table en DF (dépendance fonctionnelle) avec la PK
	count(pl.movie_id) as nb_films, 
	min(m.year) as first_year,
	max(m.year) as last_year,
	max(m.year) - min(m.year) as delta_year
from
	person p
	join play pl on p.id = pl.actor_id
	join movie m on m.id = pl.movie_id
where
	pl.character like '%James Bond%'
	and p.name not in ('Bob Simmons', 'John Ketteringham', 'Frank Cousins')
group by
	p.id  -- Primary Key
order by
	nb_films desc
;


-- jointure interne (mode pivot)
select 
	p.name,
	m.title,
	m.year
from
	person p,
	movie m
where
	m.director_id = p.id
	and p.name = 'Quentin Tarantino'
order by m.year
;

-- jointures externes
insert into movie 
	(title, year, duration)
values
	('Cry Macho', 2021, 104),
	('Juror #2', 2024, 114)
returning id, title;
	

-- NB: jointure interne fait disparaitre les lignes de movie sans correspondant côté réalisateur
select 
	m.id,
	m.title,
	m.year,
	m.director_id,
	p.name
from 
	movie m 
	join person p on p.id = m.director_id
where
	m.title in (
		'Cry Macho',
		'Juror #2',
		'Unforgiven',
		'The Man Who Knew Too Much',
		'Psycho',
		'Reservoir Dogs',
		'From Dusk Till Dawn'
	)
;

-- jointure externe à gauche (garde toutes les lignes du côté gauche)
select 
	m.id,
	m.title,
	m.year,
	m.director_id,
	p.name
from 
	movie m 
	left join person p on p.id = m.director_id
where
	m.title in (
		'Cry Macho',
		'Juror #2',
		'Unforgiven',
		'The Man Who Knew Too Much',
		'Psycho',
		'Reservoir Dogs',
		'From Dusk Till Dawn'
	)
;

-- jointures externes :
-- * LEFT JOIN ie LEFT OUTER JOIN
-- * RIGHT JOIN ie RIGHT OUTER JOIN
-- * FULL JOIN ie FULL OUTER JOIN

select *
from 
	person p
where 
	p.name in (
		'Steve McQueen',
		'Harrison Ford',
		'Clint Eastwood',
		'Quentin Tarantino',
		'Steven Spielberg',
		'Leonardo DiCaprio'
	)
;

-- FILMS REALISES
-- step 1 - jointure externe avec les films réalisés
-- step 2 - compter le nb de films

-- FILMS JOUES
-- step 3+4 : idem 1+2 avec films joués


select
	p.id,
	p.name,
	p.birthdate,
	m.id,
	m.title,
	m.director_id,
	age(current_date, birthdate) as age_interval,
	extract(year from current_date) - extract(year from birthdate) as age_fin_annee
from
	person p
	left join movie m on p.id = m.director_id
where
	p.name in (
		'Steve McQueen',
		'Harrison Ford',
		'Quentin Tarantino',
		'Clint Eastwood',
		'Steven Spielberg',
		'Leonardo DiCaprio'
	)
order by
	age_fin_annee desc
;

-- substitution de la valeur NULL:
-- * COALESCE (standard SQL)
-- * NVL, NVL2 (Oracle)
select 
	p.*,
	count(m.id) as nb_movie_directed,   -- compte 0 pour les personnes sans films réalisés
	-- count(*) as nb_movie_directed2  -- compte 1 pour les personnes sans films réalisés
	round(sum(m.duration) / 60.0, 2) as total_duration_directed,
	coalesce(round(sum(m.duration) / 60.0, 2), 0.0) as total_duration_directed_c,
	min(m.year) as first_year_directed,
	max(m.year) as last_year_directed
from 
	person p 
	left join movie m on p.id = m.director_id
where 
	p.name in (
		'Steve McQueen',
		'Harrison Ford',
		'Clint Eastwood',
		'Quentin Tarantino',
		'Steven Spielberg',
		'Leonardo DiCaprio'
	)
group by p.id, p.name, p.birthdate  -- nb : tous les critères si autre que PostgreSQL
order by p.name
;


select 
	p.*, 
	count(pl.movie_id) as nb_movie_played,
	min(m.year) as first_year_played,
	max(m.year) as last_year_played,
	coalesce(round(sum(m.duration) / 60.0, 2), 0.0) as total_duration_played
from 
	person p 
	left join play pl on p.id = pl.actor_id
	left join movie m on m.id = pl.movie_id
where 
	p.name in (
		'Steve McQueen',
		'Harrison Ford',
		'Clint Eastwood',
		'Quentin Tarantino',
		'Steven Spielberg',
		'Leonardo DiCaprio'
	)
group by p.id
order by p.name
;

-- les westerns de et avec Clint Eastwood
select 
	p.name,
	m.title,
	m.year,
	h.genre
from 
	person p 
	join movie m on p.id = m.director_id 
	join have_genre h on m.id = h.movie_id
	join play pl on pl.movie_id = m.id and pl.actor_id = p.id  -- double jointure
where 
	h.genre = 'Western'
	and p.name = 'Clint Eastwood'
order by m.year;

-- les westerns de Sergio Leone et avec Clint Eastwood
select 
	a.name as actor_name,
	d.name as director_name,
	m.title,
	m.year,
	h.genre
from 
	person d
	join movie m on d.id = m.director_id 
	join have_genre h on m.id = h.movie_id
	join play pl on pl.movie_id = m.id 
	join person a on pl.actor_id = a.id
where 
	h.genre = 'Western'
	and a.name = 'Clint Eastwood'
	and d.name = 'Sergio Leone'
order by m.year;


create index idx_person_name on person(name);
select * from pg_indexes where schemaname = 'public';

-- sous requêtes
select * -- uniquement les colonnes de la table movie
from movie
where director_id = (
	select id
	from person
	where name = 'Alfred Hitchcock'
);


-- si plusieurs resultats possibles : IN ou NOT IN
select * 
from movie
where director_id IN (
	select id
	from person
	where name = 'Steve McQueen'
);

-- films dont la durée est supérieure ou égale à 0.95 * max(duree)
select
	title,
	duration
from
	movie
where
	duration >= (
		select max(duration) * 0.95
		from movie
	)
order by duration desc
;

-- opérateur de comparaison dans des sous-requêtes
--  =, <>, >, >=, <, <=    :  OK si sous requete à 1 seule résultat (agregation ou valeur unique)
--  IN (=ANY), NOT IN (<>ALL) : meilleur si sous requete à plusieurs résultat

select
	title,
	duration
from
	movie
where
	duration >ALL (  -- > MAX
		select avg(duration)
		from movie
		group by year / 10
	)
;

select
	title,
	duration
from
	movie
where
	duration >ANY (  --  > MIN
		select avg(duration)
		from movie
		group by year / 10
	)
;

-- >ANY reformulé en sous requete x 2
select
	title,
	duration
from
	movie
where
	duration > ( 
		select min(avg_duration_decade)
		from (
			select avg(duration) as avg_duration_decade
			from movie
			group by year / 10
		)
	)
;

-- avec des sous-requetes, dans leur carrière
-- *1* acteurs non réalisateurs
select
	p.id,
	p.name,
	p.birthdate
from
	person p
where
	p.id in (
		select actor_id
		from play
	)
	and p.id not in (
		select director_id
		from movie
    	where director_id is not null
	)
order by p.name asc
;
-- *2* réalisateurs non acteurs
select
	p.id,
	p.name,
	p.birthdate
from
	person p
where
	p.id not in (
		select actor_id
		from play
	)
	and p.id in (
		select director_id
		from movie
    	where director_id is not null
	)
order by p.name asc
;
-- *3* acteurs et réalisateurs
select
	p.id,
	p.name,
	p.birthdate
from
	person p
where
	p.id in (
		select actor_id
		from play
	)
	and p.id in (
		select director_id
		from movie
    	where director_id is not null
	)
order by p.name asc
;
-- *4* ni acteurs ni réalisateurs
select
	p.id,
	p.name,
	p.birthdate
from
	person p
where
	p.id not in (
		select actor_id
		from play
	)
	and p.id not in (
		select director_id
		from movie
    	where director_id is not null
	)
order by p.name asc
; -- 2218
-- => ménage
delete
from
	person p
where
	p.id not in (
		select actor_id
		from play
	)
	and p.id not in (
		select director_id
		from movie
    	where director_id is not null
	)
; -- DELETE 2218


-- opérateurs ensemblistes
select * 
from person
where id in (
	select actor_id from play
	intersect
	select director_id from movie where director_id is not null
)
;

select * 
from person
where id in (
	select actor_id from play
	union
	select director_id from movie where director_id is not null
) -- tt le monde depuis le ménage
;
select count(*) from person;


select * 
from person
where id not in (
	select actor_id from play
	union
	select director_id from movie where director_id is not null
) -- plus personne depuis le ménage
;

insert into person (name) values ('Futur Acteur ou Réalisateur');
select * 
from person
where id not in (
	select actor_id from play
	union
	select director_id from movie where director_id is not null
) 
;


select * 
from person
where id in (
	select actor_id from play
	except
	select director_id from movie where director_id is not null
);

select * 
from person
where id in (
	select director_id from movie where director_id is not null
	except
	select actor_id from play
);

select 'person' as table_name, count(*) as row_count from person
union
select 'movie' as table_name, count(*) as row_count from movie
union
select 'play' as table_name, count(*) as row_count from play
union
select 'have_genre' as table_name, count(*) as row_count from have_genre
;

-- opérateurs ensemblistes dédoublonnent par défaut
-- pour garder les doublons utiliser ALL
select name from person where name like 'Steve Mc%'
union
select name from person where name like '% Eastwood'
;

select name from person where name like 'Steve Mc%'
union all
select name from person where name like '% Eastwood'
;


-- expression conditionnelle
-- * COALESCE : remplacer NULL par autre chose 
select 
	m.title,
	m.year,
	coalesce(p.name, '<NA>') as director
from 
	movie m
	left join person p on p.id = m.director_id
where 
	m.year > 2020
;

-- * ??? : remplacer une valeur par NULL (effacement)
insert into person (name, birthdate) values ('John Doe', '01/01/9999');
insert into person (name, birthdate) values ('Jane Doe', '01/01/9999');

select 
*	
from person
where name ~* 'j.* doe|spielberg|tarantino'
;
-- 229	"Steven Spielberg"	"1946-12-18"
-- 233	"Quentin Tarantino"	"1963-03-27"
-- 818582	"Max Spielberg"	
-- 818585	"Nancy Spielberg"	
-- 818587	"Sasha Spielberg"	
-- 2858333	"Justin Doescher"	
-- 3245539	"Sawyer Spielberg"	
-- 11903875	"John Doe"	"9999-01-01"
-- 11903876	"Jane Doe"	"9999-01-01"

select 
	id,
	name,
	nullif(birthdate, '9999-01-01') as birthdate
from person
where name ~* 'j.* doe|spielberg|tarantino'
;

-- * expression CASE
select distinct pg from movie;
select * from movie where title like 'Dune%'; -- id: 30825741
update movie set pg = 'PG-13' where id = 30825741;
select distinct pg from movie;


select 
	title,
	year,
	pg
from movie 
where year >= 2020
;

select 
	title,
	year,
	pg,
	case pg
		when 'G' then 'General Audience'
		when 'PG' then 'Parental Guidance Suggested'
		when 'PG-13' then 'Parents Strongly Cautioned'
		when 'R' then 'Restricted'
		when 'NC-17' then 'Adults Only'
		else '<not classified yet>'
	end as pg_text
from movie 
where year >= 2020
;

select 
	title,
	year,
	duration,
	case
		when duration <= 60 then 'COURT'
		when duration <= 90 then 'MOYEN-90'
		when duration <= 120 then 'MOYEN-120'
		when duration <= 150 then 'LONG-150'
		when duration <= 180 then 'LONG-180'
		when duration > 180 then 'TRES LONG'
		when duration is null then null
	end as duration_classifier
from movie
where year = 1989
order by duration_classifier, duration
;

-- CTE : Common Table Expression
with person_selection as (
	select 
		p.id,
		p.name,
		p.birthdate
	from person p
	where 
		p.name in (
			'Steve McQueen',
			'Harrison Ford',
			'Quentin Tarantino',
			'Clint Eastwood',
			'Steven Spielberg',
			'Leonardo DiCaprio'
		)
)
select
	p.id,
	p.name,
	p.birthdate,
	m.id,
	m.title,
	m.director_id,
	age(current_date, birthdate) as age_interval,
	extract(year from current_date) - extract(year from birthdate) as age_fin_annee
from
	person_selection p
	left join movie m on p.id = m.director_id
order by
	age_fin_annee desc
;
























-- TODO : HAVING MAX













