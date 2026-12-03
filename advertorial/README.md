# GiddyUp advertorial

Source of the advertorial page GiddyUp delivered on 3 Dec 2026 ("7 Reasons Why This
New 'Attorney In Your Pocket' App Is Changing How Americans Handle Police Encounters"),
kept here so changes are reviewable and the Webflow build is repeatable.

`src/` is GiddyUp's page with these changes from the delivery:
- images converted to WebP and resized (9.3 MB → 1.2 MB); unreferenced images and the
  IDE files dropped; the `.woff` font files dropped (every browser takes `.woff2`)
- the accordion icons the stylesheet pulled from another GiddyUp client's site
  (golegacywill.com) are local files, `images/acdn-open.webp` and `acdn-close.webp`
- the 16 call-to-action links go to `/plans` instead of `#`, and a small script at the
  end of the body carries the page's query string (oid, affid, sub1..) across

Open `src/index.html?affid=1134&oid=1234` locally to preview.
