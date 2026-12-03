## Hosted calls must reach the native sidecar without provider credentials.
include "../src/matrix_games/llm"

block:
  putEnv("COWORLD_LLM_ENDPOINT", "http://127.0.0.1:9100/")
  putEnv("COWORLD_LLM_MODEL", "anthropic/claude-sonnet-4.6")
  putEnv("AWS_ENDPOINT_URL_BEDROCK_RUNTIME", "http://retired.invalid")
  putEnv("ANTHROPIC_API_KEY", "local-key-must-not-be-used")
  delEnv("COWORLD_LLM_TEMPERATURE")
  let client = newLlmClient(GameConfig())
  for slot in 0 .. 1:
    let request = client.requestFor("rules", "private view", slot)
    doAssert request.url == "http://127.0.0.1:9100/v1/messages"
    doAssert request.headers["X-Coworld-Player-Slot"] == $slot
    let body = parseJson(request.body)
    doAssert body["model"].getStr() == "anthropic/claude-sonnet-4.6"
    doAssert not body.hasKey("anthropic_version")
    doAssert not body.hasKey("output_config")
    doAssert not body.hasKey("temperature")
    doAssert not body.hasKey("top_p")
    doAssert not body.hasKey("thinking")
  putEnv("COWORLD_LLM_TEMPERATURE", "0")
  let pinned = newLlmClient(GameConfig())
  let pinnedBody = parseJson(pinned.requestFor("rules", "private view", 0).body)
  doAssert pinnedBody["temperature"].getFloat() == 0.0
  delEnv("COWORLD_LLM_TEMPERATURE")
  delEnv("COWORLD_LLM_MODEL")
  let defaulted = parseJson(
    newLlmClient(GameConfig()).requestFor("rules", "private view", 0).body)
  doAssert defaulted["model"].getStr() == "anthropic/claude-haiku-5.5"
  doAssert not defaulted.hasKey("temperature")
  echo "hosted sidecar routing and seat attribution passed"
