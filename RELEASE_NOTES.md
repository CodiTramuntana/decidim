# Release Notes

NOTE: This is the draft for the releases notes. If you are an implementer or someone that is upgrading a Decidim installation, you need to follow
the instructions for all the patch releases in GitHub:

- <https://github.com/decidim/decidim/releases/tag/v0.30.0>
- <https://github.com/decidim/decidim/releases/tag/v0.30.1>
- <https://github.com/decidim/decidim/releases/tag/v0.30.2>
- <https://github.com/decidim/decidim/releases/tag/v0.30.3>
- <https://github.com/decidim/decidim/releases/tag/v0.30.4>
- <https://github.com/decidim/decidim/releases/tag/v0.30.5>
- <https://github.com/decidim/decidim/releases/tag/v0.30.6>
- <https://github.com/decidim/decidim/releases/tag/v0.30.7>

## 1. Upgrade notes

As usual, we recommend that you have a full backup, of the database, application code and static files.

### 1.1 Update your Gemfile

```ruby
gem "decidim", github: "decidim/decidim", branch: "release/0.30-stable"
gem "decidim-dev", github: "decidim/decidim", branch: "release/0.30-stable"
```

### 1.2. Run these commands

```console
sudo apt install libvips-tools # installs libvips42 (or libvips42t64 on Ubuntu 24.04)
bundle update decidim
bin/rails decidim:upgrade
bin/rails db:migrate
```

### 1.3. Follow the steps and commands detailed in these notes

## 2. General notes

### 2.1. [[TITLE OF THE ACTION]]

You can read more about this change on PR [#XXXX](https://github.com/decidim/decidim/pull/XXXX).

## 3. One time actions

These are one time actions that need to be done after the code is updated in the production database.

### 3.1. Replace ImageMagick with libvips for image processing

Decidim now uses libvips for image processing to mitigate [GHSA-f3w6-w445-fwh9](https://github.com/advisories/GHSA-f3w6-w445-fwh9). Install the libvips runtime on every application and worker host.

New `.ico` favicon uploads are no longer supported. Existing ICO favicons are served unchanged instead of being processed into resized variants; replace them with PNG, JPEG or WebP to restore those variants. No data migration is performed.

The `mini_magick` gem remains a dependency for third-party compatibility but is deprecated and will be removed in a future release.

Some Debian/Ubuntu libvips builds use ImageMagick's `magickload` for certain formats. Keep a restrictive ImageMagick `policy.xml`. With libvips 8.13 or newer, consider setting `VIPS_BLOCK_UNTRUSTED=1` before startup or calling `Vips.block_untrusted(true)` after requiring `vips`. Both block all untrusted operations and can disable formats; test compatibility before enabling either. They are not enabled by default.

In order to install please run the following command:

```bash
sudo apt install libvips-tools
```

This works for Ubuntu Linux, other operating systems would need to do other command/package.

You can read more about this change on PR [#15670](https://github.com/decidim/decidim/pull/15670).

### 3.2. [[TITLE OF THE ACTION]]

You can read more about this change on PR [#XXXX](https://github.com/decidim/decidim/pull/XXXX).

## 4. Scheduled tasks

Implementers need to configure these changes it in your scheduler task system in the production server. We give the examples
 with `crontab`, although alternatively you could use `whenever` gem or the scheduled jobs of your hosting provider.

### 4.1. [[TITLE OF THE TASK]]

```bash
4 0 * * * cd /home/user/decidim_application && RAILS_ENV=production bundle exec rails decidim:TASK
```

You can read more about this change on PR [\#XXXX](https://github.com/decidim/decidim/pull/XXXX).

## 5. Changes in APIs

### 5.1. [[TITLE OF THE CHANGE]]

In order to [[REASONING (e.g. improve the maintenance of the code base)]] we have changed...

If you have used code as such:

```ruby
# Explain the usage of the API as it was in the previous version
result = 1 + 1 if before
```

You need to change it to:

```ruby
# Explain the usage of the API as it is in the new version
result = 1 + 1 if after
```
