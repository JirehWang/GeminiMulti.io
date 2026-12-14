---
name: gsap
description: Official GSAP animation skill covering core tweens, timelines, ScrollTrigger, React (`useGSAP`), Vue/Svelte frameworks, GSAP plugins (Flip, Draggable, SplitText, SVG, ScrollSmoother), performance optimization, and `gsap.utils`. Load the relevant reference file on demand.
---

# GSAP Animation (Unified Skill)

Use GSAP for web animations, timelines, scroll-driven motion, and framework-scoped animation cleanup. Read only the reference file(s) needed for the current task:

## Reference Modules (Load On Demand)

- **Core API & matchMedia**: [references/core.md](references/core.md) (`gsap.to`, `from`, `fromTo`, easing, stagger, `prefers-reduced-motion`)
- **Timelines & Sequencing**: [references/timeline.md](references/timeline.md) (`gsap.timeline()`, position parameter, nesting)
- **ScrollTrigger**: [references/scrolltrigger.md](references/scrolltrigger.md) (scroll-linked animation, pinning, scrub, parallax)
- **React / Next.js**: [references/react.md](references/react.md) (`useGSAP`, refs, `gsap.context()`, unmount cleanup)
- **Vue / Svelte / Other Frameworks**: [references/frameworks.md](references/frameworks.md) (lifecycle scoping and cleanup)
- **Plugins**: [references/plugins.md](references/plugins.md) (Flip, Draggable, ScrollToPlugin, ScrollSmoother, SplitText, SVG/physics)
- **Performance**: [references/performance.md](references/performance.md) (transforms, avoiding layout thrashing, 60fps batching)
- **Utilities**: [references/utils.md](references/utils.md) (`clamp`, `mapRange`, `normalize`, `interpolate`, `snap`, `wrap`, `pipe`)
