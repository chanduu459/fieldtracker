# FieldTracker - Employee Attendance and Live Tracking

Production-ready Flutter + Supabase app with:

- Admin panel
- Employee panel
- Attendance check-in/check-out
- Live location and map tracking
- Supabase Auth + PostgreSQL + RLS
- MVVM architecture with Riverpod

## Features

### Admin
- Secure login
- Employee CRUD (add, edit, delete)
- Activate/deactivate employee
- Attendance reports with date/status filter
- Dashboard analytics
- Live map tracking of all employee updates

### Employee
- Secure login
- Check-in/check-out attendance
- Attendance history and total work hours
- Live location sharing
- Profile update
- Logout

## Project Structure

```text
lib/
	core/
	models/
	services/
	repositories/
	viewmodels/
	views/
	widgets/
	main.dart
```

## Setup

1. Create a Supabase project.
2. Run SQL from `supabase/schema.sql` in Supabase SQL Editor.
3. Enable Email Auth in Supabase.
4. Add Google Maps key for Android/iOS.
5. Run Flutter app with Supabase env vars:

```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

## Security Notes

- RLS is enabled for all business tables.
- Employees only access their own attendance/location data.
- Admin can access all records.
- Duplicate same-day attendance prevented by unique constraint `(user_id, date)`.

## Background Location

- Foreground live tracking stream is active while app is running.
- Background periodic task uses Workmanager (Android periodic constraints apply).
- App prompts for permission and handles denied/permanently denied/GPS-disabled states.

