# closeflow-studio.github.io

Static site for **CloseFlow Studio** — free finance calculators, Excel templates and finance
guides for month-end close, financial modeling, lease accounting and hospitality reporting.

- `/` — brand hub: three browser-based calculators (cash runway, break-even, budget variance),
  ten-product template catalogue with direct Gumroad and Payhip links, free starter kit and
  guide index.
- `/premium-templates/` — ten SKUs ($0 → $9 → $19 → $29 → $39 → $49 → $59 → $65 → $129), with
  both storefront links and UTM tags (`utm_campaign=next_step_<key>`). The All-Access bundle
  leads as the best-value card; the month-end close and global HQ cards carry click-to-play
  walkthrough posters that load nothing from YouTube until the visitor presses play.
- `/finance-resources/` — the five long-form guides.
- `/guides/` — five published guides, kept at their original URLs with Article + BreadcrumbList
  + FAQPage JSON-LD.
- `/privacy.html` — permanent redirect to `/privacy-policy/` (the old published URL).
- `sitemap.xml`, `robots.txt`, `404.html`, `googlec145b558d3303b60.html` (Search Console
  verification), `assets/` (stylesheet, OG images, logo, favicons).

All calculator logic runs in the browser; there are no cookies, no analytics, no third-party
scripts and no webfonts. `.nojekyll` is present so GitHub Pages serves the `_astro/` assets.

## Deploying

Published as a GitHub Pages **user site** from the `main` branch, root folder, of this
repository (owner `Closeflow-Studio`, repository `closeflow-studio.github.io`).

Content is generated from the `finance-portal-v1/` Astro project in the
`Closeflow-Studio/Closeflow-Studio` repository:

```bash
cd finance-portal-v1
pnpm install --frozen-lockfile
SITE_URL=https://closeflow-studio.github.io pnpm verify   # test + check + build + verify-build
```

Then copy everything inside `dist/` (including `.nojekyll`) over this repository's root,
commit and push to `main`. GitHub Pages rebuilds automatically; `gh api repos/Closeflow-Studio/closeflow-studio.github.io/pages`
reports `status: built` when the new build is live.
