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

## 2026-12-10

Refreshed my knowledge about the main HTTP request methods (GET, POST, PUT, PATCH, DELETE), response status codes (200, 201, 204, 400, 401, 403, 404, 409, 422, 500) and Web API design best practicies by Azure Architecture Center (URI naming: nouns, collections and items). I'm not so sure about implementing HATEOAS as the API for my project is preferred to be used internally.

Worked for 1.5 hours.

A small cheat sheet for myself:

### PUT and PATCH methods

**PUT** - replaces an entire resource.
**PATCH** - applies partial updates to specific fields.

### Status codes

1. Informational responses (100-199)
2. Successful responses (200-299)
3. Redirection messages (300-399)
4. Client error responses (400-499)
5. Server error responses (500-599)

| HTTP status code | Reason |
| :--------------: | ------ |
| 200 (OK) | **GET**: The method has successfully returned the resource.; **HEAD**: Representation headers are included in the response without any message body.; **PUT** or **POST**: The resource describing the result of the action is transmitted in the message body.; **TRACE**: The message body contains the request as received by the server. |
| 201 (Created) | The request succeeded, and a new resource was created as a result. |
| 204 (No Content) | There is no content to send for this request, but the headers are useful. The user may update its cached headers for this resource with the new ones. |
| 400 (Bad Request) | The server cannot or will not process the request due to something that is perceived to be a client error. |
| 401 (Unauthorized) | The client must authenticate itself to get the requested response. |
| 403 (Forbidden) | The client does not have access rights to the content. Unlike `401` the client's identity is known to the server. |
| 404 (Not Found) | The requested resource can't be found. |
| 405 (Method Not Allowed) | The request method is known by the server but is not supported by the target resource. |
| 409 (Conflict) | This response is sent when a request conflicts with the current state of the server. |
| 415 (Unsupported Media Type) | The media format of the requested data is not supported by the server, so the server is rejecting the request. |
| 422 (Unprocessable Content) | The request was well-formed but was uable to be followed due to semantic errors. |
| 429 (Too Many Requests) | The user has sent too many requests in a given amount of time (rate limiting) |
| 500 (Internal Server Error) | The server has encountered a situation it does not know how to handle. |

### API

- Use nouns for resource names (plural nouns to name collection URIs).
- Avoid requiring resource URIs that are more complex than *collection/item/collection*.
- Avoid creating APIs that mirror the internal structure of a database (decreases the attack surface and lower the chance of data leakage).

### Data pagination and filtering

Exemples are taken from [Microsoft Azure Architecture Center](https://learn.microsoft.com/en-us/azure/architecture/best-practices/api-design#implement-data-pagination-and-filtering).

- Pagination divides large datasets into smaller, manageable chunks. Use query parameters like `limit` to specify the number of items to return and `offset` to specify the starting point. (`GET /orders?limit=25&offset=50`).
  - `limit`: Specifies the maximum number of items to return.
  - `offset`: Specifies the starting index for the data.
- Filtering allows clients to refine the dataset by applying conditions. The API can allow the client to pass the filter in the query string of the URI. (`GET /orders?minCost=100&status=shipped`).
  - `minCost`: Filters orders that have a minimum cost of 100.
  - `status`: Filters orders that have a specific status.

## 2026-12-12

API table exercise (to be updated):

| Operation | Method and URI | Status | Error statuses | IS idempotent |
| --------- | -------------- | ------ | -------------- | ------------- |
| register | `POST /auth/register` | `201 CREATED` | `400 Bad Request` - if the data sent doesn't include required info. `422 Unprocessable Content` - if the data sent breaks the constraints. `409 Conflict` - if e-mail is already in use. | Yes. It may have two outcomes: create new users, or if the user exists - returns an error. |
| log in | `POST /auth/login` | `200 OK` | `400 Bad Request` - if the data sent doesn't include required info. | Yes. It doesn't create a new resource. |
| log out | `POST /auth/logout` | `204 No Content` | `401 unauthorized` - if someone wants to log out without being logged in the first place. | Likely not. Depends on how the tokens are invalidated and whether a timestamp is stored. |
| refresh | `POST /auth/refresh` | `200 OK` | `400 Bad Request` - if parts of data are missing from the request. `401 Unauthorized` - if someone wants to refresh a token without being logged in | Likely not. It depends on the token refresh implementation. |
| list beverages with a filter and pagination | `GET /beverages?limit=25&offset=0&is-alco=false` | `200 OK` | `400 Bad Request` - if there is non-existent filter in the request. | Yes. It is a read-only method. |
| get one beverage | `GET /beverages/1` | `200 OK` | `404 Not Found` - if there is non-existent beverage index in the request. | `Yes. It is a read-only method.` |
| create or update my review of a beverage | `POST, PUT /users/1/reviews` | `201 Created` or `200 OK` | `400 Bad Request` - if required data is missing. `415 Unsupported Media Type` - if user attaches a file that is unsupported by the server. | PUT - yes. POST - no. |
| edit my review | `PUT /users/1/reviews/1` | `200 OK` | `400 Bad Request` - if required data is missing. `415 Unsupported Media Type` - if user attaches a file that is unsupported by the server. | Yes. It leaves the same result. |
| delete my review | `DELETE /users/1/reviews/1` | `204 No Content` | `401 unauthorized` - if someone wants to delete a review without being logged in. `403 Forbidden` - if a user wants to delete a review that isn't theirs. | Yes. If the resource is deleted, subsequent requests does not change the resource's state. |

`429 Too Many Requests` - can be applied to all endpoints.

Worked for 2.5 hours.

## 2026-12-18

Apparetly, I worked for 30 mins on 2026-12-14 on the API, but soon after got hyperfixated on Satisfactory and forgot to log the work. Managed to escape the factory-prison for a while to get back to the project.

Worked for 1.5 hours.

### Revised API design

| Operation | Method and URI | Status | Error statuses | IS idempotent |
| --------- | -------------- | ------ | -------------- | ------------- |
| Register | `POST /auth/register` | `201 CREATED` | `400 Bad Request` - missing/malformed data; `409 Conflict` - e-mail already registered or a duplicate username;  `422 Unprocessable Content` - constraint violation. | Yes. It may have two outcomes: create new users, or if the user exists - returns an error. |
| Log in | `POST /auth/login` | `200 OK` | `400 Bad Request` - missing/malformed data; `401 Unauthorized` - incorrect credentials, banned or deleted account. | No. The server issues a new refresh token every time a user logs in. |
| Log out | `POST /auth/logout` | `204 No Content` | `401 Unauthorized` - if someone wants to log out without being logged in the first place. | Yes. A refresh token is invalidated only once, after that each request won't change the server state. |
| Refresh | `POST /auth/refresh` | `200 OK` | `400 Bad Request` - missing/malformed data; `401 Unauthorized` - invalid, expired or revoked refresh token. | Yes. The same token gets revoked only once, repeated requests will be rejected with `401 Unauthorized` |
| List beverages with a filter and pagination | `GET /beverages?limit=25&offset=0&isAlcohol=false` | `200 OK` | `400 Bad Request` - invalid filters or pagination parameters. | Yes. It is a read-only method. |
| Get beverage | `GET /beverages/1` | `200 OK` | `404 Not Found` - beverage doesn't exist. | Yes. It is a read-only method. |
| List my reviews | `GET /users/me/reviews` | `200 OK` | `401 Unauthorized` - not authenticated. | Yes. It is a read-only method. |
| Create review | `POST /beverages/7/reviews` | `201 Created` | `400 Bad Request` - missing/malformed data; `401 Unauthorized` - not authenticated; `404 Not Found` - beverage doesn't exist; `409 Conflict` - review already exists; `415 Unsupported Media Type` - if user attaches a file that is unsupported by the server; `422 Unprocessable Content` - invalid rating. | Yes. The final state doesn't change if a review has been already created. |
| Get my review of a beverage | `GET /beverages/7/reviews/me` | `200 OK` | `401 Unauthorized` - not authenticated; `404 Not Found` - beverage or review doesn't exist. | Yes. It is a read-only method. |
| Edit my review | `PUT /reviews/123` | `200 OK` | `400 Bad Request` - missing/malformed data; `401 Unauthorized` - not authenticated; `403 Forbidden` - not review owner; `404 Not Found` - review doesn't exist; `415 Unsupported Media Type` - if user attaches a file that is unsupported by the server; `422 Unprocessable Content` - invalid rating. | Yes. It leaves the same result. |
| Delete my review | `DELETE /reviews/123` | `204 No Content` | `401 Unauthorized` - not authenticated; `403 Forbidden` - not review owner; `404 Not Found` - review doesn't exist. | Yes. If the resource is deleted, subsequent requests do not change the resource's state. |

`429 Too Many Requests` - can be applied to all endpoints.

An authenticated user's identity is derived from a refresh token and used for the endpoints with `/me` part. It is also possible to return `404 Not Found` instead of `403 Forbidden` to conceal a resource existence.

`401 Unauthorized` is used for incorrect credentials, banned accounts and deleted accounts to avoid exposing account existence or status through the login endpoint.

Naming style is `camelCase` for the URIs and filter attributes.

## 2026-12-23

Getting back to work after a pause. Had to find a person that would be interested enough in the project to check up on the progress so it would make me harder to quit.

Added `gitleaks` with `pre-commit` to the repo. Wrote a simple backend on Flask with a single `/health` enpoint. Created Docker Compose file with `backend` and `postgres` services and tested it in a browser.

Worked for 2.25 hours.

## 2026-12-24

Installed and configured `pytest` with `pytest-cov`. Began to better uderstand pytest fixtures and tests. Wrote tests for the backend. Found out about custom error handlers and implemented them for response codes 404 and 405.

Fixed:

- environment variable in backend's Dockerfile.
- responses for status codes `404 Not Found` and `405 Method Not Allowed`.

Worked for 2 hours.

## 2026-12-25

- Extended methods test to include `"Content-Type"` and `"Allow"` headers for the corresponding endpoints.
- Created separated .env files for dev, tests and Docker.
- Changed the way configuration gets loaded into the app factory.
- Added new compose file for running tests in a Docker container. (This and the previous item took far more time than I expected.)
- Added the first workflow to GitHub.
- Started SQLAlchemy and Flask-SQLAlchemy tutorials.

Fixed:

- function's name for 404 error handler.

Worked for 8 hours. Pretty productive day despite brain fog and mental blocks.

## 2026-12-27

Added models for countries, users, producers, beverages, reviews, deleted_records and associations (to handle m2m relationships). Updated `/health` endpoint to `/health/live` and `/health/db` to check backend and db availability. Edited tests to check for new endpoints. Will add more tests for models later. Until I begin using Alembic, dropping all tables and re-creating them is a suitable option in dev and tests environments.

Worked for 4 hours.

## 2026-12-28

Added validators for models `beverages`, `reviews` and `users`. Next step is learning Alembic and adding functions and triggers. It's becoming increasingly difficult to focus on a task without feeling stupid. Learning for personal purposes is a truly challenging endeavor. Hope I will see this project to it's finish someday.

Worked for 1.5 hours.

## 2026-12-29

Added Dependabot.

30 mins.

## 2026-12-31

Added `Flask-Migrate` to the project. Ran `init` migration and created `review_archiving` revision. Updated workflow to include `dev` branch.

Worked for 1 hour.
