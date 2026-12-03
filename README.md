# MedTrack Company App

A mobile-first Flutter application for managing a pharmaceutical sales team.
The interface follows the supplied MedTrack Company Dashboard showcase.

## Run locally

```powershell
flutter pub get
flutter run -d windows
```

The app connects to the ASP.NET Core API. The default base URL is
`http://127.0.0.1:5097`. It can be changed persistently through
`SharedPreferences` using the `medtrack_api_base_url` key or at launch with:

```powershell
flutter run -d windows --dart-define=MEDTRACK_API_BASE_URL=http://127.0.0.1:5097
```

## Backend integration

The authenticated Company Admin app uses the ASP.NET Core API for login,
session refresh and logout, representatives, clients, medicines, tasks,
dashboard statistics, visit history and details, reports and review actions,
performance analytics, notifications, company profile and preferences,
password changes, and two-factor authentication. API failures are surfaced in
the relevant screen rather than replaced with production mock data.

The API base URL defaults to `http://127.0.0.1:5097` and can be overridden with
`MEDTRACK_API_BASE_URL` as shown above. The app requires a reachable backend and
an authorized Company Admin account for authenticated workflows.
