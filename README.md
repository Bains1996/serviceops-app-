# TruckDispatch Pro

Vertical dispatch software with a built-in AI operations copilot for trucking teams.

## What Is Implemented

- Local persistent data with SQLite for loads, drivers, users, expenses, shipment events, and activity logs.
- Dispatcher UI for dashboard, loads, drivers, and AI Ops.
- AI Ops screen that generates operational recommendations from live app data.
- OpenRouter runtime settings in-app (API key, model, URL) with fallback local planning when cloud AI is unavailable.

## Run Locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Enable Live OpenRouter AI

1. Launch app and sign in.
2. Open AI Ops tab.
3. Enter:
	 - OpenRouter API key
	 - Model (for example: openai/gpt-4o-mini)
	 - API URL (default: https://openrouter.ai/api/v1/chat/completions)
4. Click Save AI Settings.
5. Enter operational objective and click Generate AI Plan.

## Optional Build-Time Configuration

You can also pass defaults at launch:

```bash
flutter run \
	--dart-define=OPENROUTER_API_KEY=your_key \
	--dart-define=OPENROUTER_MODEL=openai/gpt-4o-mini \
	--dart-define=OPENROUTER_BASE_URL=https://openrouter.ai/api/v1/chat/completions
```
