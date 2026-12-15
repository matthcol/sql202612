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








