# Architecture

The [entry file](../skills/ac-lua-dashboard-developer/SKILL.md) selects relevant topics. UI metadata in `agents/openai.yaml` supplies a display name and a default prompt. Eleven reference articles and a field index support focused lookups. Two Valhalla case notes record evidence and limitations. Four examples separate the display, layout adapter, components and diagnostic probe.

Keep the existing update callback. Construct state once per screen, update once per callback and reuse the snapshot for drawing. Tie thresholds, keys and layout geometry to the target car. See the [component wiring notes](../skills/ac-lua-dashboard-developer/examples/components/example.md).

The offline checks use LuaJIT 2.1. In one trusted example directory at a time, run `luajit check.lua` with a fresh interpreter. The checks simulate host behaviour. Never load check.lua into a vehicle.

## Sources and rights

- [Version fingerprints](../skills/ac-lua-dashboard-developer/references/compatibility.md) identify SDK revisions and community configuration examples. The [CSP SDK](https://github.com/ac-custom-shaders-patch/acc-lua-sdk) and [CSP distributions](https://acstuff.club/patch/) remain upstream. The CSV indexes field names, types and line numbers.
- The examples use project-authored Lua and a generated bitmap digit atlas. No vehicle models, game binaries, fonts, private screenshots, original car scripts or raw logs are distributed.
- Case notes describe specific implementations. External links, trademarks and third-party materials retain their respective ownership. The project is independent of the game, CSP and vehicle manufacturers.
