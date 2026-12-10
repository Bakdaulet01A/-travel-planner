# Postman checks (section 2 of the lab)

Screenshots go to `docs/postman/` with the names below. Use only test data and
delete the test trips at the end, so MockAPI is empty again.

## Environment

In Postman create an environment **Travel Planner** with variables:

| Variable | Value |
|---|---|
| `trips` | `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/trips` |
| `countries` | `https://countries.dev` |
| `auth` | `https://dummyjson.com` |

## Requests

| # | Request | Body (raw JSON) | Expect | Screenshot |
|---|---|---|---|---|
| 1 | `GET {{countries}}/countries?fields=name,alpha3Code,flag,capital,region,population` | — | 200, list | `01_countries_list.png` |
| 2 | `GET {{countries}}/name/japan` | — | 200, list with nested `currencies`, `languages`, `flags` | `02_countries_search.png` |
| 3 | `GET {{countries}}/region/Europe` | — | 200 | `03_countries_region.png` |
| 4 | `GET {{countries}}/alpha/JPN` | — | 200, one object | `04_countries_detail.png` |
| 5 | `GET {{countries}}/name/zzzz` | — | **404** `Country not found` | `05_countries_404.png` |
| 6 | `POST {{auth}}/auth/login` | `{"username":"nobody","password":"wrong"}` | **400** `Invalid credentials` | `06_login_400.png` |
| 7 | `POST {{auth}}/auth/login` | a test user from dummyjson.com/users | 200 with `accessToken` — **blur the token** before the screenshot | `07_login_200.png` |
| 8 | `GET {{trips}}` | — | 200, `[]` | `08_trips_list.png` |
| 9 | `POST {{trips}}` | see below | **201**, object with `id` | `09_trips_post_201.png` |
| 10 | `GET {{trips}}/{{id}}` | — | 200 | `10_trips_get.png` |
| 11 | `PUT {{trips}}/{{id}}` | same body with `"rating": 5, "status": "booked"` | 200 | `11_trips_put.png` |
| 12 | `DELETE {{trips}}/{{id}}` | — | 200 | `12_trips_delete.png` |
| 13 | `GET {{trips}}/{{id}}` after delete | — | 500 on this MockAPI project (not 404) — note it, the app shows the server error | `13_trips_after_delete.png` |

Body for request 9 (header `Content-Type: application/json`):

```json
{
  "countryCode": "JPN",
  "countryName": "Japan",
  "flag": "🇯🇵",
  "startDate": "2027-04-01T00:00:00.000",
  "endDate": "2027-04-10T00:00:00.000",
  "budget": 2500,
  "rating": 0,
  "status": "planned",
  "notes": "Postman test"
}
```

To fill `{{id}}` automatically, add to the **Tests** (post-response script) of request 9:

```js
pm.environment.set("id", pm.response.json().id);
```

Each screenshot should show the method, the URL, the status code and the body.
Never leave a real token visible.

## Evidence recorded on 2026-12-11

The user ran the requests in Postman and saved these screenshots (in the order they were taken):

| File | Request | Result | Plan row |
|---|---|---|---|
| `01_get_trips_empty.png` | `GET /trips` | 200 `[]` | 8 |
| `02_post_trip.png` | `POST /trips` | 201, `id "2"` | 9 |
| `03_put_trip.png` | `PUT /trips/2` (budget, rating, status) | 200 | 11 |
| `04_delete_trip.png` | `DELETE /trips/2` | 200 | 12 |
| `05_get_trip_500.png` | `GET /trips/99999` | 500 `Something went wrong while parsing response JSON` | 13 |
| `06_get_countries.png` | `GET countries.dev/countries` | 200, 62.6 KB, nested `maps`, `flags` | 1 |
| `07_search_country.png` | `GET countries.dev/name/Japan` | 200 | 2 |
| `08_get_region.png` | `GET countries.dev/region/Europe` | 200 | 3 |
| `09_login_success.png` | `POST dummyjson.com/auth/login` (public test user) | 200; tokens blacked out | 7 |
| `10_login_invalid.png` | `POST dummyjson.com/auth/login`, wrong password | 400 `Invalid credentials` | 6 |
| `11_get_country_alpha.png` | `GET countries.dev/alpha/JPN` | 200, one object with nested `flags` | 4 |
| `12_search_country_404.png` | `GET countries.dev/name/zzzz` | 404, text `Country not found` | 5 |
| `13_get_trip_by_id.png` | `GET /trips/1` (trip created by a separate POST, deleted afterwards) | 200 | 10 |

All 13 plan rows are covered. No token is visible (`09` was blacked out before commit).
MockAPI was empty (`[]`) after the run.
