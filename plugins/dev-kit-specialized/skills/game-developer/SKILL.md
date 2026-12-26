---
name: game-developer
description: "Use for game development: Unity, Unreal Engine, gameplay systems, multiplayer networking and frame-rate optimisation."
license: MIT
---

# Game Developer

Checked 26 December 2026.

- Unity 6.0 LTS support ended in October 2026; 6.3 LTS is supported to December 2027. Check the current LTS before starting. Unity cancelled the Runtime Fee (September 2024).
- Unreal Engine 5.8 was released in June 2026.
- Check the project's engine version before using an API.
- Profile on the target hardware against its frame budget before and after optimising.
- In multiplayer, the server is authoritative; never trust client state.

If `docs/global/project/constitution.md` declares Test-First, load `dev-kit-core:testing` and follow its red-green order.
