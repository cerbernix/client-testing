# Cerbernix Client Testing

The GitHub Action and Nix flake share `release.json`. The cerbernix/client
release workflow updates it after publishing from master. For a manual pin,
use the tag without its leading v and the hex SHA-256 of each compressed
archive (do not unpack). Verify with `nix build .#cerbernix` and
`./result/bin/cerbernix daemon --help`.
