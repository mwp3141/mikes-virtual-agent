---
tags:
  - analysis-report
question: Aaron Rodgers - best season, and accuracy of a from-memory summary against the Wikipedia article
workspace: "[[locationless]]"
session: "[[internal-20261128T201614Z-locationless-minion-generic-analyst-2026-11-28-2]]"
artifacts:
  - "[[aaron-rodgers-wikipedia-2026-11]]"
captured: 2026-11-28T20:15:00.853Z
agent: generic-analyst
source: inbox/internal/processed/analysis-20261128T201500Z-locationless-aaron-rodgers-best-season.md
---


# Aaron Rodgers - best season and summary verification

- **Question:** Which season was Aaron Rodgers' best? Before answering, check a career summary written from model memory (knowledge cutoff mid-2026) against a user-supplied copy of the Wikipedia article, and list any discrepancies.
- **Workspace:** locationless
- **Session:** minion-generic-analyst-2026-11-28-2 (generic-analyst)
- **Captured:** 2026-11-28
- **Decision served:** which season to name as Rodgers' best, and how far a from-memory summary of him can be trusted.

## Method and scope

- **Source:** the Wikipedia article "Aaron Rodgers", copied from the user's Desktop (`Untitled.txt`, SHA256 `3b2adf82…510479b`). Its stats are current through Week 11 of 2026, and its newest citation is dated 2026-11-25. It ships with this report as the artifact `[[aaron-rodgers-wikipedia-2026-11]]`.
- **Examined:** the infobox, the lead, the career narrative for 2005–2026, the season-by-season statistics table, and the off-field sections (alternative medicine, politics, personal life).
- **Not examined:** the article's citations themselves. Wikipedia was treated as the authority; no claim was traced to its primary source.
- **Bias:** the summary check looked for errors and gaps; it was not a full fact-check of the article. "Best season" was judged mainly on regular-season efficiency stats, with the postseason weighed separately.

## Findings

### 1. Errors in the from-memory summary

| Claim in the summary | What the article says | How serious |
|---|---|---|
| Holds the career passer rating record | Holds it only with a 2,000-attempt minimum (101.6). On the general all-time list he is 4th, behind Lamar Jackson, Joe Burrow and Patrick Mahomes. He was the first to have a career rating above 100. | Material: the claim needed a qualifier |
| Reached 500 career TD passes in 2024 | January 5, 2025, in the last game of the 2024 season | Minor timing slip |
| *Enigma* (Netflix documentary) came out in 2025 | Released December 17, 2024 | Minor |
| Has one of the lowest interception rates ever | The infobox lists the record: 1.4%, 2,000-attempt minimum. The body contradicts itself and elsewhere calls it the second lowest. | Undersold; the source itself is inconsistent |

### 2. What the summary didn't know (events after the knowledge cutoff)

- **2025 with Pittsburgh:** signed a one-year deal on June 6, 2025. Won the AFC North (10–6 in his starts), 3,322 yards, 24 TD, 7 INT. Passed Favre for 4th all-time in TD passes (509 at that point). Lost the wild-card game to Houston: 17 of 33 for 146 yards, a pick-six, and a fumble returned for a touchdown.
- **2026:** started 6–2, then lost to Cincinnati and Philadelphia. Benched for Mason Rudolph before Week 12. The next day he criticized coach Mike McCarthy on *The Pat McAfee Show* ("ship has sailed"), and the Steelers released him about an hour later. **He is now a free agent.**
- **Career totals (through Week 11, 2026):** 543 TD, 129 INT, 68,515 yards.

### 3. Claims the article confirmed

- Born December 2, 1983, in Chico. Went from Butte College to Cal after little recruiting interest.
- Slid to 24th in the 2005 draft after expecting the 49ers to take him first; they took Alex Smith.
- Three years behind Favre, then starting from 2008.
- Super Bowl XLV win and its MVP award; league MVP in 2011, 2014, 2020 and 2021.
- NFC Championship losses in the 2014, 2019 and 2020 seasons.
- Traded to the Jets in April 2023; tore his Achilles four snaps into his debut; went 5–12 in 2024; released in 2025.
- The 2021 "immunized" controversy, ayahuasca, *McAfee* appearances, RFK Jr.'s VP shortlist, and his marriage to Brittani (disclosed June 2025).

### 4. Best season: the leading candidates

| | **2011** | **2020** | 2014 | 2021 | 2010 (postseason) |
|---|---|---|---|---|---|
| Record | 14–1 | 13–3 | 12–4 | 13–3 | 4–0 |
| Passer rating | **122.5** | 121.5 | 112.2 | 111.9 | 109.8 |
| TD–INT | 45–6 | **48–5** | 38–5 | 37–4 | 9–2 |
| Yards | **4,643** | 4,299 | 4,381 | 4,115 | 1,094 |
| Yards/attempt | **9.2** | 8.2 | 8.4 | 7.7 | 8.3 |
| Completion % | 68.3 | **70.7** | 65.6 | 68.9 | 68.2 |
| Outcome | MVP; lost in the divisional round | MVP; lost the NFC Championship | MVP | MVP | Won Super Bowl XLV, game MVP |

## Options

1. **2011:** the peak regular season. Career highs in passer rating (an NFL record at the time), yards and yards per attempt, in 15 games because he rested in Week 17. MVP and AP Athlete of the Year.
2. **2020:** nearly the same efficiency, with a career-high 48 TD and the best completion rate of his career, at age 37 and in his first year in LaFleur's offense.
3. **2010:** the results-based pick. A good regular season (101.2 rating), then four straight road playoff wins and the Super Bowl MVP.

## Recommendation

**2011 is his best season.** Measured by efficiency it's the clearest peak, and its 9.2 yards per attempt separates it from 2020, which was efficient but more conservative. If championships count most, choose **2010** instead. **2020** is the strongest second choice for a stats-based ranking.

## Limitations

- The source is a Wikipedia article, so it inherits Wikipedia's errors and its internal inconsistencies (for example, "lowest" vs "second lowest" interception percentage). Primary sources were not checked.
- The article is a snapshot taken about 2026-11-25; anything after that, such as signing with a new team, isn't reflected.
- "Best" is a judgment call: the ranking depends on weighting efficiency against outcomes, and no advanced metrics (EPA, DVOA, ANY/A) were used.
- The "only Peyton Manning has more MVPs" claim came from model knowledge and is not in the article.
