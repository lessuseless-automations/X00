# Nix system to the GitHub runner that checks it.
# The flake and the CI workflow both take their list from here.
{
  "x86_64-linux" = "ubuntu-latest",
  "aarch64-linux" = "ubuntu-24.04-arm",
  "aarch64-darwin" = "macos-latest",
}
