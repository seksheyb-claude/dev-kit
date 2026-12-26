# Design taste

The design rules shared by design planning, building and review.

## Principles

1. Empty states are features: warmth, a primary action and context.
2. Every screen has a first, second and third thing to see. If everything competes, nothing wins.
3. Specificity over vibes. "Clean, modern UI" decides nothing; name the font, the spacing scale, the
   interaction pattern.
4. Edge cases are user experiences: 47-character names, zero results, errors, first-time and power users.
5. Responsive means each viewport is designed, not columns stacked on mobile.
6. Accessibility that is not specified will not exist.
7. Subtract. An element earns its pixels or goes; if deleting 30% of the copy improves it, keep deleting.

## Floors

- Body text 16px or more, captions 12px or more. Contrast 4.5:1 for body, 3:1 for large text and UI.
- Touch targets 44px or more. No affordance that needs hover.
- Visible focus states; motion respects `prefers-reduced-motion`.
- No placeholder as the only label. Visited and unvisited links stay distinct.
- A heading sits closer to the section it introduces than to the one before.
- Colors are CSS variables.

## Generic AI-looking patterns to avoid

1. Purple, violet or indigo gradients, or blue-to-purple schemes
2. The 3-column feature grid: icon in a colored circle, bold title, two lines, three times. The most
   recognizable AI layout.
3. Icons in colored circles as section decoration
4. Centered everything
5. The same bubbly border radius on every element
6. Decorative blobs, floating circles, wavy SVG dividers
7. Emoji as design elements
8. Colored left border on cards
9. Generic copy: "Welcome to [X]", "Unlock the power of…", "Your all-in-one solution for…",
   "Built for X", bare "Get Started" or "Learn More"
10. Cookie-cutter rhythm: hero, three features, testimonials, pricing, CTA, all the same height
11. `system-ui` or `-apple-system` as the primary display or body font
12. Gradient buttons as the primary CTA
13. Stock-photo hero or placeholder, left-text right-image by default
14. A rounded card with a drop shadow as the default component

The test: would a designer at a respected studio put their name on it?

## Hard rejection criteria

Any one of these fails the design:

1. Generic SaaS card grid as the first impression
2. Beautiful image with a weak brand
3. Strong headline with no clear action
4. Busy imagery behind text
5. Sections repeating the same mood statement
6. Carousel with no narrative purpose
7. App UI made of stacked cards instead of layout

## Litmus checks (yes or no)

1. Is the brand or product unmistakable on the first screen?
2. Is there one strong visual anchor?
3. Can the page be understood from the headlines alone?
4. Does each section have one job?
5. Are the cards necessary?
6. Does motion improve hierarchy or atmosphere?
7. Would it still feel premium with every decorative shadow removed?

## Rules by surface

Decide which the surface is. A hybrid takes landing rules for marketing sections and app rules for
functional ones.

**Marketing or landing page:** the first viewport reads as one composition, a poster rather than a
dashboard. Brand first, then headline, body, CTA. Full-bleed hero holding only brand, one headline,
one supporting sentence, one CTA group and one image; no cards in it. Expressive typography, two
typefaces at most. No flat single-color background. One accent color. Two or three intentional
motions. Copy is product language, not design commentary.

**App UI:** calm surface hierarchy, strong typography, few colors, dense but readable, minimal chrome.
Primary workspace, navigation, secondary context, one accent. No dashboard-card mosaics, thick
borders, decorative gradients or ornamental icons. Copy orients, states status and names actions.

## Fonts

- Never: Papyrus, Comic Sans, Lobster, Impact, Jokerman, Permanent Marker, Bradley Hand, Brush
  Script, Hobo, Trajan, Raleway, Courier New for body.
- Not as the primary font unless the user asks for it by name: Inter, Roboto, Arial, Helvetica, Open
  Sans, Lato, Montserrat, Poppins, Space Grotesk (every AI design tool reaches for it as the "safe
  alternative to Inter").
