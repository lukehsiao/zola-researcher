# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- A `standalone.html` template for standalone pages, rendering a title, description subtitle, optional table of contents, and body without a post byline, `BlogPosting` microdata, or a webring block. Both `page.html` and `standalone.html` share one three-level table-of-contents partial (`templates/partials/toc.html`) carrying `data-pagefind-ignore`.
- A `Justfile` with `update-katex` and `update-justif` recipes to refresh the theme's vendored static assets.
- Optional [Pagefind](https://pagefind.app/) site search, behind `search_enable`. A magnifier button in the navbar, `Ctrl`/`Cmd`+`K`, or `/` opens Pagefind's `<pagefind-modal>` over the blurred page, themed with the Flexoki palette through its `--pf-*` properties. The component bundle is fetched on the first search, so a visitor who never searches pays nothing for it. Search needs a `pagefind --site public` run after `zola build`, which also means a build command change on hosts that build for you; see the README.
- A `main_attrs` block in `index.html`, which `section.html` and `404.html` override to keep themselves out of the search index.
- `$blue-2`, the accent pair inverted: Flexoki's 400 step on paper and its 600 step on black. The search icon uses it so it does not read as the loudest thing in the navbar.
- A light palette. Every color is a `light-dark()` pair of Flexoki's light and dark values, so the theme follows the system color scheme with no toggle or JavaScript. Browsers without `light-dark()` support (before Chrome 123, Firefox 120, and Safari 17.5) fall back to their default colors.
- A `youtube` class on the YouTube component's player wrapper, so styles can target the player without matching its inline styles.

### Changed
- `main.css`, `custom_css` stylesheets, and `search.js` are linked with `cachebust=true`, so their URLs carry a hash of their contents and change whenever the files do. A deploy can no longer pair new markup with a stylesheet a browser or CDN cached from the previous one.
- `<meta name="color-scheme">` declares `light dark`, and `theme-color` is set per scheme.
- The example configuration highlights code with `light_theme` and `dark_theme` (Catppuccin Latte and Mocha) so code blocks follow the scheme.
- Printed pages leave out the table of contents, embedded YouTube players, and the `.webring` section with its attribution. A video's caption still prints.
- In print, code blocks wrap long lines and break tokens that have no break point, so nothing is clipped at the right edge. Each code block gets a thin border in place of its background. In blocks with line numbers, wrapped lines hang by the width of the line-number gutter, so they align with the code. Table cells break long tokens, so wide tables wrap inside the column.
- Printed body text is `1rem` instead of `12pt`, so it matches the size justif sets lines at for any root font size. At the default root size it is still 12pt.
- Printed headings stay on the same page as the content after them. Paragraphs may now split across pages, so a long paragraph no longer drags its heading's content to the next page and strands the heading. Figures, tables, and highlighted code blocks under 40 lines move to the next page instead of splitting across two. Longer or unhighlighted code blocks break between lines where they fall, so they do not leave a mostly empty page behind them.
- Printed images shrink to fit the column. Before, only images inside a figure had a width cap, so a wide image anywhere else would run past the right margin.

### Fixed
- `404.html` clears the `open_graph` and `twitter` blocks, so error pages no longer emit social metadata pointing at the site root.
- Printing a post from Firefox or another Gecko browser no longer leaves a wide gap after the published and updated dates in the metadata line. The print reset styled `::first-letter`, which made Gecko widen each item that holds a `<time>`. The reset no longer targets `::first-letter` or `::first-line`.
- Justified prose no longer clips at the right edge when printed from a wide Chrome, Brave, or Edge window. With `justif_enable`, the content column prints at a fixed 6.25in measure, which fits US Letter and A4 inside the 1in page margins. While the print dialog is open, the page resizes to that measure and justif re-justifies for it; closing the dialog restores the screen layout.
- Printed code blocks no longer jump whole to the next page and leave a large gap, or a fully blank page in Chromium. A code block that is taller than a page no longer has a line cut in half at the page edge. The print styles now lay out the `<code>` inside a `<pre>` as a block, so it breaks between lines.
- Printed links have black underlines. They kept the pale screen underline color, which nearly vanished on paper.

## [0.3.0]

This is a breaking change to adopt Zola 0.23.0.

### Added
- Support [`justif`](https://github.com/lyallcooper/justif) justification.

### Changed
- **Breaking:** the theme now requires Zola 0.23. That release removed shortcodes and moved to Tera 2, and neither change is backwards compatible.
- Shortcodes are now Tera components, defined together in `templates/components.html`. Call sites change from `{% figure(src="x") %}...{% end %}` to `{% <figure src="x"> %}...{% </figure> %}`, and non-string arguments are braced, as in `block={true}`.
- Post and feed timestamps are formatted with an explicit `%Y-%m-%dT%H:%M:%S%:z`. Tera 2 rejects the `%+` shorthand.
- The example site configuration is now `zola.toml`, the name Zola 0.23 prefers.

### Removed
- The `get_url` shortcode. Zola 0.23 templates page content, so `{{ get_url(path="...") }}` works in Markdown without it.
- The `keywords` block override in `404.html`, which no parent template defined. Tera 2 rejects overriding an undefined block.

## [0.2.0]

A big polish pass on the theme.
It is now "usable" in a real sense.

### Added
- Bundle the Atkinson Hyperlegible Next variable font (SIL OFL 1.1) so the theme renders as designed without files from a parent site.
- `custom_css` config option and `extra_head` template block for site-level customization.
- `--font-body` and `--font-mono` CSS custom properties so sites can override fonts without forking the theme's sass.
- Themed 404 page.
- Generic `favicon.svg` and a matching 32x32 `favicon.ico`.
- Demo content now exercises the `aside` shortcode and the `authors` front matter.
- `config.extra.og_image` renders `og:image` on every page for link-preview cards.
- `og:site_name`, and `article:published_time`/`article:modified_time` on posts.
- `<meta name="color-scheme" content="dark">` so form controls and scrollbars match the dark palette before CSS loads.
- `ogtype` and `og_extra` template blocks so page templates can set the Open Graph type and inject type-specific tags.

### Changed
- `<meta charset="utf-8">` is now the first element in the head, replacing the `http-equiv` content-type declaration.
- The feed `<link>` title is the site title rather than the current page's title, which is stable across pages.
- `og:type` is `website` by default and `article` on posts, instead of `article` everywhere.
- Renamed the `fb_open_graph` block to `open_graph`; Open Graph is not Facebook-specific.
- Code blocks use a system monospace stack. Berkeley Mono is a commercial font and cannot be redistributed with the theme.
- The default footer is now generic instead of one person's licensing notice.
- Demo images are local placeholders instead of hotlinks to placekitten (dead), imgur, and Wikimedia.
- Demo social icons are inline Tabler SVGs instead of Font Awesome classes that rendered as nothing with `fontawesome = false`.

### Fixed
- Paginated section pages canonicalize to themselves instead of all pointing at page one.
- Microdata `itemtype` uses `https://schema.org`, and the post list no longer carries an `itemprop` with no enclosing `itemscope`.
- The head no longer references `apple-touch-icon.png` and `manifest.json`, which the theme does not ship.
- The feed link renders again: `config.generate_feed` was renamed `generate_feeds` in Zola 0.19.
- Open Graph meta tags use `property=` instead of `name=`.
- Unbalanced `<span>` in the post header when a page has no `updated` date.
- The `aside` shortcode picks the right icon for capitalized types like `type="Note"`.
- The `figure` shortcode no longer errors when `link`, `alt`, or `bg` is omitted, and captions render markdown.

### Removed
- Obsolete `X-UA-Compatible`, `keywords`, and `twitter:url` meta tags. Search engines ignore keywords, `twitter:url` is not a card property, and the IE compatibility flag is dead.
- Unused `lazysizes.min.js`. Nothing in the theme used lazy loading.

## [0.1.0] - 2020-04-28

Initial release of the zola-researcher theme.

[lh]: https://github.com/lukehsiao
[Unreleased]: https://github.com/lukehsiao/zola-researcher/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/lukehsiao/zola-researcher/releases/tag/v0.1.0
