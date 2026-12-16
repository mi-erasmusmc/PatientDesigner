# pak can request source packages on R-devel even with the release user agent.
# Select the matching Ubuntu binaries for dependencies. Tests still use R-devel.
set -euo pipefail
source /etc/os-release
release=$(curl --retry 3 -fsSL https://api.r-hub.io/rversions/r-release-tarball |
  jq -er '.version | capture("^(?<minor>[0-9]+[.][0-9]+)").minor')
echo "RSPM=https://packagemanager.posit.co/cran/latest/bin/linux/${VERSION_CODENAME}-x86_64/$release" >> "$GITHUB_ENV"
