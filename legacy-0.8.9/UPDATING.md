# Keeping HostXify themes alongside the stock FOSSBilling updater

The admin updater (`/admin/system/update`) stays untouched and keeps pulling official FOSSBilling releases.
The themes are shipped separately.

## Why this is safe
The updater replaces core files and the stock `huraga` / `admin_default` themes. Custom theme folders
(`themes/hostxify`, `themes/admin_hostxify`) are not part of an official release, so they are left in place.

## Releasing a theme change
1. Edit the sources in `legacy-0.8.9/themes/`.
2. Commit to `main`.
3. Tag it: `git tag hostxify-v1.1.0 && git push origin hostxify-v1.1.0`.
   The *HostXify theme release* workflow builds the zip and attaches it to a GitHub release.
   (Or run it manually from the Actions tab and download the artifact.)
4. Offline alternative: `./legacy-0.8.9/build.sh` writes `legacy-0.8.9/dist/hostxify-theme-0.8.9.zip`.

## Deploying to the server
1. Back up `themes/hostxify` and `themes/admin_hostxify`.
2. Upload the folders from the zip over the existing ones.
3. Clear `data/cache` and hard-refresh the browser.
4. Roll back by re-uploading the backup, or select `huraga` / `admin_default` in Settings -> Theme.

## After every FOSSBilling update
1. Check that the client login page, dashboard, Order and an invoice still render, and that the admin dashboard loads.
2. Template and Twig-API changes between FOSSBilling versions can break the overridden templates
   (`mod_*.html.twig`, `layout_*.html.twig`). If something breaks, switch back to the stock themes first.
3. Moving to a newer FOSSBilling major version (for example the Doctrine/package-theme codebase on `main`)
   needs the theme in `src/themes/hostxify`, not `legacy-0.8.9`.
