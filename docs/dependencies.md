# Dependencies and licenses

The repository is Apache-2.0 under [LICENSE](../LICENSE). The conversion image uses Debian trixie slim, Ghostscript and the Debian foo2zjs driver packages. The programs retain their upstream licenses.

| Component | Purpose | License evidence |
|---|---|---|
| Debian slim | Test environment and package dependencies | Package-specific terms in `/usr/share/doc/*/copyright`. [Debian copyright policy](https://www.debian.org/doc/debian-policy/ch-docs.html#copyright-information) |
| Ghostscript | Rasterization | See the Debian copyright file for AGPL-3.0 and bundled component notices. [Debian source notices](https://sources.debian.org/src/ghostscript/stable/debian/copyright/) |
| foo2zjs packages | HiPer-C wrapper, encoder and decoder | See the Debian copyright file for GPL terms and component notices. [Debian source notices](https://sources.debian.org/src/foo2zjs/20200505dfsg0-3/debian/copyright/) |

The image build uses the Debian repositories. The smoke test runs with Docker networking disabled. Before distributing a release image, inventory exact binary and source package versions for both architectures, retain applicable notices and provide corresponding source as required by the component licenses.
