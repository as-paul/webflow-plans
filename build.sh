#!/usr/bin/env bash
# Builds the Webflow embeds from the readable sources.
#   dist/webflow-head.html    → paste into Pricing page settings, "Inside <head> tag"
#   dist/webflow-footer.html  → paste into Pricing page settings, "Before </body> tag"
#   dist/webflow-giddyup-head.html → paste into Project Settings → Custom Code → Head code
# Webflow caps each slot at 50,000 characters, so the JS and CSS are minified.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist
npx -y esbuild@0.25.5 plan-checkout.js --minify --target=es2017 --log-level=warning --outfile=dist/plan-checkout.min.js
npx -y esbuild@0.25.5 plan-modals.css  --minify --log-level=warning --outfile=dist/plan-modals.min.css
{ printf '<style>'; cat dist/plan-modals.min.css; printf '</style>\n'; } > dist/webflow-head.html
{ printf '<script src="https://js.stripe.com/v3/"></script>\n<script>'; cat dist/plan-checkout.min.js; printf '</script>\n'; } > dist/webflow-footer.html
# dist/webflow-giddyup-head.html → paste into Project Settings, "Head code" (site-wide).
# That slot also holds the site's CSS (about 48,000 characters) under the same
# 50,000 cap, so the script is minified; the style rule is already compact.
sed -n '/<script>/,/<\/script>/p' giddyup-head.html | sed '1d;$d' > dist/giddyup-head.src.js
npx -y esbuild@0.25.5 dist/giddyup-head.src.js --minify --target=es2017 --log-level=warning --outfile=dist/giddyup-head.min.js
rm dist/giddyup-head.src.js
{ sed -n '/^<style>/p' giddyup-head.html; printf '<script>'; cat dist/giddyup-head.min.js; printf '</script>\n'; } > dist/webflow-giddyup-head.html
for f in dist/webflow-head.html dist/webflow-footer.html dist/webflow-giddyup-head.html; do
  printf '%-30s %6d chars\n' "$f" "$(wc -c < "$f")"
done
# dist/preview.html: the page as Webflow will run it (minified embeds inlined), for local QA.
python3 - <<'PY'
import re
s = open('Merged Plan Selection.html').read()
head = open('dist/webflow-head.html').read()
foot = open('dist/webflow-footer.html').read()
gu   = open('dist/webflow-giddyup-head.html').read()
s = s.replace('<head>', '<head>\n' + gu.strip(), 1)
s = s.replace('<link rel="stylesheet" href="plan-selection.css">', '<link rel="stylesheet" href="../plan-selection.css">')
s = s.replace('src="asi-gold-logo.png"', 'src="../asi-gold-logo.png"')
# a function, not a string: a replacement string would treat the CSS's backslash escapes as group references
s = re.sub(r'<link rel="stylesheet" href="plan-modals.css">\s*<script src="https://js.stripe.com/v3/"></script>', lambda m: head.strip(), s)
s = s.replace('<script src="plan-checkout.js"></script>', foot.strip())
open('dist/preview.html', 'w').write(s)
PY
echo "dist/preview.html written"
# dist/webflow-embed-modal1.html / -modal2.html: the modal markup for Webflow Embed
# elements (each capped at 10,000 characters, so the two modals are separate embeds).
python3 - <<'PY'
import re
s = open('Merged Plan Selection.html').read()
m1 = re.search(r'    <!-- Modal 1: Plan Selection -->\n(.*?)\n\n    <!-- Modal 2', s, re.S).group(1)
m2 = re.search(r'    <!-- Modal 2: .*?-->\n(.*?)\n\n    <script src="plan-checkout.js">', s, re.S).group(1)
for name, body in (('modal1', m1), ('modal2', m2)):
    body = '\n'.join(l[4:] if l.startswith('    ') else l for l in body.split('\n')).strip() + '\n'
    open(f'dist/webflow-embed-{name}.html', 'w').write(body)
    print(f'{"dist/webflow-embed-"+name+".html":<34} {len(body):6d} chars')
PY
