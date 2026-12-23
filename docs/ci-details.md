# Shared CI: details

This file gives the inputs and secrets of each shared workflow and action.
`tools/ci_details.py` makes this file from the YAML files. Do not edit it.
After you change an input, run `python3 tools/ci_details.py`.

The header comment of each YAML file tells what it does and shows a caller.

# Reusable workflows

## apk.yml

Name: Alpine packages.

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `apkbuild` | string | `packaging/alpine` | The folder of the APKBUILD and its other source files. The APKBUILD reads its version from $PKGVER. |
| `repo` | string | (required) | The name of the apk repository in the URL, <branch>/<repo>/<arch>/. |
| `programs` | string | (required) | The Go programs, as NAME=PACKAGE (spaces between). Each one is a source file NAME of the APKBUILD. |
| `files` | string |  | Other files of the repository for the APKBUILD, as NAME=PATH (spaces between), for example sample settings. |
| `ldflags` | string | `-s -w` | The -ldflags of go build. |
| `tags` | string |  | The build tags of go build (commas between). |
| `go-version-file` | string | `go.mod` | The file that gives the Go version. |
| `tools-ref` | string | `main` | The branch or commit of D-Modem/.github that gives tools/apk. Change it only to test a change to this workflow. |
| `test` | string | `true` | The shell command that checks the installed packages on each Alpine branch. |

| Secret | Required | Description |
| --- | --- | --- |
| `APK_BUILD_PRIVATE_KEY` | no |  |
| `DMODEM_BUMP_TOKEN` | no | A token with Contents: read and write on D-Modem/d-modem.github.io, to start its apk.yml after a publish. |

## auto-assign.yml

Name: Auto-assign issues.

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `assignee` | string | `Neo-Desktop` | The GitHub login to add as the assignee. |

## contributor-agreement.yml

Name: Contributor agreement.

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `exempt-emails` | string | `noreply@anthropic.com` | Author emails (comma between) that the check does not examine on a branch of the same repository. |

## d-modem-bump.yml

Name: D-Modem bump.

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `submodule` | string | `external/D-Modem` | The path of the D-Modem submodule. |
| `auto-merge` | boolean | `false` | Merge the pull request when all of its checks pass. |
| `commit-note` | string |  | Text to add after the second line of the commit message. |

| Secret | Required | Description |
| --- | --- | --- |
| `token` | no | The DMODEM_BUMP_TOKEN (see the header of this file). |

## go-downstream.yml

Name: Go downstream.

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `module` | string | (required) | The module path of the caller (for example github.com/D-Modem/login). |
| `downstream` | string | `D-Modem/bbs` | The downstream repository. |
| `same-branch` | boolean | `false` | On a pull request, use the downstream branch with the same name, if there is one. |
| `require-use` | boolean | `false` | Stop with a notice when the downstream go.mod does not name the module. |
| `test` | string | `go build ./... && go vet ./... && go test ./...` | The commands to run in the downstream module. |
| `timeout-minutes` | number | `20` | The time limit of the job. |

## go.yml

Name: Go.

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `go-version-file` | string | `go.mod` | The file that gives the Go version (when go-version is empty). |
| `go-version` | string |  | The Go version of the build job. Empty uses go-version-file. |
| `toolchain-local` | boolean | `false` | Set GOTOOLCHAIN=local in the build job (no toolchain download). |
| `packages` | string |  | The apt packages to install before the build (spaces between). |
| `cache` | boolean | `true` | Use the module and build cache of actions/setup-go. |
| `gofmt` | boolean | `true` | Fail when a file is not gofmt'd. |
| `tidy` | string | `.` | The module directories (spaces between) that must be tidy. Empty skips. |
| `build` | string | `go build ./...` | The build command. |
| `vet` | string | `go vet ./...` | The vet command. |
| `test` | string | `go test -race ./...` | The test command. |
| `extra` | string |  | More commands after the tests. |
| `oldest-go` | string |  | The oldest Go version that the module supports. Empty skips the oldest job. |
| `oldest-build` | string | `go build ./...` | The build command of the oldest job. |
| `oldest-test` | string | `go vet ./... && go test ./...` | The vet and test commands of the oldest job. |
| `cross-goos` | string |  | The GOOS values (spaces between) for the cross job. Empty skips the cross job. |
| `timeout-minutes` | number | `15` | The time limit of the build job. |

## nightly.yml

Name: Nightly.

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `workflows` | string | (required) | The workflow files (spaces between) that must have a completed run on the commit. |
| `download` | boolean | `true` | Download all the artifacts of the run of the first workflow into dl/. |
| `files-script` | string | `.github/scripts/nightly-files.sh` | The caller's script that makes out/ and notes.md. |
| `force` | boolean | `false` | Publish again, also when main has no new commits. |

| Secret | Required | Description |
| --- | --- | --- |
| `publish-token` | no | An optional token for the publish step. |

# Composite actions

## actions/apt

apt-get install, cached.

| Input | Default | Description |
| --- | --- | --- |
| `packages` | (required) | the packages (spaces or newlines between) |
| `ppa` |  | a PPA to add first (ppa:owner/name), or empty |
| `recommends` | `false` | 'true' installs recommended packages too |

## actions/brew

brew install, cached.

| Input | Default | Description |
| --- | --- | --- |
| `packages` | (required) | the formulae (spaces or newlines between) |

## actions/check-imports

Run check-imports.py of clang-retro on Windows programs.

| Input | Default | Description |
| --- | --- | --- |
| `files` | (required) | The programs to check (spaces or newlines between). |
| `nt` |  | The Windows NT version to check for, or empty. |
| `ignore` |  | An extended regular expression of error lines to accept, or empty. |
| `forbid-dlls` |  | An extended regular expression of DLL names that must not be imported, or empty. |
