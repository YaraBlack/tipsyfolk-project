# Development log

Here, I will keep track on what I worked on and what I learned during the development of this project.

## 2026-11-30

Refershed a bit my knowledge about Git and GitHub. Went through PostgreSQL docs and read a few sections from chapter 8 "Data Types" (Numeric, Character, Date/Time, Boolean, UUID) and chapter 5.5 "Constraints". Started working on creating a database schema for the project.

Worked for ~4 hours.

## 2026-12-01

Started working on Architecture Decision Records (ADRs). Continued developing the schema. Set up a Jira workspace with work types `epic`, `storie`, `task`, `spike` and `bug`. Planned three sprints and added tasks and spikes to the first sprint. Assigned created epics and stories to their corresponding sprints.

Worked for ~9.5 hours.

## 2026-12-02

Refreshed my knowledge about Docker and Docker Compose.

A useful PowerShell command:

```powershell
Get-Content .\script.sql | docker compose -T postgres sql -U postgres -d test_db
```

`-T` disables pseudo-TTY (text-terminal) allocation. Important when piping input into the container.

Worked for ~6.5 hours.

## 2026-12-05

Started Flask tutorial. Refreshed my knowledge about Python decorators. Learned about routing, blueprints and views. Connected to a SQLite database.

`g` from Flask documentation:

**g** is a special object that is unique for each request. It is used to store data that might be accessed by multiple functions during the request. The connection is stored and reused instead of creating a new connection if `get_db` is called a second time in the same request.

`g.db.row_factory` needs further exploration.

Worked for 1.5 hours.

## 2026-12-06

Checked again info about `g`, `g.db.pop()` `db.close()` (closing a database conenction). 30 mins.

Weekly check-in.

Skimmed Templates, Blog Blueprint.

Worked for 1.5 hours.

## 2026-12-07

Went throught Test Coverage section. Used `pytest` fixtures and `coverage` tool to test the tutorial project. WIP on more detailed answer for `g`. Questions to answer:

- What is `g`, and when is it created and destroyed? (Created during an HTTP request or manually using `with app.app_context()`. Destroyed when the application context is popped.)
- What exactly goes wrong with one shared connection?
- Which function closes the connection, and when does it run? (teardown_appcontext(close_db))

Use of `g` for keeping the database connection:
It is better to keep the database connection on `g` instead of in a module-level variable in Flask to ensure that each request gets its own database connection instead of sharing one global connection across the entire application (Application context & Request isolation).

Worked for 2.5 hours.

## 2026-12-09

Done with Flask basics. Writing an app factory and tests with fixtures with `pytest` from memory was harder than I thought.
Still have to better understand **generators** and get deeper into `pytest`. Overall, the test showed that I remember how to write app modules and blueprints correctly.
Started reading about Python context managers, namely `with`, `__enter__` and `__exit__`.

Worked for 1.5 hours.
