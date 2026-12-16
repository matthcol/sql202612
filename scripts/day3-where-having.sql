-- where vs having
-- * where : filter tables
-- * having : filter groups

select
	p.*,
	count(pl.movie_id) as nb_movie
from
	person p
	join play pl on p.id = pl.actor_id
	join movie m on pl.movie_id = m.id
where
	m.year between 2000 and 2010
group by p.id
having count(pl.movie_id) >= 7
order by nb_movie desc
;


with stat_actor as (
	select
		pl.actor_id,
		count(pl.movie_id) as nb_movie
	from
		play pl
		join movie m on pl.movie_id = m.id
	where
		m.year between 2000 and 2010
	group by pl.actor_id
)
select 
	*
from 
	person p
	join stat_actor sta on p.id = sta.actor_id
where 
	sta.nb_movie >= 7
order by sta.nb_movie desc
;


-- quel est le film le plus long (1 - en durée, 2 - en nb de lettres) ?
select max(duration) from movie;

select 
	title, 
	year,
	duration
from 
	movie
where duration = (
	select max(duration)
	from movie
);

select 
	title, 
	year,
	duration
from 
	movie
where duration is not null
order by duration desc
limit 1
;

select 
	title, 
	year,
	duration
from 
	movie
where duration is not null
order by duration desc
limit 3
;

select 
	year,
	duration,
	length(title) as title_length,
	title
from movie 
where length(title) = (
	select max(length(title))
	from movie
);

-- quel est l'acteur qui joué le plus ?
with stat_actor as (
	select
		pl.actor_id,
		count(pl.movie_id) as nb_movie
	from
		play pl
		join movie m on pl.movie_id = m.id
	group by pl.actor_id
	having count(pl.movie_id) >= 10
)
select
	*
from
	person p
	join stat_actor sta on p.id = sta.actor_id
where
	nb_movie = (select max(nb_movie) from stat_actor)
;





