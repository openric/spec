---
layout: default
title: OpenRiC - Privacy
description: What openric.org counts, what it keeps, and who else sees your visit.
permalink: /privacy.html
---

# Privacy

openric.org is a static site. It sets no cookies, shows no advertising and runs no analytics service. Four things touch a visitor's data, and this page says what each one does.

## Counting pages

To see which pages and examples are read, each page sends one small message to the OpenRiC reference service (`ric.theahg.co.za`) after it has been on screen for five seconds. The message holds the event (a page view, a search on the help pages, or starting or finishing the "find your profile" guide) and a label: the page's address, the words searched for, or the guide's scenario. Nothing else is sent.

The service adds one to a daily count for that event and label, and keeps only the count. It does not store your address or your browser. So that a reload is not counted as a second reader, it keeps a keyed hash of your address, browser and the page for 30 minutes, in memory, and then forgets it. Messages from crawlers, test browsers and scripts, and from pages that are not openric.org, are not counted.

A help search is sent when you stop typing for a moment, in lower case, so do not search for anything personal.

## Asking a question

The [Ask a question](/ask/) form sends your question, the page you asked from and, only if you give one, your email address to the reference service. The service emails it to the maintainers and keeps a copy so that nothing is lost. Your email address is used only to answer you. To have your question deleted, write to the address below.

The WhatsApp link opens a chat that you start in WhatsApp; WhatsApp's own terms apply.

## Hosting and fonts

The site is served by GitHub Pages, which records visitors' addresses in its own logs (see GitHub's privacy statement). The typefaces come from Google Fonts, so your browser asks Google's servers for them. Some pages load programs from public code libraries (jsDelivr, unpkg, cdnjs); each is pinned to one version and checked before it runs.

## Contact

Questions about this page, or a request to delete what you sent us: johan@theahg.co.za, with "OpenRiC privacy" in the subject.

*Last reviewed 5 December 2026.*
