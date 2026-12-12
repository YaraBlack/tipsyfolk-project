# How we delete data

## Context

The app has to be compliant with the GDPR and have enough capabilities to restore the data if required ( eg. data deleted by accident). Backups can store data that should have been deleted.

## Options

There are three options:

- hard-delete
- soft-delete
- archiving

| Attributes | Hard-delete | Soft-delete | Archiving |
| :--------: | :---------: | :---------: | :-------: |
| Maintainability | Easy. Just delete the row and forget about it. | Complex. Remember to include `deleted_at IS NULL` in every query. Need to assign *partial unique indexes* for e-mail, phone and username (unique data). | Complex. Need to include also all references to foreign keys, the data itself, type of operation. |
| Data restoration | Impossible to restore deleted data. | Easy to restore. Just change `deleted_at` to `NULL`. | Have to manually restore the data and all the references. |
| Implementation | Easy. Use `DELETE` on every foreign key. | Easy. Add `deleted_at` to a table and querries. | Hard. Implement new table and deletion views. |
| GDPR Compliance | Compliant from the start. | Have to run a function to find the right data and delete it. Can use for example `DELETE FROM deleted_record WHERE deleted_at < now() - '1 year'::interval`. | Same as Soft-delete method. |

It's also good to keep in mind anonymization as the 4th option for the reviews.

## Decision

The archiving option was chosen as the most optimal. It helps to retain the data for easy restoration and can be deleted easily as well. The Hard-delete option is not a good choice because it will make the restoration process much harder when such request comes from a user. Archiving does not necessarily keeps all the information about deleted record. For example, if a user deleted their account, information about name, e-mail, phone number, or any other information that may help identifying the user, will be anonymized, and the user's hashed password will be deleted from the database.

## Consequences

Implementing an archiving system will make it easier to audit data, retain the possibility to restore the data and easy to delete if requested. The relationships are reconstructed by cross-referencing archive records and the actual entity data remains in its own archive record. If a certain item was restored and deleted again - a new archive record will be created for each deletion event. `restored_at` is used to distinguish active archive entries from historical ones.

User's data gets anonymized during archiving, but reviews will still be available with substituted records to ensure fair rating reliability of a product.

## Implementation

The `deleted_records` table will be used to hold all the deleted data during 30-days retention period. The mechanism will be implemented during later phases of the development. The scope of archiving includes only `reviews` table for now.

`deleted_records` schema:

```SQL
CREATE TABLE deleted_records (
    deleted_record_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    deleted_at timestamptz NOT NULL DEFAULT NOW(),
    restored_at timestamptz DEFAULT NULL,
    original_table varchar(150) NOT NULL,
    original_id text NOT NULL, -- for different types of keys (bigint, uuid, composite keys) 
    restored_id text DEFAULT NULL,
    data jsonb NOT NULL
);
```

Archiving is handled through a `archive_deleted_review()` function and `AFTER DELETE` trigger.

`AFTER DELETE` trigger was chosen to ensure that the rows were successfuly deleted before creating an archive record.

```SQL
CREATE OR REPLACE FUNCTION archive_deleted_review()
RETURNS TRIGGER
AS
$$
BEGIN

    INSERT INTO deleted_records (
        original_table, original_id, data
    )
    VALUES ( 
        'reviews', OLD.review_id::text, to_jsonb(OLD)
    );

    RETURN OLD;
END;
$$
LANGUAGE plpgsql;
```

```SQL
CREATE TRIGGER after_delete_review_trigger
AFTER DELETE ON reviews
FOR EACH ROW
EXECUTE FUNCTION archive_deleted_review();
```

## References

- [Brandur Leach, "Soft Deletion Probably Isn't Worth It"](https://brandur.org/soft-deletion).
- [Regulation (EU) 2016/679 of the European Parliament and of the Council of 27 April 2016 on the protection of natural persons with regard to the processing of personal data and on the free movement of such data, and repealing Directive 95/46/EC (General Data Protection Regulation)](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng).
