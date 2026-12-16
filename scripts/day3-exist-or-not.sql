-- exists / not exists

-- les réalisateurs
select *
from person p
where exists (
	select 1
	from movie m
	where m.director_id = p.id
)
;

-- les réalisateurs des années 1970s
select *
from person p
where exists (
	select 
		1
	from 
		movie m
	where 
		m.director_id = p.id
		and m.year between 1970 and 1979
)
;

-- les personnes qui ne sont pas des acteurs (not exists)
insert into person (name)
values ('Aaa'), ('Zzz');

select 
	p.id,
	p.name
from 
	person p
where not exists (
	select 1
	from play pl
	where pl.actor_id = p.id
)
order by name;








