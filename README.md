# NPS Buoy Project page

Project page for the **NPS Buoy Project: End Effectors for Deploying and Retrieving Ocean Sensors on a
Moored PowerBuoy** (Stanford University, with the Naval Postgraduate School).

Live at https://juhyunn0.github.io/NPS-Buoy/

A static site (Bulma 0.9.1), built the same way as the
[Swim-out-of-Sim page](https://juhyunn0.github.io/SWIRL/). GitHub Pages serves it from the root of the
`main` branch, so every push to `main` updates the live page within a minute or two.

## Preview locally

```bash
python3 -m http.server 8000   # run from this folder
```

Then open http://localhost:8000.

## Folders

| Path | What it holds |
| --- | --- |
| `index.html` | The page |
| `static/css/index.css` | Its styles (Bulma is `static/css/bulma.min.css`) |
| `static/videos/`, `static/images/` | Web-ready clips, posters, figures and photos, made by `scripts/build-media.sh` |
| `fig/` | The originals: videos, figures and the collaborators collage (local only, not in the repository) |
| `scripts/build-media.sh` | Rebuilds everything in `static/videos` and `static/images` from `fig/` |

## After changing the styles

`index.html` loads `static/css/index.css?v=…`. Change the `v` value (to anything new, such as the first
characters of `md5 -q static/css/index.css`) whenever you change `index.css`. GitHub Pages lets browsers
reuse a file for 10 minutes, so without a new `v` a visitor can get the new page with the old styles.

## Change a video or figure

Replace the original in `fig/` under the same name and run (needs `brew install ffmpeg webp imagemagick`):

```bash
bash scripts/build-media.sh
```

| Original in `fig/` | Used for | Made into |
| --- | --- | --- |
| `buoy teaser.mov` | Cover video | `teaser.mp4` (1920 × 1080), `teaser-mobile.mp4` (608 × 1080), `cover-poster*.webp` |
| `buoy overview.png` | Overview figure | `fig-overview-*.webp`, `fig-overview-1344.jpg` |
| `buoy overview2.png` | The PowerBuoy | `fig-views-*.webp`, `fig-views-960.jpg` |
| `inspiration.mov` | Sensor Deployment (inspiration) | `mooring-hook.mp4`, `mooring-hook-poster.webp` |
| `testtank view.mp4` | Sensor Deployment (prototype) | `tank-test.mp4`, `tank-test-poster.webp` |
| `retrieval tool inspiration.mov` | Sensor Retrieval | `pruner.mp4`, `pruner-poster.webp` |
| `collab ppl.png` | Team and Collaborators | `people/*.jpg`, `nps-crest.webp` |

Notes:

- **Cover video.** `buoy teaser.mov` has "NPS Buoy Project" written into its left third, so the script crops
  both versions from x = 980 rightward and the lettering never shows behind the page's own title. A new
  teaser without lettering can use the whole frame: change `DESK` and `MOB` in the script.
- **Shape changes.** If a new figure or clip has a different shape, update the `width` and `height` of its
  `<img>` or `<video>` in `index.html`. For the two side-by-side clips, also update
  `grid-template-columns` in `.buoy-clips.is-pair` (each column is proportional to its clip's
  width ÷ height, so both clips stay the same height).
- **Same file name.** When an image is replaced under the same file name, add or change a `?v=` after its
  file name in `index.html`; browsers may otherwise show the old one for up to 10 minutes.
- **Size.** The clips are encoded at 30 fps without sound. GitHub rejects files over 100 MB and warns
  over 50 MB: `fig/buoy teaser.mov` is 54 MB, so `.gitignore` keeps `fig/` out of the repository. Keep
  the originals on your computer; the page itself needs only `static/`.

## Fill in the links

Paper, Video and Code are each in `index.html` twice: in the bar at the top of the cover (1024px and wider)
and as a button under the names (phones and tablets). They show on the page but do nothing until they have
an address: for each, add `href="..."` to both of its `<a>` tags and delete `title="Coming soon"` from both.

## People

The names on the cover link to each person's homepage. The Team and Collaborators section at the end
shows each person's photo and name with the same link, plus their department. When an address changes,
change it everywhere it appears in `index.html`.

Photos are square JPEGs in `static/images/people/`. Juhyun Jung's and Mark Cutkosky's come from the
Swim-out-of-Sim page; Olivia Velten-Lomelin's is cut from `fig/olivia velten-lomelin.png` and the others
from `fig/collab ppl.png` (a square just inside each round photo), both by `scripts/build-media.sh`. To add
someone, save a square photo as `static/images/people/first-last.jpg` (at least 256 × 256), copy an `<li>`
in the right `buoy-people` list, and add the name to the cover if they belong there. The team list shows
five to a row on desktops and three on tablets; the collaborators list three; phones two. A short last row
is centered.

Olivia Velten-Lomelin has no homepage or department on the page yet; a comment at her entry in
`index.html` says how to add them.

## Sections

The tabs at the bottom of the cover link to the sections below by id (`#powerbuoy`, `#deployment`,
`#retrieval`, `#team`). The overview figure and paragraph (`#overview`) come before them and have no tab.
To rename a section, change both its tab and its `<h2>`; to add one, copy a
`<section class="section buoy-section">` with a new `id` and add a tab with the matching `href`.

Paragraphs marked `DRAFT` in `index.html` were written from the figures and the project summary; check
them and add detail as the project moves along.

The clips in the sections play muted and on a loop while they are on screen, and pause when scrolled
away. Visitors who ask their system for reduced motion get them paused, with controls.

## Credits

Website template adapted from [Swim-out-of-Sim](https://juhyunn0.github.io/SWIRL/),
[UMI-Underwater](https://umi-under-water.github.io/), [UMI on Legs](https://umi-on-legs.github.io/) and
[Nerfies](https://nerfies.github.io/). The mooring-hook and pole-pruner clips are third-party videos used as
design inspiration.
