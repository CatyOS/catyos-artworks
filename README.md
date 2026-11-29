# CatyOS Artworks

The official artwork, branding, and theming assets for **CatyOS**.

This repository is the single source of truth for all visual identity and
desktop/boot theming used across CatyOS installations, the website, and
release media.

## Structure

| Directory | Contents |
|-----------|----------|
| `branding/` | Logos, icons, and brand guidelines |
| `wallpapers/` | ISO and website wallpapers |
| `boot/` | GRUB, Plymouth, and boot splash assets |
| `desktop/` | Plasma themes, icons, cursors, widgets, color schemes |
| `login-screen/` | SDDM login themes and assets |
| `screenshots/` | Desktop, application, and installation screenshots |
| `fonts/` | Bundled fonts |

### Branding

```
branding/
├── logos/
│   ├── main/         # Primary full-color logos
│   ├── website/      # Web-optimized variants
│   ├── iso/          # Logos used on ISO/install media
│   ├── monochrome/   # Single-color / print variants
│   └── favicon/      # Favicon sizes
├── icons/
│   ├── logo-icons/   # App/launcher style logo icons
│   └── social/       # Social media profile images
└── brand-guidelines/ # Usage rules, palette, typography
```

### Wallpapers

```
wallpapers/
├── iso/
│   ├── iso-desktop/  # ISO / installer desktop backgrounds
│   └── login/        # ISO login screen backgrounds
└── website/          # Website hero / background images
```

### Boot

```
boot/
├── grub/             # GRUB themes, backgrounds, icons
├── plymouth/         # Plymouth boot themes, animations, assets
└── boot-splash/      # Firmware / splash images
```

### Desktop

```
desktop/
├── plasma-themes/    # KDE Plasma desktop themes
├── icons/            # Icon themes
├── cursors/          # Cursor themes
├── widgets/          # Plasma widgets
└── color-schemes/    # Color scheme files
```

### Login Screen

```
login-screen/sddm/
├── themes/           # SDDM themes
├── backgrounds/      # SDDM background images
└── assets/           # Supporting assets
```

## Contributing

Artwork and wallpapers may be contributed under `wallpapers/website/` and
`wallpapers/iso/`. Please follow the brand guidelines in
`branding/brand-guidelines/` and keep contributions properly licensed (see
[LICENSE](./LICENSE)).

## License

See [LICENSE](./LICENSE) for details.