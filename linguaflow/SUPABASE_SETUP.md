# Supabase Setup

1. Create a Supabase project.
2. In the SQL editor, run [`supabase/migrations/20260328_initial_schema.sql`](C:/Users/yanal/Downloads/openacess/immersion-aid/linguaflow/supabase/migrations/20260328_initial_schema.sql).
3. In `Authentication > Providers > Email`, enable email/password sign-in.
4. For easier development, disable email confirmation. If you keep confirmation enabled, new users must verify their email before they can sign in.
5. Copy your project URL and anon key.
6. Run the app with:

```powershell
flutter run --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Or paste the values into [`.vscode/supabase.local.json`](C:/Users/yanal/Downloads/openacess/immersion-aid/linguaflow/.vscode/supabase.local.json) and run:

```powershell
.\scripts\start_with_supabase.ps1
```

If you use VS Code, you can also replace the placeholders in [`.vscode/launch.json`](C:/Users/yanal/Downloads/openacess/immersion-aid/linguaflow/.vscode/launch.json) and start the `LinguaFlow (Supabase)` launch profile.

The app uses:
- `profiles` for username metadata
- `user_state` for lessons, flashdecks, and reading progress
- `media` storage bucket for uploaded files
