# Entity-Relationship Diagram

## Schema Overview

```
┌──────────────┐       ┌──────────────┐       ┌──────────────┐
│  Department  │       │    Doctor     │       │   Patient    │
├──────────────┤       ├──────────────┤       ├──────────────┤
│ dept_id (PK) │◄──────│ dept_id (FK) │       │ pat_id (PK)  │
│ dept_name    │       │ doc_id  (PK) │       │ name         │
└──────────────┘       │ name         │       │ dob          │
                       │ specialization│      │ blood_group  │
                       └──────┬───────┘       │ gender       │
                              │               └──────┬───────┘
                              │                      │
                              │    ┌─────────────┐   │
                              └───►│  Treatment   │◄──┘
                                   ├─────────────┤
                              ┌────│ room_id (FK) │
                              │    │ treat_id(PK) │
                              │    │ pat_id  (FK) │
                              │    │ doc_id  (FK) │
                              │    │ diagnosis    │
                              │    │ treat_date   │
                              │    └─────────────┘
                              │
                       ┌──────┴───────┐
                       │     Room     │
                       ├──────────────┤
                       │ room_id (PK) │
                       │ room_type    │
                       │ is_available │
                       └──────────────┘

┌──────────────┐       ┌────────────────┐       ┌──────────────┐
│  Ambulance   │       │ Emergency_Case │       │Emergency_Log │
├──────────────┤       ├────────────────┤       ├──────────────┤
│ amb_id (PK)  │◄──────│ amb_id (FK)    │       │ log_id (PK)  │
│ vehicle_no   │       │ case_id (PK)   │──────►│ case_id (FK) │
│ status       │       │ pat_id  (FK)   │       │ log_time     │
└──────────────┘       │ case_time      │       │ update_note  │
                       │ severity       │       └──────────────┘
                       │ status         │
                       └────────────────┘
```

## Relationships

| Relationship | Type | Description |
|---|---|---|
| Department → Doctor | 1:N | One department has many doctors |
| Patient → Treatment | 1:N | One patient can have many treatments |
| Doctor → Treatment | 1:N | One doctor handles many treatments |
| Room → Treatment | 1:1 (active) | One room serves one active treatment |
| Patient → Emergency_Case | 1:N | One patient can have multiple emergencies |
| Ambulance → Emergency_Case | 1:N | One ambulance dispatched to multiple cases (over time) |
| Emergency_Case → Emergency_Log | 1:N | One case has multiple log entries |

## Normalization (3NF)

- **1NF**: All attributes are atomic; no repeating groups.
- **2NF**: All non-key attributes are fully dependent on the entire primary key.
- **3NF**: No transitive dependencies — e.g., doctor specialization depends on `doc_id`, not on `dept_id`.
