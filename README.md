# .github

This repository has the public profile of D-Modem (`profile/`) and the
shared CI of the D-Modem repositories.

The shared CI has reusable workflows and composite actions. Each D-Modem
repository calls them from a short workflow file. When you change a
shared workflow here, all of the repositories use the change.

Read [docs/ci.md](docs/ci.md) for the list of shared workflows and how to
call them.
