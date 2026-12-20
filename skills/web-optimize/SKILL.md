---
name: web-optimize
description: Full SEO pass for a website project - technical SEO, meta and social tags, JSON-LD structured data, sitemap and robots.txt, Google Search Console and Bing Webmaster Tools setup, IndexNow, and a squirrelscan audit before and after. Use when the user runs /web-optimize or asks for full SEO optimization of a site.
disable-model-invocation: true
---

# Web optimize

Make a site easy to find and correct for search engines, then prove it with
an audit. Work in the project folder. Follow `AGENTS.md`: this is big work,
so show the plan and wait for an OK before you change files.

## Rules

- Do not change visible text, prices or design without asking. SEO fixes go
  into tags, structure and build files.
- Structured data must match what the page shows. Never add reviews,
  ratings, prices or events that are not on the page.
- No keyword stuffing, no hidden text, no doorway pages.
- Never deploy, push, submit to a search engine or send an IndexNow request
  without asking first.
- The user signs in to Google, Bing and squirrelscan, and changes DNS. Tell
  them the exact steps and wait. Verification codes are public by design and
  can go into the code. API keys and passwords never go into the code or the
  chat.
- Before you say it works, check it: build, open the pages with
  `playwright-cli`, and read the real HTML.

## 1. Learn the site

1. Run `git status`. Stop if there are changes that are not committed, and
   ask what to do with them.
2. Find the framework and how pages render: Next.js, TanStack Start or
   Router, Vite with React, Astro, plain HTML. Find the router and the list
   of routes. Find the host (Cloudflare, Vercel, other) from the config.
3. Ask the user for what the code does not say:
   - The live address, with or without `www`. This is the canonical domain.
   - Who the site is for: a person, a company, a local shop, a shop with
     products, a blog.
   - The languages.
   - Pages that must not be in search: admin, drafts, thank-you pages.

## 2. Audit before

Use the `audit-website` skill. Audit the live site with
`squirrel audit URL --level quick --format llm`. Follow that skill about
cost: offer `--offline` first, and get a yes before an audit that uses
credits. If `squirrel` is missing, tell the user to install it from
https://squirrelscan.com/download and stop this step, or ask if they want to
go on without it.

Save the score and the main problems. This is the "before".

## 3. Plan

Write a short plan: what you found, what you will change, file by file, and
what the user must do by hand. Wait for an OK.

## 4. Technical SEO

For each route that is indexed:

- A unique `<title>` (about 50 to 60 characters) and meta description
  (about 120 to 160).
- `<link rel="canonical">` with the absolute live address.
- `<html lang>`, `<meta name="viewport">`, one `<h1>`, headings in order.
- Open Graph and Twitter tags: title, description, `og:url`, `og:type`, and
  an image of 1200 x 630 with an absolute address.
- Favicon, `apple-touch-icon`, and a web manifest if the site has none.
- `alt` on images that carry content. `width` and `height` on images.
- Pages from step 1 that must not be in search get
  `<meta name="robots" content="noindex">`. The 404 page returns status 404.
- One address per page: redirect `http` to `https`, the other host to the
  canonical host, and pick one form for the trailing slash.

**A React app that renders only in the browser** sends empty HTML first.
Crawlers that do not run JavaScript see nothing, and link previews show no
title. Check the HTML with `curl -s URL`. If the tags are missing there,
tell the user and propose server rendering or prerendering for the public
pages. Do not start that change without an OK.

Put the tags where the framework expects them: `metadata` or
`generateMetadata` in Next.js, `head()` on routes in TanStack, `<title>` and
`<meta>` in components with React 19, the page head in Astro. Search the
code first and follow the pattern that it already uses.

## 5. JSON-LD

Add `<script type="application/ld+json">` from data in the code, not by hand
on each page. Use only the types that fit:

| Site | Types |
| --- | --- |
| Every site | `WebSite` on the home page. `BreadcrumbList` on deeper pages |
| Company | `Organization` with `logo`, `url` and `sameAs` for the real profiles |
| Person, CV | `Person` with `jobTitle`, `url` and `sameAs` |
| Local shop | `LocalBusiness` or a subtype, with address, phone and opening hours that are on the page |
| Blog | `Article` or `BlogPosting` with the author and the real dates |
| Shop | `Product` with `Offer`, only with prices that are on the page |

Use one `@id` for each thing, and refer to it from the other blocks. Ask the
user to check a few pages in Google's Rich Results Test and on
validator.schema.org, or check them yourself if you can reach the live
pages.

## 6. Sitemap and robots.txt

- Make the build create `sitemap.xml` from the routes. Do not write it by
  hand. Use what the framework has, for example `app/sitemap.ts` in Next.js,
  or a small script that runs after the build.
- Only absolute canonical addresses of pages that return 200 and are
  indexed. Use `lastmod` only with a real change date, not the build time.
- More than 50,000 addresses or 50 MB: split it and add a sitemap index.
- More than one language: add `hreflang` links, in the page or in the
  sitemap, and each page lists itself too.
- `robots.txt` at the root: allow crawling, do not block CSS or JavaScript,
  and add `Sitemap: https://DOMAIN/sitemap.xml`. A test or preview address
  of the site gets `noindex` or a login, not only a `robots.txt` block.

## 7. Google Search Console

Tell the user the steps and wait for each one:

1. Open https://search.google.com/search-console and add the site.
2. Best: a **Domain** property, verified with a DNS TXT record at the domain
   host. It covers `www`, the other subdomains, and `http` and `https`.
   Otherwise: a **URL prefix** property with the HTML tag method. Then ask
   for the `google-site-verification` code and add the meta tag to the home
   page.
3. After the deploy, submit `sitemap.xml` under **Sitemaps**, and use **URL
   inspection** on the home page and one deeper page.

Google does not take sitemap pings any more. Do not use the old ping
address.

## 8. Bing Webmaster Tools

1. Open https://www.bing.com/webmasters. The fast way is **Import from
   Google Search Console**: it brings the verified site and its sitemaps.
   Otherwise verify with the `msvalidate.01` meta tag, a DNS record, or the
   XML file.
2. Check that the sitemap is listed under **Sitemaps**.
3. Ask if the user wants IndexNow. It tells Bing and the other engines that
   use it about a changed page right away. Google does not use it.
   - Make a key: 8 to 128 characters, letters, digits and `-`. Put it in
     `public/KEY.txt`, and the file holds only the key.
   - After a deploy, and only after a yes, send the changed addresses:

     ```sh
     curl -sS -X POST https://api.indexnow.org/IndexNow \
       -H 'Content-Type: application/json; charset=utf-8' \
       -d '{"host":"DOMAIN","key":"KEY","keyLocation":"https://DOMAIN/KEY.txt","urlList":["https://DOMAIN/"]}'
     ```

     A 200 or 202 answer means it was accepted.

## 9. Check and report

1. Build the site. Open the main pages with `playwright-cli` and check the
   title, the canonical address, the JSON-LD and the console.
2. Check `/sitemap.xml`, `/robots.txt`, the IndexNow key file, and that a
   missing page returns 404.
3. After the deploy, audit again with the same command as in step 2, and
   compare the scores. Before the deploy, audit the local build or say that
   the "after" audit is still to do.
4. Report:
   - The score before and after, and the main fixes.
   - What you could not check.
   - What the user must still do: DNS, Search Console, Bing, the deploy.
   - That results in search take days or weeks. Search Console shows
     the progress.
