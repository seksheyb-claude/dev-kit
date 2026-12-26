---
name: diagram
description: Draw a diagram from plain English as mermaid, rendered to SVG/PNG with the .mmd kept as the editable source. Use when asked to "draw a diagram", "diagram this", "make a flowchart", "visualize the architecture", or turn mermaid into an image.
---

# /diagram

The outcome is a rendered diagram the user has seen, plus its editable source. A `.mmd` file alone is not a diagram.

## Author

Write the source to `<outdir>/<slug>.mmd` first; every later content change is made there. `<outdir>` is the current directory when it is a git repo, else a temp directory; `<slug>` is kebab-case, 40 characters or fewer. Aim for 5-15 nodes; split a larger one and say why.

## Render

```bash
npx -y @mermaid-js/mermaid-cli -i <outdir>/<slug>.mmd -o <outdir>/<slug>.svg
npx -y @mermaid-js/mermaid-cli -i <outdir>/<slug>.mmd -o <outdir>/<slug>.png --scale 3
```

Fix parse errors and render again. If the CLI cannot run, use a surface that renders mermaid fences, or show the source for mermaid.live and say what to install (`npm i -g @mermaid-js/mermaid-cli`). Never claim a render that did not happen.

Then read the PNG so the user sees it, and list the paths. End with DONE, or BLOCKED with the reason when nothing could be rendered.

For a markdown or PDF target that renders mermaid natively, embed the fence rather than the image.

**Excalidraw (flowcharts only, on request):** an editable `<slug>.excalidraw` needs `@excalidraw/mermaid-to-excalidraw` running in a browser page. If that is not set up, skip it and say so. If the user has rearranged the scene by hand, do not regenerate over their layout for a layout change; they export the images from excalidraw.com.

## Keeping `.mmd` and embedded fences in sync

Every embedded fence that has an `.mmd` source carries this comment immediately above it:

````
<!-- diagram:source=<path/to/slug.mmd> -->
```mermaid
...
```
````

Both directions, before calling the work done, for as long as the document lives:

1. **`.mmd` edited** → grep for `diagram:source=<that path>`, replace each fence with the new source, and re-render the images.
2. A **fence edited in place** → write its content back to the `.mmd` named above it, and re-render.
3. A fence with no marker → find or create its `.mmd`, write the content there, and add the comment.
