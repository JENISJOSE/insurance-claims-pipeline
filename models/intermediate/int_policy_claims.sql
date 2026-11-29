with claims_by_policy as (
    select
        policy_id,
        count(*)           as claim_records,
        sum(claim_amount)  as total_claim_amount
    from {{ ref('stg_claims') }}
    group by policy_id
)

select
    p.policy_id,
    p.exposure_years,
    p.claim_count,
    p.area_code,
    p.vehicle_age,
    p.driver_age,
    p.vehicle_power,
    p.fuel_type,
    p.region,
    coalesce(c.claim_records, 0)       as claim_records,
    coalesce(c.total_claim_amount, 0)  as total_claim_amount
from {{ ref('stg_policies') }} as p
left join claims_by_policy as c
    on p.policy_id = c.policy_id
