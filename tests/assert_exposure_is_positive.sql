-- Fails if any policy has zero or negative exposure.
select policy_id, exposure_years
from {{ ref('stg_policies') }}
where exposure_years <= 0
