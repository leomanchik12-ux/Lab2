-- 1. Вывести информацию обо всех трамваях, капитальный ремонт которых не проводился
--последние 10 лет.
select *
from trams
where overhaul_date < (current_date - interval '10 years')::date
   or (
       overhaul_date is null
       and build_year < extract(year from current_date)::int - 10
   )
order by tram_number;

-- 2. Вывести названия и адреса депо, в которых находятся трамваи длиной больше 27,5
--метров.
select distinct
    d.name as depot_name,
    d.address
from depots d
join trams t on t.depot_number = d.depot_number
where t.length_m > 27.5
order by d.name;

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием адресов депо.
drop table if exists tram_old_repair;

create table tram_old_repair as
select
    t.*,
    d.address as depot_address
from trams t
join depots d on d.depot_number = t.depot_number
where t.overhaul_date < (current_date - interval '10 years')::date
   or (
       t.overhaul_date is null
       and t.build_year < extract(year from current_date)::int - 10
   );

alter table tram_old_repair
    add primary key (tram_number);

-- 4. Добавить в созданную таблицу трамваи из Октябрьского депо, в модели которых
присутствуют цифры.
insert into tram_old_repair (
    tram_number, depot_number, model, build_year, overhaul_date,
    total_seats, seated_places, length_m, bogies_count, sections_count, depot_address
)
select
    t.tram_number, t.depot_number, t.model, t.build_year, t.overhaul_date,
    t.total_seats, t.seated_places, t.length_m, t.bogies_count, t.sections_count, d.address
from trams t
join depots d on d.depot_number = t.depot_number
where d.name ilike '%Октябрь%'
  and t.model ~ '[0-9]'
on conflict (tram_number) do nothing;

-- 5. Добавить к модели всех трамваев букву «М», если они проходили капитальный ремонт.
update trams
set model = model || 'М'
where overhaul_date is not null
  and model !~ 'М$';

-- 6. Добавить к модели всех трамваев букву «М», если они проходили капитальный ремонт.
delete from tram_old_repair
where depot_address is null
   or char_length(btrim(depot_address)) < 10
   or depot_address !~ '[0-9]';

-- 7. Посчитать среднее количество сидячих мест в трамваях каждого года выпуска.
select
    build_year as "Год выпуска",
    round(avg(seated_places), 1) as "Среднее число сидячих мест"
from trams
group by build_year
order by build_year;