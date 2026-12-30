# WiM-Wrapped-2026
Review of activity on Discord for WiM community

# Music 2026 personalized reveal.js reports

This starter is designed to be copied into an existing GitHub Pages repository.

## Files
- `music_2026.qmd`: single parameterized reveal.js template.
- `scripts/render_reports.R`: loops over usernames and renders separate HTML files.
- `docs/`: publication target (adjust to your actual Pages source).
- `_quarto.yml`: default project configuration, with automatic project rendering disabled.

## Run
In dataprep.R:

source("scripts/render_reports.R")"

## Publish

Push to github. Github pages set up to publish from main/docs

The Pages URL pattern for a project repository is `https://YOURNAME.github.io/YOURREPO/music-2026/greg_l.html`.
For a user site repository (`YOURNAME.github.io`), it is `https://YOURNAME.github.io/music-2026/greg_l.html`.

URL list on googledoc posted to WiM Discord

## Important
- All Pages content is public, even if a URL is not linked from an index.
- Do not overwrite an existing `_quarto.yml` in your Pages repository; merge settings if needed.
- `embed-resources: true` makes standalone reveal.js HTML files convenient to publish.

## Slide navigation
The template uses one continuous sequence of horizontal slides. Desktop viewers can advance with Enter, Space, or arrow keys; touch users can swipe. Navigation controls and a progress indicator are enabled, and slide numbers are hidden.

## Existing GitHub Pages repository
Your Pages deployment is already set to the `master` branch and `/docs` folder. Keep those settings and copy the template and script into your existing repository. Do not overwrite its existing `_quarto.yml`; merge only if needed. Generated HTML goes into `docs/music-2026/`. Push with `git push origin master`.
