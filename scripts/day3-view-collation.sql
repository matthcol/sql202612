-- vues : logiques et matérialisées

-- logique
create view v_movie_latest as (
	select 
		m.id,
		m.title,
		m.year,
		m.director_id
	from movie m
	where 
		year = extract(year from current_date)
);


select * from v_movie_latest;

select * from v_movie_latest m join person p on m.director_id = p.id;

-- matérialisée : idem mais stocké (une fois ou du régulier), copie


-- collate : tri
select *
from person
where name ~* '^ren[ée]'
order by name; -- default collate

-- collation definie au niveau de (dans l'ordre): database, colonne d'une table ou query
select * from pg_database; -- "en_US.utf8"

select *
from (values ('mano'), ('matador'), ('mañana')) as w(word)
order by word
; -- default collation de cette base : accent ne compte pas (règle générale de l'alphabet latin)
-- "mañana"
-- "mano"
-- "matador"

select *
from (values ('mano'), ('matador'), ('mañana')) as w(word)
order by word collate "es-x-icu"
; -- en espagnol 'ñ' et après 'n'
-- "mano"
-- "mañana"
-- "matador"




















