## 5 ways not to upgrade Posit Team

Use the c to make some 🎊!

Access it for yourself at: <https://leesahanders.github.io/5-ways-not-to-upgrade-posit-team/>

- Short form: <https://leesahanders.github.io/5-ways-not-to-upgrade-posit-team/short-form/>
- Long form: <https://leesahanders.github.io/5-ways-not-to-upgrade-posit-team/long-form/>

Old links (`.../#/title-slide`) redirect to the long form.

## Folders

- `long-form-presentation/`: the full version with horror stories and all the details. Frozen, don't edit.
- `short-form-presentation/`: the shorter webinar version. Work here.

Each folder is its own Quarto project: run the commands below from inside the folder you want. Both use `posit.scss` for the theme. Each has its own copy of the images and extensions.

Never commit `story-sources-internal.md`. It has internal ticket numbers, and this repo is public. The root `.gitignore` excludes it in every folder.

## Setup 

From a terminal in positron run `quarto install tinytex` and `quarto install chromium` and `quarto add emilhvitfeldt/quarto-revealjs-editable` and `quarto add ArthurData/quarto-confetti` 

Preview it: 
```
cd short-form-presentation   # or long-form-presentation
quarto render Presentation.qmd
quarto preview Presentation.qmd --no-browser --port 5503
quarto preview Presentation.qmd --no-browser --no-watch-inputs --port 5503
```

View it at `http://localhost:5503/Presentation.html` (or whatever port)

From Positron some tips for quarto: <https://quarto.org/docs/tools/positron/>

Pro tip set width: 1800 and height: 1050 so the text looks reasonably small

## Troubleshooting 

> ERROR: database is locked

See: <https://github.com/quarto-dev/quarto-cli/issues/13006> 

## Publishing

Notes for the developer:

Both decks are published to the `gh-pages` branch, each in its own folder, by `publish.sh` at the repo root:

```
./publish.sh          # render both decks and commit to the local gh-pages branch (not live yet)
./publish.sh --push   # same, then push to GitHub (live in a minute or two)
```

- The script renders each deck in a temporary copy, so neither deck folder is changed.
- It publishes only the rendered HTML, its libraries, and `img/`. No `.qmd` or story-sources files. It stops if any show up.
- The landing page is `site/index.html`.

**Don't use `quarto publish gh-pages` any more.** It replaces the whole branch with one deck, which would take the other one offline.

## Quarto Presentations Inspiration

Presentations: <https://quarto.org/docs/presentations/>

Quarto is fun: <https://quartoisfun.com/slideshows/example.html#/title-slide> 

Quarto slides template: <https://github.com/sebastiandres/quarto_slides_template> 

Beautiful reports and presentation with Quarto by Tom Mock: <https://thomasmock.quarto.pub/reports-presentations/#/title-slide> 

Magical extension for editing presentations: <https://github.com/EmilHvitfeldt/quarto-revealjs-editable> 

Make some confetti: <https://github.com/ArthurData/quarto-confetti#readme> 

Reveal themes: <https://quarto.org/docs/presentations/revealjs/themes.html> 

[Lisa's renv Presentation](https://questionable.quarto.pub/reproduceable-workflows/) ([code](https://github.com/leesahanders/demo_renv))

[David's renv presentation](https://github.com/edavidaja/you-should-use-renv)

[Katie's API talk](https://github.com/kmasiello/getting-started-apis)

[Ralf's presentation](https://github.com/rstub/neues_in_r) ([code](https://rstub.quarto.pub/neue-entwicklungen-in-r/))

[Katie's Posit conf 2025 slides](https://github.com/kmasiello/positconf2025_slidetemplate) 

[Official Posit slides](https://github.com/posit-dev/positslides) 


Long term consider moving it to scrollytelly: <https://posit.co/blog/closeread-prize-winners> 

More slide deck resources: 

- https://posit-dev.github.io/posit-slides/
- https://positpbc.atlassian.net/browse/BRAND-2801
- https://github.com/posit-dev/positthemes
- https://github.com/posit-dev/positslides
- https://positpbc.atlassian.net/wiki/spaces/MAR/pages/85983233/Posit+Brand+Assets+Style+Guide
- https://posit-dev.github.io/brand-yml/inspiration/brand-guidelines/posit/
- https://posit-dev.github.io/brand-yml/inspiration/
- https://posit-dev.github.io/brand-yml/
- https://github.com/posit-dev/positslides
- https://connect.posit.it/service-accounts-in-connect/#/title-slide
- https://github.com/leesahanders/server-hardening-for-kx/blob/main/presentation/night.scss



