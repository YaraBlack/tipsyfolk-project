# How we handle anonymization

## Context

## Options

e-mails become `deleted_ || user_id || @example.invalid`
password_hash becomes NULL. The backend handles authentication logic.

```Python
if user.user_state == "deleted" or user.password_hash is None:
    reject_login()
```

## Decision

## Implementation

```SQL
UPDATE users
SET
    name = 'Anonymous',
    surname = 'User',
    email = 'deleted_' || user_id || '@example.invalid',
    phone = NULL,
    password_hash = NULL,
    nickname = 'deleted_user_' || user_id,
    user_state = 'deleted',
    country = NULL
WHERE user_id = $user_id;
```

## Consiquences
