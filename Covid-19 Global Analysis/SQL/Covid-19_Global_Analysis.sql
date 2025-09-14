select count(1) from dbo.CovidDeaths;

-- Droped Unneccessory columns
alter table dbo.CovidVaccination 
drop column F6,F7,F8,F9,F10,F11,F12,F13,F14,F15,F16,F17,F18,F19,F20,F21,F22,F23,F24,F25,F26;

-- Total Cases vs Total Deaths
select location, date, total_cases, new_cases, total_deaths, population
from dbo.CovidDeaths
order by 1,2;

-- Checking Death Percentage in India
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathsPercentage
from dbo.CovidDeaths
where location ='India'
order by 1,2;


-- Total registry for india

select count(location)
from dbo.CovidDeaths
where location like '%india%';

-- Total cases vs Population
-- Shows what percentage of population got covid

select location, date, total_cases, population, (total_cases/population)*100 as Infected_Population
from dbo.CovidDeaths
-- where location = 'India'
order by 1,2;

-- Maximum Infection Percentage in each Location

select location, population, max(total_cases) as HighestInfectionCount, max((total_cases/population)*100) as Infected_Population
from dbo.CovidDeaths
-- where location like '%india%'
group by location,population
order by Infected_Population desc;

-- Calculating highest death count per population

SELECT location, MAX(CAST(NULLIF(total_deaths, '') AS float)) AS HighestDeathCount
FROM dbo.CovidDeaths
-- WHERE location LIKE '%India%'
WHERE continent IS NOT NULL 
GROUP BY location
ORDER BY HighestDeathCount DESC;

-- HighestDeathCount by Continent

SELECT continent, max(cast(total_deaths AS int)) AS HighestDeathCount 
FROM dbo.CovidDeaths
WHERE continent is not null
GROUP BY continent
ORDER BY HighestDeathCount DESC;

-- Total death percentage by world

select date, sum(cast(new_deaths as int)) as total_deaths, sum(new_cases) as total_cases ,
(sum(cast(new_deaths as int))/sum(new_cases))* 100 as DeathPercentage
from dbo.CovidDeaths
where continent != '' 
group by date
order by 1,2;

select sum(cast(new_deaths as int)) as total_deaths, sum(new_cases) as total_cases, sum(cast(new_deaths as int))/sum(new_cases)*100 as deathpercentage
from dbo.CovidDeaths;


--------------------------------------------------------------------------------------------

-- joining two tables

select * from dbo.CovidDeaths dea
join dbo.CovidVaccination vac on dea.location = vac.location and dea.date = vac.date


drop table if exists PercentPeopleVaccinated
create table PercentPeopleVaccinated(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
)
-- Rolling Total of how many people Vaccinated 
insert into PercentPeopleVaccinated	
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated	
from dbo.CovidDeaths dea
join dbo.CovidVaccination vac on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null
order by 2,3;

-- 
create view PercentPopulationVaccinated as
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from dbo.CovidDeaths dea 
join dbo.CovidVaccination vac
on dea.date = vac.date and dea.location = vac.location
where dea.continent is not null
order by 2, 3;

create view HighestDeathCount as
SELECT continent, max(cast(total_deaths AS int)) AS HighestDeathCount 
FROM dbo.CovidDeaths
WHERE continent is not null
GROUP BY continent
--ORDER BY HighestDeathCount DESC;

create view TotalDeathPercentage as
select sum(cast(new_deaths as int)) as total_deaths, sum(new_cases) as total_cases, sum(cast(new_deaths as int))/sum(new_cases)*100 as deathpercentage
from dbo.CovidDeaths;

create view PercentOfInfectionByLocation as
select location, population, max(total_cases) as HighestInfectionCount, max((total_cases/population)*100) as Infected_Population
from dbo.CovidDeaths
-- where location like '%india%'
group by location,population
--order by Infected_Population desc;