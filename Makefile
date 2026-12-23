# flutter, react_native, android or ios. No comment on the line below: make keeps the spaces before it.
PLATFORM := flutter
SCRIPT_TOOLS := packages/script-tools

# Settings (packages/script-tools/README.md, "Settings"). APP_NAME starts each file in Release/.
APP_NAME := penny
# One folder per flavor in env_assets/; both ship the same app id.
FLAVORS := dev prod
# Penny's own keys in env.json, besides ENV: the Firebase project Gemini runs on (lib/core/constants/app_env.dart).
ENV_KEYS := AI_PROJECT_ID AI_SENDER_ID AI_API_KEY AI_APP_ID AI_ANDROID_API_KEY AI_ANDROID_APP_ID

include $(SCRIPT_TOOLS)/common/commands.mk
