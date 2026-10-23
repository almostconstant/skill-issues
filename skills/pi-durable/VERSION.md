# Reference version and verification

This file records the library baseline, not a separately versioned skill release.
Git history tracks revisions to the skill. `VERSION.md` is a local convention,
not a standardized Agent Skills file.

## Baseline

- Package: `@earendil-works/pi-durable`
- Package version in source: **1.4.0**
- Source commit: [`58c0b02ce552adab76014e7ed712ab7981359aa8`](https://github.com/earendil-works/pi/tree/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable)
- Verification recorded: **2026-10-22** (UTC)

The version comes from the pinned commit's `package.json`. This does not establish
that the commit matches the published npm artifact. Upstream labels the API
experimental. `main`, the latest npm release, and the installed version can differ.

## Verification scope

- Checked the export inventory against the pinned package's 17 code entry points
  and its `package.json` export.
- Compared 31 interface excerpts with pinned source declarations, with comments
  omitted and indentation normalized.
- Checked local reference links, pinned source-file targets, Markdown code-fence
  balance, and basic skill frontmatter.
- Reviewed the storage failure rule against `GuardedStorage.#call()` and
  `StorageRequestError`: invalid or cancelled reads are exempt from failing the
  Session; errors from `commit()` and `mintId()` are not exempt.

## Limits

- Factory signatures are a selected reference, not a complete declaration bundle.
  Some return types are summarized explicitly. Type aliases, concrete-class
  methods, and overload details not reproduced locally remain in linked source.
- Runtime examples and upstream tests were not executed.
- Live skill loading and `skills-ref validate` were not tested.
- Published npm artifact equivalence and the latest release were not verified.
- Source-target checks used the downloaded pinned source, not HTTP checks of every
  Markdown URL or line anchor.

## Check freshness

Inspect the installed package's `package.json` and declarations. In an npm project,
these commands report the installed dependency and current published version:

```sh
npm ls @earendil-works/pi-durable --all
npm view @earendil-works/pi-durable version
```

For other package managers, use their installed-dependency inspection command.
The registry query requires network access and does not upgrade dependencies.

Compare [current package exports](https://github.com/earendil-works/pi/blob/main/packages/durable/package.json)
and [changelog](https://github.com/earendil-works/pi/blob/main/packages/durable/CHANGELOG.md)
with the baseline. Use declarations matching the target version and report any
differences from this reference.

## Refresh the reference

1. Select the target version and exact source revision. Establish whether the
   revision matches the published package; record any unresolved difference.
2. Compare `package.json.exports` and the public declarations with the export,
   interface, and function references. Update changed names, signatures,
   constraints, and pinned source links together.
3. Verify local links, pinned source targets, and declaration excerpts against
   that revision. Record checks performed and any checks not performed.
4. Update this file's baseline and verification date after those checks complete.
