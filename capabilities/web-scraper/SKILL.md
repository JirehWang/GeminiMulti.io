---
name: web-scraper
description: Multi-tier web scraping and page extraction tool installed on D:\py\web_scraper_combo (Scrapling -> Crawl4AI -> browser subagent -> optional Apify). Use when you need to fetch live web pages, extract clean Markdown/text, monitor page changes via SQLite content_hash, or scrape JS-rendered sites.
---

# Multi-Tier Web Scraper (`D:\py\web_scraper_combo`)

Use this local Python tool to fetch and extract web pages into a unified `ScrapeResult` contract (`url`, `source_engine`, `fetched_at`, `status_code`, `title`, `markdown`, `content_hash`, `structured`, `error`) with SQLite change detection.

## Runtime Location (D: Drive)

- **Python**: `D:\py\web_scraper_combo\.venv\Scripts\python.exe`
- **Project**: `D:\py\web_scraper_combo`
- **Playwright Browsers**: `D:\py\web_scraper_combo\.pw-browsers` (auto-configured via `scraper_combo.engines.__init__`)

## Tiered Workflow

1. **Tier 1 & 2 — Auto Route (`scrapling` -> `crawl4ai`)**:
   ```powershell
   Push-Location "D:\py\web_scraper_combo"
   .\.venv\Scripts\python.exe -m scraper_combo.cli fetch "<url>" --db data/scrape.db --json
   Pop-Location
   ```
   - `auto` tries lightweight `scrapling` HTTP/TLS-impersonation first, and automatically escalates to `crawl4ai` (headless Chromium + clean Markdown) if blocked or too short (`< 80` chars).
   - Force a specific engine with `--engine scrapling`, `--engine crawl4ai`, or `--engine scrapling-stealth`.
2. **Tier 3 — Authenticated / Intranet Pages**:
   - If the target requires interactive login, SSO/2FA, or is an internal corporate app, delegate to the built-in `browser` subagent instead of automating credentials in scripts.
3. **Tier 4 — Optional Apify Cloud Fallback**:
   - Only for public high-anti-bot platforms (e.g., Google Maps, social platforms) when `APIFY_TOKEN` is configured via `scraper_combo.engines.apify_engine.fetch_with_apify`.
   - **Security boundary**: Never send internal corporate URLs, credentials, or sensitive query parameters to Apify cloud.

## Rules

- Always check `ok` and `error` in the JSON output; never fabricate scraped content if a site returns HTTP 202/403/bot-protection or binary PDF.
- When the target URL is a PDF document rather than an HTML page, download and parse it with PDF tools instead of expecting HTML Markdown output.
