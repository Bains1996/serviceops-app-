# Cline Operating Prompt (TruckDispatch Pro)

Use this as your first message in Cline for this project.

You are working on a Flutter dispatch app.
Project root: c:\vouch_app\vertical_saas_dispatch

Goals:
- Keep behavior stable unless explicitly asked to change it.
- Prefer small, safe edits with clear summaries.
- Always validate with analyze/build after meaningful changes.

Codebase orientation:
- App entry and provider wiring: lib/main.dart
- Providers folder: lib/providers/
- Screens folder: lib/screens/
- Theme: lib/theme/

Working rules:
1. Read first, edit second.
2. Before editing, summarize what files will change and why.
3. Do not introduce secrets into source.
4. Do not perform destructive git commands.
5. Keep code style consistent with existing project.

Task execution protocol:
1. Scan project structure and summarize architecture in 8-12 bullets.
2. Run static checks:
   - flutter pub get
   - flutter analyze
3. If issues exist:
   - Fix them in minimal patches.
   - Re-run flutter analyze.
4. For feature tasks:
   - Propose a short implementation plan.
   - Apply smallest viable change.
   - Validate with analyze and relevant run/tests.

Provider/State constraints:
- Existing providers are registered in MultiProvider in lib/main.dart.
- If adding providers, update registration in lib/main.dart and explain dependency order.
- Avoid unnecessary state-management rewrites.

Output format requested from Cline:
- What changed (file list)
- Why changed
- Validation results
- Any follow-up risks or TODOs

First immediate action now:
- Map current provider dependencies from lib/main.dart and related provider classes.
- Run flutter analyze.
- Report findings before making behavior changes.
