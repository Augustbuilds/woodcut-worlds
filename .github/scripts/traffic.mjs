// Archives GitHub traffic stats into a data folder. GitHub only keeps 14 days of
// views and clones, so the "Archive traffic" workflow runs this every few days and
// commits the result to the `traffic-data` branch.
//
// Needs a fine-grained token in the TRAFFIC_TOKEN secret with, for this repo only:
//   Administration: Read   (traffic is an admin-only endpoint)
// Without it the script explains what to do and exits cleanly.
// SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
import { mkdir, readFile, writeFile } from 'node:fs/promises';

const out = process.argv[2] || 'traffic';
const repo = process.env.GITHUB_REPOSITORY;
const token = process.env.TRAFFIC_TOKEN;
if (!token) {
  console.log('TRAFFIC_TOKEN is not set, so traffic was not archived. See the comment at the top of this file.');
  process.exit(0);
}

const gh = async (path) => {
  const res = await fetch(`https://api.github.com/repos/${repo}${path}`, {
    headers: { authorization: `Bearer ${token}`, accept: 'application/vnd.github+json', 'x-github-api-version': '2022-11-28' },
  });
  if (!res.ok) throw new Error(`GET ${path} → ${res.status} ${await res.text()}`);
  return res.json();
};
const readJson = async (file, fallback) => { try { return JSON.parse(await readFile(file, 'utf8')); } catch { return fallback; } };

const [views, clones, referrers, paths, meta] = await Promise.all([
  gh('/traffic/views'), gh('/traffic/clones'), gh('/traffic/popular/referrers'), gh('/traffic/popular/paths'), gh(''),
]);

await mkdir(out, { recursive: true });

// Daily counts, merged by date. GitHub's latest numbers for a day are the most complete, so they win.
const daily = await readJson(`${out}/daily.json`, {});
for (const v of views.views) Object.assign((daily[v.timestamp.slice(0, 10)] ??= {}), { views: v.count, visitors: v.uniques });
for (const c of clones.clones) Object.assign((daily[c.timestamp.slice(0, 10)] ??= {}), { clones: c.count, cloners: c.uniques });
const days = Object.keys(daily).sort();
const sorted = Object.fromEntries(days.map((d) => [d, daily[d]]));
await writeFile(`${out}/daily.json`, JSON.stringify(sorted, null, 2) + '\n');

// A dated snapshot of where people come from and what they read, plus stars / forks / watchers.
const today = new Date().toISOString().slice(0, 10);
const snapshots = await readJson(`${out}/snapshots.json`, []);
const snap = {
  date: today,
  stars: meta.stargazers_count,
  forks: meta.forks_count,
  watchers: meta.subscribers_count,
  referrers: referrers.map((r) => ({ site: r.referrer, views: r.count, visitors: r.uniques })),
  pages: paths.map((p) => ({ path: p.path, views: p.count, visitors: p.uniques })),
};
await writeFile(`${out}/snapshots.json`, JSON.stringify([...snapshots.filter((s) => s.date !== today), snap], null, 2) + '\n');

// A human-readable summary.
const sum = (k) => days.reduce((n, d) => n + (sorted[d][k] || 0), 0);
const md = `# Traffic — ${repo}

Updated ${today} · tracking since ${days[0] ?? today}

| | All time (archived) |
|---|---|
| Page views | ${sum('views')} |
| Clones | ${sum('clones')} |
| Stars | ${snap.stars} |
| Forks | ${snap.forks} |
| Watchers | ${snap.watchers} |

Daily visitor and cloner counts are unique per day, so they can't be added up into one
"unique people" total; see \`daily.json\`.

## Where visitors came from (last 14 days)

| Site | Views | Visitors |
|---|---|---|
${snap.referrers.map((r) => `| ${r.site} | ${r.views} | ${r.visitors} |`).join('\n') || '| — | | |'}

## Most-read pages (last 14 days)

| Page | Views | Visitors |
|---|---|---|
${snap.pages.map((p) => `| \`${p.path}\` | ${p.views} | ${p.visitors} |`).join('\n') || '| — | | |'}
`;
await writeFile(`${out}/README.md`, md);
console.log(`Archived ${days.length} days · ${sum('views')} views · ${sum('clones')} clones · ${snap.stars} stars`);
