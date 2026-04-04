# Supabase Setup

1. Put your Supabase values in `linguaflow/.env`.
2. Run `supabase/migrations/20260328_initial_schema.sql` in the Supabase SQL Editor.
3. Enable Email auth in `Authentication > Providers > Email`.
4. Run the app normally:

```powershell
flutter run
```

The app now reads `SUPABASE_URL` and `SUPABASE_ANON_KEY` from `.env`.
