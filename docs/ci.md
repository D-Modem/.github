# Shared CI

The D-Modem repositories use the same CI steps. This repository keeps one
copy of these steps. Each repository calls them from a short workflow file
(a "caller").

## Reusable workflows

A caller job uses a reusable workflow with `uses:`. Use the `@main` ref.

| Workflow | What it does | Used by |
| --- | --- | --- |
| `auto-assign.yml` | Adds the project owner as the assignee of a new issue. | All repositories |
| `contributor-agreement.yml` | Fails a pull request when a commit has no `Signed-off-by:` line with the email of its author. | All repositories with a `CONTRIBUTING.md` |
| `d-modem-bump.yml` | Moves the D-Modem submodule to the latest `main` of D-Modem in a pull request. It can merge the pull request when the checks pass. | app, gui |
| `nightly.yml` | Publishes the `nightly` pre-release from the artifacts of the newest CI run on `main`. | D-Modem, app, gui |
| `go.yml` | Examines, builds and tests a Go module. | acts-go, bbs, go-ibmterm, login, retrossl, WebOne-go |
| `apk.yml` | Builds, tests, signs and publishes the Alpine packages of Go programs for the D-PBX distribution ([Alpine packages](#alpine-packages)). | bbs, login |
| `go-downstream.yml` | Builds and tests a downstream module (default: bbs) against this module. | go-ibmterm, login |

The GitHub Pages workflow (`site.yml`) is in
[D-Modem/brand](https://github.com/D-Modem/brand). It is also a reusable
workflow.

## Alpine packages

`apk.yml` makes the Alpine packages of a repository with Go programs. The
repository keeps its `APKBUILD` and the files of the package (services,
sample settings) in one folder, usually `packaging/alpine`. The
`APKBUILD` reads its version from `$PKGVER`.

1. CI builds each Go program for x86_64, x86, aarch64 and armv7 with no
   cgo.
2. `tools/apk/build.sh` runs `abuild` in an Alpine container.
3. `tools/apk/test.sh` installs the packages on each Alpine branch that
   is not at end of life, and on edge, and runs the `test` command.
4. On `main`, `tools/apk/publish.sh` signs the packages and the indexes
   with the `APK_BUILD_PRIVATE_KEY` secret of the repository. It puts
   them in the `gh-pages` branch, at `<branch>/<repo>/<arch>/`.
5. The site workflow of the repository puts the files of `gh-pages` in
   its docs, so that the site serves the repository at
   `https://d-modem.github.io/<repository>/<branch>/<repo>/`.
6. With the `DMODEM_BUMP_TOKEN` secret, the workflow starts `apk.yml` of
   D-Modem/d-modem.github.io. It puts the packages in the shared
   repository of the suite, `https://d-modem.github.io/apk/`. Without the
   secret, the shared repository gets them at its next run (every 30
   minutes).

The public key is `tools/apk/keys/d-modem-alpine.pub`, the same key as
the D-PBX packages. The build stops when the secret is not its private
half. A pull request gets a throwaway key and publishes nothing.

## Composite actions

A step uses a composite action with `uses: D-Modem/.github/actions/<name>@main`.

| Action | What it does |
| --- | --- |
| `apt` | Installs apt packages. It keeps the downloads in the Actions cache. |
| `brew` | Installs Homebrew formulae. It keeps the downloads in the Actions cache. |
| `check-imports` | Examines the DLL imports of a Windows program that clang-retro builds. |

## Workflow templates

The `workflow-templates/` directory has callers for new repositories. In a
new repository, go to **Actions > New workflow**. The D-Modem templates are
in the list.

## Rules for a change

1. Keep each input optional when you can. Give it the value that most
   callers use as its default.
2. Do not remove or rename an input. All callers use `@main`, so a change
   that is not compatible breaks their CI immediately.
3. Use the latest major version of each action.
4. Write the header comment of a workflow so that it tells what the
   workflow does and shows a caller.

The [details](ci-details.md) give the inputs of each workflow and action.
