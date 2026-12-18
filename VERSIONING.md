# Versioning and Release Policy

This report is a methodology that licensees, auditors and researchers rely on to produce and check reported numbers. Every published version therefore stays available, unchanged, at its own permanent address, and every change between versions is recorded, with the combined effect of each release on results.

## Version Identifiers

Versions are named `CLEER-Text-MMYY` after the month of release, for example `CLEER-Text-0926` and `CLEER-Text-1226`. The companion Closed AI Emissions Calculation (CAIEC) and Closed AI Water Calculation (CAIWC) follow the same versioning policy, on their own calendars (see Release Order). Each version has

- a git tag and GitHub Release with the same name, with the distributed PDF attached
- a DOI minted by Zenodo from that release (the Zenodo concept DOI always resolves to the latest version)
- a permanent URL, `https://reports.sustainableaigroup.com/CLEER-Tech-Report/MMYY/`
- an entry in `versions.json`, which drives the version switcher and the "superseded" banner on every page

`https://reports.sustainableaigroup.com/CLEER-Tech-Report/` always shows the latest version. Citations should use the permanent URL of the version, never the bare address.

Every quarterly CLEER factor release gets a new version of this report, even when the method is unchanged: the version name records when something was released, and the change record says what kind of change it was. The report and the factor release it describes share the same `MMYY`. CAIEC and CAIWC get a new version only when their own content changes, so a quarter can pass without one, and their `MMYY` is the month they were released. Each factor release builds on the latest released CAIEC and CAIWC versions at the time, whatever their month, and records which (see Compatibility With CLEER Factor Releases).

A correction that changes a number and cannot wait for the next scheduled release ships as a point release, `CLEER-Text-MMYY.1`, with its own tag, release, DOI and changelog entry. Point releases are only for unscheduled corrections, never for planned data updates. Typos and broken links wait for the next release.

## What Never Changes

Once a version is released it is not edited. Archived versions live in `archive/MMYY/`, rendered from the release commit, with a `SHA256SUMS` file that the deploy workflow checks on every build. The build fails if any archived file has changed. `archive/0926/PROVENANCE.txt` records the two edits made when the first version was frozen, before this policy existed, and the correction of the reference list on 4 October 2026. CLEER-Text-0926 was also tagged before its archive existed, so its Zenodo deposit contains the source only; from 1226 on, the deposit includes the frozen pages and PDF.

`main` deploys to the live site on every push. Release work is done on a `release/MMYY` branch and merged on release day.

## Change Records

Every change between versions gets an identifier, `CMMYY-NN` (for example `C1226-04`), and one of four types.

| Type | Meaning | Badge in text |
|---|---|---|
| Method | Changes how a quantity is calculated, or the boundary | Yes |
| Data | Updates values from new evidence: open models added to the donor pool, newly covered closed models, existing models re-characterized, new benchmarking rounds | Yes |
| Clarification | Rewords or expands text with no numerical effect | No |
| Editorial | Typos, links, formatting | No |

Each release's Version History entry opens with a summary line, "Method changes: none" or a list of them, and the version table has a Method changes column, so readers can see at once which releases changed the method.

Each change record states the section, the type, the trigger (the review, disclosure or study that prompted it) and the before and after values. Effects are not reported change by change: the version history annex reports the combined effect of the release, as the change in per-token energy factors (input and output, on the closed models covered by both versions) and as the change in accelerator energy on a fixed reference workload: the CLEER Dashboard's typical chat and agentic sessions, before verbosity adjustment, applied to each of those models. The CAIEC reference inventory starts from accelerator energy and so cannot show changes to CLEER factors; because every later CAIEC step scales with accelerator energy, the reference-workload ratio is also the ratio of total kgCO₂e for a given grid factor, PUE and development ratio. The reference workload stays the same across releases so that effects are comparable. The annex also says whether the combined change is likely to be significant enough to prompt recalculation of previously reported periods.

Method changes are made once a year, in the December release (1226 is the first). The other quarterly releases keep the method and add newly released closed models, newly measured open models and hardware generations under the accelerator generation rule; they can still change values for models launched in the previous 12 months, through better proxies. A change in how a provider's hardware is represented, such as replacing the Gemini TPU simulation with direct TPU measurements, is a method change but may be made in any release if it materially improves accuracy, and is recorded and badged as such. Users calculate each reporting period with the latest release and test significance for recalculating earlier periods once a year, at the method release, for the combined effect of all releases since their last recalculation.

Factor changes that come from better proxies are accuracy improvements, not changes in the world. This report's Version History says how users should treat earlier periods, consistently with the CAIEC version that the release builds on, so the two reports give the same advice.

The full record is the Version History annex in the report, written in `_changelog.qmd`, so the PDF carries it. GitHub release notes summarize it and link to the line-by-line comparison between tags (`/compare/CLEER-Text-0926...CLEER-Text-1226`).

Method and Data changes are also marked where they occur in the text with a `.change` block, which renders as a "Changed in MMYY" badge in the web version (with a link to the same section in the previous version) and as a marked note in the PDF. Badges only cover changes since the previous version; older history lives in Annex B. A data release gets one badge per affected section, summarizing the change and pointing to the model change list, never one badge per model.

```markdown
::: {.change #C1226-04 type="data" from="0926"}
New benchmarking round on B300 nodes added to the donor pool. Changes output-token energy for the frontier tier by X%.
:::
```

Section anchors are fixed with explicit IDs (`## 2.1 Section Title {#section-title}`) so that links between versions survive renamed or renumbered headings. Never change an existing ID.

## Model Change Lists

Per-token factors are licensed, not public, so model-level changes are published in two layers.

| Layer | Where | Contents |
|---|---|---|
| Public model change list | `changes/model-changes-MMYY.csv` in this repository, summarized in Annex B | One row per model: status (new, re-characterized, unchanged, retired), donor-pool change, confidence band before and after, direction and size band of the change in energy per request, and the reason. No per-token values and no exact percentages |
| Licensed factor diff | Delivered with the factor release to licensees only, never committed here | Previous and new per-token factors (input, cached input, output; mean and standard deviation), exact % change and confidence scores |

Size bands are: under 5%, 5–20%, 20–50%, over 50%. Bands and directions are coarse enough that, combined with the public dashboard, they do not allow per-token factors to be reconstructed. Before release, check that no file in this repository contains per-token values.

## Compatibility With CLEER Factor Releases

Each version records the CLEER factor release it describes (`cleer_factor_release` in `versions.json`, and the compatibility table in the version history annex), and the CAIEC version that release builds on. Each licensee package records the same versions in its manifest. Licensees keep factor releases they have received, so they need to know which methodology versions produced which factors.

## Release Order

A factor release reaches licensees first and the public second. The two steps can be split, with the licensee package delivered before the CLEER Dashboard and this report go public:

1. Licensee package: factor tables, the licensed factor diff, the implementation spec, the reference script and a release note. This report's release PDF, built from the `release/MMYY` branch, is sent with it, so licensees have the method and the guidance on earlier periods with their factors. Licensees treat the package as confidential until the public release.
2. Public release: the CLEER Dashboard data, and this report merged, tagged and given its DOI.

Nothing about a factor release appears in a public repository before the licensee package is delivered: this repository and the dashboard repository are public, so the report's `release/MMYY` branch is not pushed, and the dashboard pull request is not opened, until then.

CAIEC and CAIWC releases follow their own timing. A factor release does not wait for them, and they do not wait for a factor release.

## Release Checklist

1. Create `release/MMYY` from `main`. Make all changes there.
2. Log every change in `_changelog.qmd`, starting with the "Method changes" summary line, and add `.change` blocks for Method and Data changes. Compute reference-inventory effects.
   Generate the licensed factor diff for the factor release package, and the public `changes/model-changes-MMYY.csv` from it (status, bands and reasons only). Confirm which CAIEC version the release builds on, and that this report's guidance on earlier periods agrees with it.
3. Update the version block at the top of `index.qmd` (version, date, PDF name, permalink, citation month, typst output file); `version`, `publication_date` and the `isIdenticalTo` URL in `.zenodo.json`; `version` and dates in `CITATION.cff`; and add the new entry to `versions.json` with `latest` pointing to it (`doi` stays `null` for now).
4. Build the PDF for the licensee package from the release branch. Open a pull request into `main`, review the preview, and merge on the day of the public release. The new version goes live at `/CLEER-Tech-Report/` and `/CLEER-Tech-Report/MMYY/`, and the previous version starts showing the superseded banner.
5. Download the PDF from the live site and run `scripts/freeze-version.sh MMYY path/to/CLEER-Text-MMYY.pdf` on `main`. Add the version to the table in `README.md`. Merge through a pull request.
6. Publish a GitHub Release with the tag `CLEER-Text-MMYY` (check the spelling: it must match the version exactly) on that merge commit, with the PDF attached. The tagged commit then contains the frozen pages and PDF, so the Zenodo deposit does too. Zenodo mints the DOI.
7. Add the DOI to `versions.json`, `CITATION.cff` and `README.md`. Every page picks it up from `versions.json`; nothing in the archive changes.
8. Check that both permanent URLs and PDFs resolve, the DOI resolves, and the previous version shows the superseded banner.
