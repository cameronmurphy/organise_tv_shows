# organise_tv_shows
A python script to organise episodes of TV shows into your library.

## Installation (macOS)
```sh
$ brew install mise
```
Ensure `mise activate` is [in your shell rc/profile](https://mise.jdx.dev/cli/activate.html). If it needed to be added,
restart your terminal session.
```sh
$ mise install
$ pip install .
```

## Configure
Create a config file in its default location.
```sh
$ mkdir -p ~/.config/organise_tv_shows
$ cp config.yml.dist ~/.config/organise_tv_shows/config.yml
```
Configure the values in config.yml.

## Running in development
```sh
$ python -m organise_tv_shows
```

## Building
```sh
$ ./scripts/build.sh                                            # ad hoc, into dist/
$ SIGN_ID="Developer ID Application: … (TEAMID)" ./scripts/build.sh
```

## Releases
GitHub Actions builds every pull request (ad hoc). Pushing a version tag (`X.Y.Z`, matching `__version__`) builds the binary, signs it with the
Developer ID, notarises it and attaches it to a GitHub release. A Developer ID signature keeps macOS privacy grants
(Downloads folder, removable volumes) across updates; an ad-hoc build is tied to its exact hash and loses them.

Install a release over the binary the LaunchAgent runs. `mv` gives the file a new inode; copying over the old one in
place gets the next launch killed by macOS.
```sh
$ d=$(mktemp -d) && gh release download -R cameronmurphy/organise_tv_shows -p 'organise_tv_shows*' -D "$d"
$ (cd "$d" && shasum -a 256 -c organise_tv_shows.sha256)
$ chmod 755 "$d/organise_tv_shows"
$ sudo mv -f "$d/organise_tv_shows" /usr/local/bin/organise_tv_shows
```

CI secrets, the same as privileges-rearm: `CERT_P12_BASE64`, `CERT_P12_PASSWORD`, `KEYCHAIN_PASSWORD`,
`SIGN_IDENTITY`, and for notarisation `AC_API_KEY_BASE64`, `AC_API_KEY_ID`, `AC_API_ISSUER_ID`. Without them tag
builds fail rather than publish an unsigned binary.

## Usage
```sh
$ organise_tv_shows

# Run with a different config file (~/.config/organise_tv_shows/config.other.yml)
$ organise_tv_shows --config-file config.other.yml

# Run with a config file outside of the default config directory
$ organise_tv_shows --config-file /usr/local/etc/organise_tv_shows/config.yml
```
