# MockAPI setup (trips backend)

The `trips` collection lives on [mockapi.io](https://mockapi.io). The app reads
the host from `--dart-define-from-file=env/dev.json` (`API_HOST`, `API_BASE_PATH`).

## Resource `trips`

| Field | MockAPI type | Example | Notes |
|---|---|---|---|
| `id` | Object ID | `"1"` | created by MockAPI, a string |
| `countryCode` | String | `"JPN"` | countries.dev `alpha3Code` |
| `countryName` | String | `"Japan"` | |
| `flag` | String | `"🇯🇵"` | emoji from REST Countries |
| `startDate` | String | `"2027-04-01T00:00:00.000"` | ISO 8601, parsed with `DateTime` |
| `endDate` | String | `"2027-04-10T00:00:00.000"` | not before `startDate` |
| `budget` | Number | `2500` | read as `num`, stored as `double` |
| `rating` | Number | `4` | 0 = not rated, 1..5 |
| `status` | String | `"planned"` | `planned` / `booked` / `completed` |
| `notes` | String | `"Cherry blossom"` | optional |

## Steps

1. Sign in on mockapi.io and create a project, for example `travel-planner`.
   Leave the API prefix as `/api/v1`.
2. Create a resource named exactly `trips`.
3. In the schema remove the generated fields (`name`, `avatar`, `createdAt`)
   and add the fields from the table above with type **String** or **Number**
   (use String, not Faker, for dates and status).
4. Set the number of generated rows to **0**, so no random data with wrong
   types appears. Save.
5. Copy the endpoint, which looks like `https://<project-id>.mockapi.io/api/v1/trips`.
   Put `<project-id>.mockapi.io` into `API_HOST` in `env/dev.json` and `env/prod.json`.
6. In Postman (before writing Dart, R8 / section 2 of the lab):
   - `POST .../trips` with a JSON body from the table → expect **201**;
   - `GET .../trips` → **200**, a list;
   - `PUT .../trips/1` → **200**;
   - `DELETE .../trips/1` → **200**;
   - `GET .../trips/999` → **404**.
   Save the screenshots in `docs/postman/`.
7. Do the same for `https://countries.dev/name/japan?fields=name,alpha3Code,flag,capital,region,population`,
   `https://countries.dev/alpha/JPN` and `POST https://dummyjson.com/auth/login`
   (wrong password → **400** `{"message":"Invalid credentials"}`).

Status codes MockAPI is expected to return (checked by `HttpTripRepository`):
create 201, delete 200 (204 also accepted), unknown id 404.

## Checked on 2026-12-10

With curl and from the app on the emulator: `GET` list 200, `POST` 201, `PUT` 200,
`GET` by id 200, `DELETE` 200; test records were deleted afterwards.
This MockAPI project answers **500** (not 404) for an id that does not exist,
so the app shows the server-error message in that case.
