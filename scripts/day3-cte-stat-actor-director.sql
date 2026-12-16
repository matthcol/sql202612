-- day 3

-- common table expression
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
			'Leonardo DiCaprio',
			'Kevin Bacon'
		)
), directed_movies as (
	select 
		m.director_id,
		m.title,
		m.year,
		m.duration
	from 
		movie m
	where 
		m.director_id in (
			select id from person_selection
		)
), played_movies as (
	select
		pl.actor_id,
		m.title,
		m.year,
		m.duration
	from
		play pl
		join movie m on pl.movie_id = m.id
	where 
		pl.actor_id in (
			select id from person_selection
		)
), stat_directed_movie as (
	select
		director_id,
		count(*) as nb_movie_directed,
		sum(duration) as total_duration_directed,
		min(year) as first_year_directed,
		max(year) as last_year_directed
	from directed_movies
	group by director_id
), stat_played_movie as (
	select 
		actor_id,
		count(*) as nb_movie_played,
		sum(duration) as total_duration_played,
		min(year) as first_year_played,
		max(year) as last_year_played
	from played_movies
	group by actor_id
)
select
	p.id,
	p.name,
	p.birthdate,
	coalesce(std.nb_movie_directed, 0) as nb_movie_directed,
	coalesce(std.total_duration_directed, 0) as total_duration_directed,
	std.first_year_directed,
	std.last_year_directed,
	coalesce(sta.nb_movie_played, 0) as nb_movie_played,
	coalesce(sta.total_duration_played, 0) as total_duration_played,
	sta.first_year_played,
	sta.last_year_played
from
	person_selection p
	left join stat_directed_movie std on p.id = std.director_id
	left join stat_played_movie sta on p.id = sta.actor_id
order by p.name
;


