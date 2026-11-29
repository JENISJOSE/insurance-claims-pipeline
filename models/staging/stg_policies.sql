select
    cast(idpol as int64)                      as policy_id,
    cast(claimnb as int64)                    as claim_count,
    cast(exposure as float64)                 as exposure_years,
    trim(replace(area, "'", ""))              as area_code,
    cast(vehpower as int64)                   as vehicle_power,
    cast(vehage as int64)                     as vehicle_age,
    cast(drivage as int64)                    as driver_age,
    cast(bonusmalus as int64)                 as bonus_malus,
    trim(replace(vehbrand, "'", ""))          as vehicle_brand,
    trim(replace(vehgas, "'", ""))            as fuel_type,
    cast(density as int64)                    as population_density,
    trim(replace(region, "'", ""))            as region,
    _loaded_at
from {{ source('claims_raw', 'raw_policies') }}