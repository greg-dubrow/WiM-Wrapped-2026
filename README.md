# WiM-Wrapped-2026
Review of activity on Discord for WiM community

# Music 2026 personalized reveal.js reports

This starter is designed to be copied into an existing GitHub Pages repository.

## Files
- `music_2026.qmd`: single parameterized reveal.js template (placeholder metrics).
- `scripts/render_reports.R`: loops over usernames and renders separate HTML files.
- `docs/music-2026/`: publication target (adjust to your actual Pages source).
- `_quarto.yml`: default project configuration, with automatic project rendering disabled.

## Run
From the repository root:

```sh
Rscript scripts/render_reports.R
```

Or for a single test:

```sh
quarto render music_2026.qmd --to revealjs --output steve.html --output-dir docs/music-2026 -P username:Steve -P year:2026
```

This produces `docs/music-2026/steve.html` and analogous files for the other users.

## Publish
If GitHub Pages is already configured to publish from `main` / `docs`, commit and push the generated output:

```sh
git add music_2026.qmd scripts/render_reports.R docs/music-2026
git commit -m "Publish personalized 2026 music reports"
git push origin master
```

The Pages URL pattern for a project repository is `https://YOURNAME.github.io/YOURREPO/music-2026/steve.html`.
For a user site repository (`YOURNAME.github.io`), it is `https://YOURNAME.github.io/music-2026/steve.html`.

## Important
- This template contains TBD placeholders until your metric script is connected.
- All Pages content is public, even if a URL is not linked from an index.
- For real users, use a stable unique user ID for filenames to avoid name collisions.
- Do not overwrite an existing `_quarto.yml` in your Pages repository; merge settings if needed.
- If your site publishes from a different folder, change `docs/music-2026` in the script.
- `embed-resources: true` makes standalone reveal.js HTML files convenient to publish.

## Slide navigation
The template uses one continuous sequence of horizontal slides. Desktop viewers can advance with Enter, Space, or arrow keys; touch users can swipe. Navigation controls and a progress indicator are enabled, and slide numbers are hidden.

## Existing GitHub Pages repository
Your Pages deployment is already set to the `master` branch and `/docs` folder. Keep those settings and copy the template and script into your existing repository. Do not overwrite its existing `_quarto.yml`; merge only if needed. Generated HTML goes into `docs/music-2026/`. Push with `git push origin master`.
