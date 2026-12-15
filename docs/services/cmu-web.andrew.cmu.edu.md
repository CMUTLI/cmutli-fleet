# cmu-web.andrew.cmu.edu

This document describes the production endpoint for the CMU Web home page as
configured by `cmutli-fleet`. The
[site's repository](https://github.com/cmu-web/cmu-web.github.io) covers its
pages, development and publishing.

## Background

The site is a static Jekyll site on GitHub Pages, at
`https://cmu-web.github.io/`. Its repository rebuilds it on every push and
every hour, from the CMU Web projects' own repositories. The service
configuration is in `profiles/cmu-web.andrew.cmu.edu.nix` and applied to
`www-01.tli.cmu.edu`, which `cmu-web.andrew.cmu.edu` points to.

## Runtime

Nginx proxies every request to GitHub Pages, so changes to the site reach this
service without a deploy. It needs outbound HTTPS to GitHub Pages' four fixed
addresses, listed in the profile, and checks the server's certificate. While GitHub Pages is down, so is this
service.

## Storage

The service has no persistent data.

## Secrets

The service has no secrets.

## Routing

Nginx terminates TLS with a certificate from ACME and redirects HTTP to HTTPS.
It sends GitHub Pages the name `cmu-web.github.io`, and rewrites that server's
redirects to this host. The root of `themes.andrew.cmu.edu` redirects here.

Leave the custom domain empty in the repository's Pages settings: with one set,
GitHub Pages redirects `cmu-web.github.io` to it, which would loop.

## Operations

To change the site, push to its repository. To roll back, revert the commit
there.
