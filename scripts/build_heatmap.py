"""Rebuild the public grid snapshot from the original LA exports."""
import csv
import json
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parents[1]
data = root / 'data'
years = range(2020, 2025)
snapshot = {}
for agency in ('LAPD', 'LASD'):
    city = agency == 'LAPD'
    files = [data/'lapd_2020_2024.csv'] if city else [data/f'lasd_{y}.csv' for y in years]
    seen = set()
    counts = {str(y): Counter() for y in years}
    totals = Counter()
    for path in files:
        with path.open(encoding='utf-8-sig', newline='') as f:
            reader = csv.reader(f)
            next(reader)
            for row in reader:
                year = row[2][:4] if city else row[1][6:10]
                key = row[0] if city else row[10].strip() or row[0]
                if year not in counts or not key or key in seen:
                    continue
                seen.add(key)
                totals[year] += 1
                try:
                    lat, lon = map(float, (row[-2], row[-1]) if city else (row[17], row[16]))
                except ValueError:
                    continue
                if 32.7 <= lat < 34.9 and -119 <= lon < -117.6:
                    # 0.02 degrees per cell, row-major with a stride of 100.
                    counts[year][int((lat-32)*50)*100 + int((lon+119)*50)] += 1
    snapshot[agency] = {y: [totals[y], dict(c)] for y,c in counts.items()}
    print(agency, len(seen), 'mapped', sum(sum(c.values()) for c in counts.values()), totals)

html = root/'crime_demo/web/index.html'
start = '<script type="application/json" id="la-grid">'
page = html.read_text(encoding='utf-8')
if start not in page:
    page = page.replace('</body>', start+'</script>\n</body>')
before, after = page.split(start)
html.write_text(before + start + json.dumps(snapshot,separators=(',', ':')) +
                after[after.index('</script>'):], encoding='utf-8')
