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


















