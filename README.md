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

## Backend integration dependencies

The current ASP.NET Core contract provides CompanyAdmin endpoints for
authentication, representatives, clients, medicines, tasks, and reports.

Dashboard statistics, visit monitoring, performance analytics,
notifications/read status, company profile operations, preferences,
password change, two-factor authentication, and refresh tokens are not
present in the verified API contract. These areas use explicit unavailable
states in the authenticated app rather than fake data or simulated success.
