-- division ensembliste => TOUS

-- echauffement : y a t il un western commun entre Sam Raimi (réalisateur) et Leonardo DiCaprio (acteur) ?

select
	m.title,
	m.year,
	hg.genre,
	d.name as director_name,
	a.name as actor_name
from 
	person d
	join movie m on d.id = m.director_id
	join have_genre hg on m.id = hg.movie_id
	join play pl on m.id = pl.movie_id
	join person a on pl.actor_id = a.id
where 
	d.name = 'Sam Raimi'
	and hg.genre = 'Western'
	and a.name = 'Leonardo DiCaprio'
;



-- acteurs ayant joué pour TOUS ces réalisateurs
-- Algèbre relationnelle : division. Non implémenté en SQL.
-- Solution 1 : double not exists
-- Solution 2 : compter

with director_selection as (
	select *
	from person
	where name in (
		'Sam Raimi'
		, 'Clint Eastwood'
		, 'Martin Scorsese'
		, 'Quentin Tarantino'
		, 'Steven Spielberg'
		-- , 'Alfred Hitchcock'
		, 'Danny Boyle'
	)
)
select
	a.id, 
	a.name, 
	count(distinct d.id)  -- nb réalisateurs différents
from 
	person a
	join play pl on a.id = pl.actor_id
	join movie m on pl.movie_id = m.id
	join director_selection d on m.director_id = d.id
group by a.id, a.name
having count(distinct d.id) = (select count(*) from director_selection)
;

with director_selection as (
	select *
	from person
	where name in (
		'Sam Raimi'
		, 'Clint Eastwood'
		, 'Martin Scorsese'
		, 'Quentin Tarantino'
		, 'Steven Spielberg'
		-- , 'Alfred Hitchcock'
		, 'Danny Boyle'
	)
)
select *
from person a
where not exists (
	select 1
	from director_selection d
	where not exists (
		select 1
		from 
			play pl
			join movie m on pl.movie_id = m.id
		where
			pl.actor_id = a.id
			and m.director_id = d.id
	)
);


-- NB: division relationnelle => 
-- (a joué pour) / (selection realisateur) = (acteurs ayant joué pour tous)
-- (a joué pour) / (selection acteurs) = (réalisateurs ayant dirigé tous)


with actor_selection as (
	select *
	from person
	where 
		name in (
			'Leonardo DiCaprio'
			, 'Marion Cotillard'
			, 'Christian Bale'
			, 'Harrison Ford'
		)
		and id <> 1230
)
select *
from person d
where not exists (
	select 1
	from actor_selection a
	where not exists (
		select 1
		from 
			play pl
			join movie m on pl.movie_id = m.id
		where
			pl.actor_id = a.id
			and m.director_id = d.id
	)
);

select * from movie where title ~* 'blade'; -- blade runner : 83658
select * from play where movie_id = 83658;






