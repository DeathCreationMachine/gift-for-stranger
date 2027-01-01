#!/bin/bash
set -euo pipefail
if [ -f app-src/gift-premium-website-better-changed.zip ]; then cd app-src; else cd "$(dirname "$0")"; fi
echo "== base gift-for-stranger-upload.zip"
rm -rf assembled /tmp/gift-base && mkdir -p assembled /tmp/gift-base
unzip -q -o gift-for-stranger-upload.zip -d /tmp/gift-base
if [ -d /tmp/gift-base/gift-for-stranger ]; then cp -R /tmp/gift-base/gift-for-stranger/. assembled/; else cp -R /tmp/gift-base/. assembled/; fi
if [ -d GiftForStranger ]; then cp -v GiftForStranger/*.swift assembled/GiftForStranger/; echo LOOSE_SWIFT_OVERLAY_APPLIED; fi
if [ -f assembled/icon-1024.png.b64 ]; then base64 --decode -i assembled/icon-1024.png.b64 -o assembled/GiftForStranger/Assets.xcassets/AppIcon.appiconset/icon-1024.png; echo ICON_B64_RESTORED; fi
apply_pkg() { echo "== $1"; unzip -l "$1" | head -100; rm -rf /tmp/gift-pkg; mkdir -p /tmp/gift-pkg; unzip -o -q "$1" -d /tmp/gift-pkg; rm -rf /tmp/gift-pkg/__MACOSX; find /tmp/gift-pkg -name .DS_Store -delete; if [ -d /tmp/gift-pkg/gift-for-stranger ]; then cp -R /tmp/gift-pkg/gift-for-stranger/. assembled/; else cp -R /tmp/gift-pkg/. assembled/; fi; echo "APPLIED $1"; }
for z in gift-premium-website-better-changed.zip gift-plus-premium-v2-changed.zip gift-milky-v6-premium-icon-changed.zip gift-envelopes-3d-hearts-v11-changed.zip gift-envelopeview-switch-exhaustive-fix-changed.zip gift-heart-designs-shop-changed.zip gift-5-glass-tabs-single-heart-changed.zip gift-stamp-same-size-fix-changed.zip gift-ruby-heart-same-size-fix-changed.zip gift-ready-made-ui-icons-changed.zip gift-red-premium-ui-changed.zip gift-subtle-circle-changed.zip gift-stamps-glass-ui-changed.zip gift-inside-stamp-icons-changed.zip gift-pixel-wax-bar-centered-changed.zip gift-centered-button-words-changed.zip gift-soft-pink-centered-changed.zip gift-pixel-stepped-strokeborder-fix-changed.zip gift-header-stamps-home-clipping-fix-changed.zip gift-two-colors-full-changed.zip gift-all-ideas-widget-changed.zip gift-sharp-premium-cute-changed.zip gift-widget-infoplist-assets-fix-changed.zip gift-baloo-font-changed.zip; do apply_pkg "$z"; done
rm -rf assembled/gift-for-stranger assembled/__MACOSX
find assembled -name .DS_Store -delete || true
echo "== assembled tree"
find assembled -type f | sort | head -300
echo "== backend files"
find assembled -path '*backend*' -type f | sort || true
for f in assembled/backend/wrangler.toml assembled/backend/package.json; do if [ -f "$f" ]; then echo "== $f"; cat "$f"; fi; done
find assembled -iname '*005*' -type f -print -exec cat {} \; || true
grep -RhoE 'com\.abdulrahman\.giftforstranger\.[A-Za-z0-9_.]+' assembled/GiftForStranger assembled/backend 2>/dev/null | sort -u || true
echo PACKAGES_OVERLAY_APPLIED
apply_pkg gift-privacyinfo-missing-fix-changed.zip

apply_pkg gift-models-key-fix-changed.zip

apply_pkg gift-watch-ad-crash-fix-changed.zip

apply_pkg gift-girly-mascot-changed.zip

apply_pkg gift-remove-mascot-changed.zip



apply_pkg gift-new-features-pro-discount-changed.zip

apply_pkg gift-three-thin-squares-monthly-only-changed.zip

apply_pkg gift-price-wording-changed.zip

apply_pkg gift-no-slash-changed.zip

apply_pkg gift-screenshot-fixes-golden-envelope-changed.zip


apply_pkg gift-mascot-no-shadow-changed.zip

apply_pkg gift-mascot-clean-edges-pixel-changed.zip


apply_pkg gift-pixel-icon-changed.zip


apply_pkg gift-pixel-pink-main-backgrounds-changed.zip


apply_pkg gift-compile-fix-collection-changed.zip

apply_pkg gift-new-bird-everywhere-changed.zip
apply_pkg gift-bow-clean-light-pink-changed.zip
apply_pkg gift-ship-checks-trial-currency-changed.zip
apply_pkg gift-for-stranger-revenuecat-changed.zip



apply_pkg gift-privacy-tracking-domains-fix-changed.zip
