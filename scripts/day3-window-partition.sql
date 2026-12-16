-- day 3 : fonction de fenetrage
-- SQL:2003 - window function
-- * fonctions d'agrégation ; Ex:  COUNT
-- * fonctions analytiques ; Ex : RANK


select 
	id,
	title,
	year,
	duration,
	director_id
from movie
where year between 1950 and 1959
order by year, duration;


select 
	id,
	title,
	year,
	duration,
	director_id,

	-- fenetre globale
	count(*) over() as nb_movie_1950s,
	round(avg(duration) over (), 2) as avg_duration_1950s,
	rank() over (
		order by duration desc
	) as rk_duration_1950s,

	-- fenetre par année
	count(*) over(partition by year) as nb_movie_year,
	round(avg(duration) over (partition by year), 2) as avg_duration_year,
	rank() over (
		partition by year 
		order by duration desc
	) as rk_duration_year,

	-- fenetre par réalisateur
	count(*) over(partition by director_id) as nb_movie_director,
	round(avg(duration) over (partition by director_id), 2) as avg_duration_director,
	rank() over (
		partition by director_id
		order by duration desc
	) as rk_duration_director
from movie
where year between 1950 and 1959
order by year, duration desc
-- order by director_id, duration desc
;


select 
	id,
	title,
	year,
	duration,
	director_id,
	rank() over (
		partition by year
		order by duration desc
	) rk_duration_desc_year,
	rank() over (
		partition by year
		order by duration
	) rk_duration_asc_year
from movie
where year between 1950 and 1959
order by year
;
	


