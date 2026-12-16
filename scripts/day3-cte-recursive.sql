-- CTE recursive

with recursive nombres(n) as (
	-- ancre
	select 1
	
	union all

	-- requete recursive
	select n + 1 
	from nombres 
	where n < 10  -- arret recursion
)
select * from nombres;

select * from person where name like 'Kevin Bacon';
select * from person where name like 'Leonardo DiCaprio';  -- future ancre

with collab as (
	select 
		pl1.actor_id as actor_id1,
		pl2.actor_id as actor_id2,
		pl1.movie_id
	from 
		play pl1
		join play pl2 on pl1.movie_id = pl2.movie_id
	where
		pl1.actor_id <> pl2.actor_id
)
select *
from collab
where 
	actor_id1 = 138
;

with recursive collab as (
	select 
		pl1.actor_id as actor_id1,
		pl2.actor_id as actor_id2,
		pl1.movie_id
	from 
		play pl1
		join play pl2 on pl1.movie_id = pl2.movie_id
	where
		pl1.actor_id <> pl2.actor_id
		-- limitation des combinaisons:
		and pl1.movie_id in (
			select id
			from movie
			where year between 2000 and 2010
		)
		
), degres(person_id, depth, path) as (
	-- ancre Leonardo DiCaprio
	select 
		id,
		0,
		''
	from person
	where name = 'Leonardo DiCaprio'

	union all

	-- requete recursive
	select 
		c.actor_id2,
		d.depth + 1,
		d.path || ' - ' || c.movie_id
	from 
		collab c
		join degres d on d.person_id = c.actor_id1
	where 
		d.depth < 3
		-- TODO: eviter les anti-cycles
)
select * from degres;

-- TODO: eviter les anti-cycles
-- TODO: ajouter les titres des films et les noms des personnes






