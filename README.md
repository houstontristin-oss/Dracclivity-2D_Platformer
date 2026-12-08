# Dracclivity
### An Original 2D Precision Platformer Built with Godot

**Developer:** Tristin Houston  
**Engine:** Godot 4.7  
**Language:** GDScript  
**Project Type:** Independent Game Development Project  
**Status:** In Development

---

## About the Project

Dracclivity is an independently developed 2D precision platformer inspired by games that emphasize responsive movement, challenging level design, and meaningful progression.

The project follows a young dragon on a journey through a dangerous mountain world, gradually developing new abilities and growing stronger while exploring increasingly challenging environments.

What began as an opportunity to learn the Godot game engine has evolved into a larger project involving gameplay programming, physics, animation, level design, and original pixel art.

Rather than relying on prebuilt gameplay systems, I am developing the core mechanics myself, experimenting with different approaches, identifying problems, and refining the experience through continuous testing.

My primary goal is to create a responsive and satisfying movement system that serves as the foundation for the rest of the game.

## Key Features & Development Highlights

### Player Movement & Physics

A significant portion of development has focused on creating a responsive player controller that feels consistent and rewarding to use.

Current development includes:

- Custom horizontal movement with walking and sprinting speeds.
- Gravity and jump physics with adjustable movement values.
- **Coyote Time:** Allows players to jump shortly after leaving a platform.
- **Jump Buffering:** Registers jump inputs shortly before landing so players don't have to time their inputs perfectly.
- **Variable Jump Height:** Allows players to influence jump height by controlling how long they hold the jump button.
- Wall sliding and wall-related movement mechanics.
- Movement tuning to balance responsiveness, precision, and difficulty.

These systems have required experimentation with physics values, input handling, collision behavior, and movement timing to achieve a consistent gameplay experience.

### Character Animation

I am developing and integrating original character artwork into the gameplay system.

Current animation work includes:

- Idle and breathing animations.
- Walking and running animations.
- Directional movement and turning.
- Animation transitions based on player movement.

This has also involved working through sprite orientation, animation timing, and integrating custom assets into Godot's animation system.

### Level Design & Environment

The project uses a handcrafted testing environment to develop and evaluate player movement across different terrain types.

Development environments include:

- Flat surfaces and platforms.
- Slopes and elevation changes.
- Stair-like terrain.
- Drops and vertical sections.
- Gaps that require precise jumping.
- Collision boundaries and movement testing areas.

I am also developing an original pixel art environment using tile-based assets, with an emphasis on creating a cohesive visual style.

### World & Progression

Dracclivity is designed around a larger progression system in which the protagonist grows from a hatchling into an increasingly powerful dragon.

The long-term vision includes:

- Multiple environments with distinct visual identities.
- New movement abilities unlocked through progression.
- Increasingly challenging platforming sections.
- Exploration and collectible resources.
- A world that gradually opens up as the character develops.

The progression system is intended to make character growth directly influence how players interact with the environment.

---

## Technologies & Tools

| Technology | Application |
|---|---|
| Godot Engine 4.7 | Game development and scene management |
| GDScript | Gameplay programming and player logic |
| Git & GitHub | Version control and project management |
| Aseprite | Pixel art and sprite development |
| Godot Animation System
