# CatyOS Artworks

<p align="center">
  <strong>Official artwork, branding and visual identity of CatyOS</strong>
</p>

<p align="center">
  <a href="https://catyos.github.io/catyos-artworks/">Artwork Preview</a>
  &nbsp;·&nbsp;
  <a href="https://catyos.github.io/CatyOS-website/">Official Website</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/CatyOS">GitHub Organization</a>
</p>

## Overview

This repository maintains the official artwork, branding
and visual assets of the CatyOS Project.

It serves as the central source for the visual identity
used across the CatyOS operating system, desktop environment,
boot experience, installer, website and release media.

Maintaining these assets independently from the operating
system and package repositories provides a consistent visual
identity while allowing artwork and design improvements
to evolve separately from system development.

## Artwork Preview

Explore the artwork repository through its GitHub Pages
interface:

**[Browse CatyOS Artworks](https://catyos.github.io/catyos-artworks/)**

The hosted interface provides a convenient way to browse
and preview project artwork without cloning the repository.

Individual assets can also be accessed directly through
the repository.

## Repository Structure

The artwork repository is organized according to the
purpose and intended usage of each asset.

| Directory | Contents |
| --- | --- |
| [`branding/`](branding/) | Official logos, brand icons and visual identity guidelines |
| [`wallpapers/`](wallpapers/) | Desktop, login screen and website wallpapers |
| [`boot/`](boot/) | GRUB, Plymouth and boot splash artwork |
| [`desktop/`](desktop/) | KDE Plasma themes, icons, cursors, widgets and color schemes |
| [`login-screen/`](login-screen/) | SDDM login themes and supporting assets |
| [`screenshots/`](screenshots/) | Desktop, application and installation screenshots |
| [`fonts/`](fonts/) | Font resources used by the project |

### Branding

```text
branding/
├── logos/
│   ├── main/
│   ├── website/
│   ├── iso/
│   ├── monochrome/
│   └── favicon/
├── icons/
│   ├── logo-icons/
│   └── social/
└── brand-guidelines/
```

Branding assets maintain a recognizable and consistent
CatyOS identity across desktop applications, system
components, websites and promotional materials.

### Wallpapers

```text
wallpapers/
├── iso/
│   ├── iso-desktop/
│   └── login/
└── website/
```

Wallpapers are categorized according to their intended
environment, including the operating system desktop,
login experience and website presentation.

### Boot Artwork

```text
boot/
├── grub/
├── plymouth/
└── boot-splash/
```

Boot artwork supports the visual presentation of CatyOS
during bootloader interaction and system startup.

### Desktop Theming

```text
desktop/
├── plasma-themes/
├── icons/
├── cursors/
├── widgets/
└── color-schemes/
```

Desktop assets support the customization and visual
consistency of the KDE Plasma environment.

### Login Screen

```text
login-screen/
└── sddm/
    ├── themes/
    ├── backgrounds/
    └── assets/
```

Login screen assets provide the visual resources used
by CatyOS SDDM themes and graphical authentication
interfaces.

The directory structure represents asset categories.
The availability and integration status of individual
assets may vary as the project develops.

## Integration with CatyOS

The artwork repository provides visual resources for
multiple components of the CatyOS ecosystem.

| Component | Asset Usage |
| --- | --- |
| Live ISO | Desktop backgrounds, logos and system branding |
| GRUB | Bootloader artwork and theme assets |
| Plymouth | Graphical boot splash |
| SDDM | Login screen themes and backgrounds |
| KDE Plasma | Desktop appearance, icons and visual defaults |
| Calamares | Installer branding and presentation |
| Native applications | Application branding and visual resources |
| Website | Logos, screenshots, wallpapers and promotional assets |

Artwork is integrated into the operating system through
the corresponding package sources, ISO configuration
and system integration components.

Publishing or modifying an asset in this repository
does not automatically replace artwork in an existing
CatyOS installation.

System-integrated changes may require updating the
corresponding package or ISO configuration.

## Asset Usage

Artwork should be selected according to its intended
environment and applicable licensing terms.

When integrating assets into CatyOS components:

- Use the appropriate logo or artwork variant.
- Preserve the original aspect ratio.
- Avoid unnecessary image distortion or compression.
- Maintain transparency where required.
- Follow existing brand guidelines.
- Retain applicable copyright and attribution notices.
- Verify compatibility with the target environment.

For reproducible operating system builds, prefer
version-controlled or explicitly pinned assets over
unverified resources that may change independently.

## Contributing

Contributions from designers, artists, developers and
the open-source community are welcome.

Areas of contribution include:

- Desktop and login screen wallpapers.
- Icons and visual assets.
- KDE Plasma theming.
- Bootloader and boot splash artwork.
- Accessibility and visual consistency improvements.
- Brand guidelines and design documentation.
- Screenshot and artwork presentation improvements.

### Contribution Workflow

1. Review the existing artwork and brand guidelines.
2. Fork this repository.
3. Create a dedicated branch for your contribution.
4. Add or modify assets in the appropriate directory.
5. Include source and licensing information.
6. Preview and validate the artwork.
7. Commit the changes and submit a pull request.

Example:

```bash
git clone https://github.com/YOUR_USERNAME/catyos-artworks.git
cd catyos-artworks

git switch -c feat/desktop-wallpaper

# Add and validate your artwork.

git add wallpapers/iso/
git commit -m "feat(wallpapers): add desktop wallpaper"
git push -u origin feat/desktop-wallpaper
```

Replace `YOUR_USERNAME` with your GitHub username
after creating a fork.

### Artwork Submission Guidelines

Contributed artwork should:

- Be original or appropriately licensed.
- Include attribution when required.
- Use descriptive and consistent filenames.
- Be suitable for its intended display resolution.
- Preserve editable source files when available.
- Follow the existing CatyOS visual identity.
- Avoid replacing established branding without discussion.

Wallpaper contributions should be placed in the
appropriate directory under `wallpapers/iso/` or
`wallpapers/website/`.

Do not submit copyrighted third-party artwork without
the necessary permission or compatible licensing terms.

For general project contribution guidelines, see the
[CatyOS Contribution Guide](https://github.com/CatyOS/catyos-iso/blob/main/CONTRIBUTING.md).

Artwork-related issues can be reported through the
[repository issue tracker](https://github.com/CatyOS/catyos-artworks/issues).

## Related Projects

| Repository | Responsibility |
| --- | --- |
| [catyos-iso](https://github.com/CatyOS/catyos-iso) | Operating system integration and ISO generation |
| [catyos-packages](https://github.com/CatyOS/catyos-packages) | Package development and distribution |
| [CatyOS-website](https://github.com/CatyOS/CatyOS-website) | Official project website |
| [CatyOS Releases](https://gitlab.com/catyos1/releases) | Operating system release distribution |

Explore the complete ecosystem through the
[CatyOS GitHub organization](https://github.com/CatyOS).

## Contributors

Thank you to everyone who contributes to the visual
identity and artwork of CatyOS.

View the [complete contributor list](https://github.com/CatyOS/catyos-artworks/graphs/contributors).

## License

See the repository's [LICENSE](LICENSE) file for the applicable licensing terms.

Individual artwork, fonts, themes and third-party assets
may have separate licensing or attribution requirements.

Review the applicable license and source information
before modifying, redistributing or incorporating assets
into another project.

---

<p align="center">
  Part of the <a href="https://github.com/CatyOS">CatyOS Project</a>.
</p>
