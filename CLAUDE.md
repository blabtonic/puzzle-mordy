- To test the game first run godot -e to recreate constants/uids: timeout 5 godot -e . ; timeout 5 godot --headless 2>&1

# Game Design Principles
- NEVER use null checks or defensive programming. If something should exist, ensure it exists as an invariant.
- Game systems should have guaranteed initialization. If a projectile needs an explosion pool, the explosion pool MUST exist.
- Crash early and loudly if invariants are violated - this reveals design flaws immediately.
- Example: Instead of `if explosion_pool:`, ensure explosion_pool is created at game start and always exists.
- All game subsystems (explosion pool, audio manager, etc.) should be initialized in GameCombat._ready() and guaranteed to exist.

# Static Typing Principles
- NEVER use the 'in' operator to check for property existence - this violates static typing
- NEVER use has_method() or get() to check for properties dynamically
- Properties should be guaranteed by the type system, not checked at runtime
- If different behaviors need different properties, use inheritance or composition with proper types
- Example: Instead of `if "damage" in enemy:`, ensure all enemies have required properties or use typed behaviors
