---
name: visual-asset-generator
description: Use to produce icons, favicons, social images, logos or image-generation prompts for a project.
---

# Visual Asset Generator

1. Take brand context from `docs/global/design/DESIGN.md`, the README or the user's description.
2. Use an image-generation tool already available in the session. If there is none, give the user the prompt to paste elsewhere; do not ask them to install one.
3. Save to the project's asset directory with its filename conventions.

- App icons: 1024×1024, a simple shape that still reads at 16px. Check the target platform's rules on transparency.
- Favicons must read at 16 and 32px. Open Graph images: 1200×630, no small text.
- Image generators return raster files; do not claim an SVG logo unless you produced vector paths.
