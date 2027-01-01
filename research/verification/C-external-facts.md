# Verification C: external facts against a second source

Verified against: Plasma 6.8.4 · Checked: 2027-01-01

Scope: items 1 to 7 of the external-facts check. "Queried" means the value was read today from a package index, image manifest, wiki source or forum post with the command shown; "assumed" means it was not. frame.work itself was not contacted (it refuses automated clients); Framework's own words come from community.frame.work raw posts, knowledgebase.frame.work and KDE's announcement pages. Downloads are under `/tmp/claude-0/s/451550809136/scratchpad/dl/verify-ext/` (untrusted, never executed).

> Status: in progress. An item without a verdict row has not been checked yet.

## Verdicts

| id | claim | verdict | evidence |
|---|---|---|---|
| 1a | Plasma 6.6 is a long-term-support release, supported until about February 2029 | CONFIRMED | Schedule wiki "Long-term support releases" section; kde.org 6.6.7 announcement calls 6.6 the "Long-Term Support (LTS) series"; last scheduled release 6.6.11 on 2029-02-17 |
| 1b | End of the 6.7 and 6.8 bug-fix series; 6.9 dates (Beta 1 2027-01-19, 6.9.0 2027-02-23) | CONFIRMED | Same wiki source: 6.7.7 on 2027-01-19 is the last 6.7; 6.8.5 on 2027-01-05 and 6.8.6 on 2027-03-16 (last 6.8); 6.9.0 on 2027-02-23, last 6.9.6 on 2027-07-13 |
| 1c | "Plasma ships three feature releases a year (February, June, October)" | CONFIRMED | Wiki "Cadence": "four month intervals, so usually three releases per year"; 6.6.0 2026-02-17, 6.7.0 2026-06-16, 6.8.0 2026-10-14 |
| 1d | Plasma 6.8 pairs with Frameworks 6.33 and Qt 6.12 (context line) | PARTLY | Wiki dependency table gives the build minimums: 6.8 needs Qt 6.11 and Frameworks 6.30; Qt 6.12 and Frameworks 6.34 are the minimums of 6.9. What distributions ship next to 6.8.4 is in the matrix (item 2) |

## 1. Plasma schedule

Sources: `curl "https://community.kde.org/index.php?title=Schedules/Plasma_6&action=raw"` (35,914 bytes; last edited 2026-12-23, previous edit 2026-12-01 "Moved 6.8.4 to History") and `https://kde.org/announcements/plasma/6/6.6.7/`, `.../6.8.4/`, `.../6.6.0/`, `.../6.8.0/` (all HTTP 200; `6.8.5` and `6.6.8` are 404, so neither is out).

- Wiki, "Long-term support releases", verbatim: "Plasma 6.6 is the current LTS release, supported until approximately February 2029. This LTS product is a commercial partnership between KDE Patrons Kubuntu Focus and Techpaladin Software [...] though anyone in the KDE community should feel free to contribute, participate in building it or shipping it."
- kde.org, 6.6.7 announcement (Friday, 16 October 2026), verbatim: "KDE today announces the release of Plasma 6.6.7: the first bugfix release in the Plasma 6.6 Long-Term Support (LTS) series, which will still receive bugfixes and backports for a period of 3 years." The two sources disagree slightly on the length: the schedule's last entry is 2029-02-17 (three years after 6.6.0, two years and four months after 6.6.7). Plan on February 2029.
- Wiki, "Cadence": "New releases are planned to occur regularly at four month intervals, so usually three releases per year."

| Series | First release | Releases already out | Still scheduled | End of series |
|---|---|---|---|---|
| 6.6 (LTS) | 6.6.0 2026-02-17 | 6.6.1 to 6.6.6 (last 2026-07-07), 6.6.7 2026-10-16 (first LTS-phase release) | 6.6.8 2027-02-16, 6.6.9 2027-10-12, 6.6.10 2028-10-31, 6.6.11 2029-02-17 ("Final LTS release") | 2029-02-17 |
| 6.7 | 6.7.0 2026-06-16 | 6.7.1 to 6.7.6 (6.7.6 2026-11-03) | 6.7.7 2027-01-19 ("Last scheduled release of Plasma 6.7", an extra seventh release) | 2027-01-19 |
| 6.8 | 6.8.0 2026-10-14 (moved from 2026-10-06) | 6.8.1 2026-10-20, 6.8.2 2026-10-27, 6.8.3 2026-11-10, 6.8.4 2026-12-01 | 6.8.5 2027-01-05, 6.8.6 2027-03-16 ("Last scheduled release of Plasma 6.8") | 2027-03-16 |
| 6.9 | soft freeze 2027-01-05, Beta 1 (6.8.90) 2027-01-19, Beta 2 2027-02-02, tarballs 2027-02-18, 6.9.0 2027-02-23 | none | 6.9.1 2027-03-02, 6.9.2 2027-03-09, 6.9.3 2027-03-23, 6.9.4 2027-04-13, 6.9.5 2027-05-18, 6.9.6 2027-07-13 (last) | 2027-07-13 |

Versioned dependencies (wiki table "Versioned dependencies for Plasma 6 feature releases"; these are build minimums): 6.6 = Qt 6.10 + Frameworks 6.22; 6.7 = Qt 6.10 + Frameworks 6.26; 6.8 = Qt 6.11 + Frameworks 6.30; 6.9 = Qt 6.12 + Frameworks 6.34.

Consequences: after 2027-03-16 the only maintained series are 6.9 and the 6.6 LTS, so a "6.6 minimum" means "LTS plus current", and 6.7 and 6.8 become unmaintained upstream within eleven weeks of today. The 6.6 LTS is built against Frameworks 6.22 and Qt 6.10 at the minimum, so nothing Bezel relies on may need a Frameworks API newer than 6.22.

## Corrections to the research files


## New findings that change the design


## Still open

