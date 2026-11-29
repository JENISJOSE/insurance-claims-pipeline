with banded as (
    select
        *,
        case
            when driver_age < 25 then '18-24'
            when driver_age < 35 then '25-34'
            when driver_age < 50 then '35-49'
            when driver_age < 65 then '50-64'
            else '65+'
        end as driver_age_band,
        case
            when vehicle_age < 3  then '0-2'
            when vehicle_age < 8  then '3-7'
            when vehicle_age < 13 then '8-12'
            else '13+'
        end as vehicle_age_band
    from {{ ref('int_policy_claims') }}
)

select
    driver_age_band,
    vehicle_age_band,
    area_code,
    count(*)                                   as policies,
    sum(exposure_years)                        as exposure_years,
    sum(claim_count)                           as claim_count,
    sum(claim_records)                         as claim_records,
    sum(total_claim_amount)                    as total_claim_amount,
    safe_divide(sum(claim_count), sum(exposure_years))             as claim_frequency,
    safe_divide(sum(total_claim_amount), sum(claim_records))       as average_severity,
    safe_divide(sum(total_claim_amount), sum(exposure_years))      as pure_premium
from banded
group by driver_age_band, vehicle_age_band, area_code