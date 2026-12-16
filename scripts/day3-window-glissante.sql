with stat_movie_year as (
	select 
		year,
		count(*) as nb_movie,
		round(avg(duration), 2) as avg_duration
	from movie
	group by year
	-- order by year
)
select 
	s.*,
	round(
		avg(s.nb_movie) over (
			order by year
			rows between 4 preceding and current row
		),
		2
	) as avg_nb_movie_last_5y
from stat_movie_year s
order by s.year
;


with stat_movie_year as (
	select 
		year,
		count(*) as nb_movie,
		round(avg(duration), 2) as avg_duration
	from movie
	group by year
)
select 
	s.*,
	round(
		avg(s.nb_movie) over (
			order by year
			rows between 2 preceding and 2 following
		),
		2
	) as avg_nb_movie_last_5y
from stat_movie_year s
order by s.year
;

with stat_movie_year as (
	select 
		year,
		count(*) as nb_movie,
		round(avg(duration), 2) as avg_duration
	from movie
	group by year
)
select 
	s.*,
	sum(s.nb_movie) over (
		order by year
		rows between unbounded preceding and current row
	) as nb_movie_cumul
from stat_movie_year s
order by s.year
;

-- see also :
-- * within group
-- * range

















