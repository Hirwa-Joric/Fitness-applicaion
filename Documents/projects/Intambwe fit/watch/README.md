# wger Watch (Wear OS)

Lightweight Wear OS companion for wger with simple, independent auth.

What’s included
- Manual login and signup directly on the watch
- Server URL input (defaults to https://wger.de)
- Fetch latest routine and start/end workout sessions
- Persistent token + server URL via SharedPreferences

What’s removed
- Phone↔watch auth bridging and wearable message channel
- Google Play Services Wearable dependency and related Android glue

Usage
1) Open the app on your Wear OS watch
2) Enter Server URL (use your server; default is https://wger.de)
3) Choose Login or Sign up and enter credentials
4) After logging in, start or end your latest routine’s session

Notes
- The watch does not auto-login from the phone; accounts are independent
- You can change servers any time on the login screen
