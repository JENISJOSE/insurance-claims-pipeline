select
    cast(idpol as int64)          as policy_id,
    cast(claimamount as float64)  as claim_amount,
    _loaded_at
from {{ source('claims_raw', 'raw_claims') }}
