# HP LaserJet 1018 on macOS

Driver to print on an **HP LaserJet 1018** from a modern Mac (Apple Silicon or Intel). HP only ships Windows drivers for this printer, and macOS' generic HP drivers don't work with it.

[Español más abajo](#español)

## Install

1. Install Apple's Command Line Tools if you don't have them: `xcode-select --install`
2. Download HP's **Windows** driver for the LaserJet 1018 from [support.hp.com](https://support.hp.com) (e.g. `lj1018-HB-pnp-win64-es.exe`). The printer needs HP's firmware, and the installer takes it from that file.
3. Plug the printer in by USB and turn it on.
4. Run:

```bash
git clone https://github.com/Gonzalopineiro/hp-laserjet-1018-mac.git
cd hp-laserjet-1018-mac
sh install.sh ~/Downloads/lj1018-HB-pnp-win64-es.exe
```

Add `--letter` at the end if you use Letter paper instead of A4. The printer shows up as **HP LaserJet 1018** in every app's print dialog.

To remove it: `sh uninstall.sh`

## Good to know

- **Paper:** A4 and Letter, at 600 dpi.
- **First page after turning it on takes ~5 s longer:** the printer forgets its firmware every time it's turned off, so the driver sends it with each job.
- **If a job gets stuck on "Sending data to printer":** cancel it, turn the printer off and on, and print again.
- **If you had added the printer before** with a generic driver ("HP LaserJet Series PCL", "DeskJet", etc.), delete that printer in System Settings → Printers & Scanners. Those never worked.
- Tested on macOS 26 with Apple Silicon, connected through a USB-C hub. Not tested on Intel Macs yet: if you try it, please open an issue saying how it went.

## How it works

The 1018 only understands HP's ZjStream format, and it needs its firmware uploaded after every power-on. This uses [foo2zjs](https://github.com/koenkooi/foo2zjs) (the open source Linux driver for these printers) to produce ZjStream.

On macOS, the print system runs drivers in a sandbox that won't run programs from Homebrew (such as Ghostscript), so the usual foo2zjs setup can't work. Instead, macOS draws each page with its own built-in rasterizer, and a small converter ([`driver/raster2pbm.c`](driver/raster2pbm.c)) passes the pages to foo2zjs.

```
any app → macOS rasterizer → raster2pbm → foo2zjs → firmware + pages → USB
```

## Credits and license

- `foo2zjs/` contains the parts of foo2zjs needed here, by Rick Richardson (GPL v2 or later), with the JBIG-KIT encoder by Markus Kuhn. Taken from the [koenkooi/foo2zjs](https://github.com/koenkooi/foo2zjs) mirror, commit `e04290d`.
- Everything else in this repo is also released under the GPL v2 or later. See [LICENSE](LICENSE).
- HP's firmware is not included. It belongs to HP, and the installer takes it from the driver you download from HP.
- Not affiliated with HP.

---

## Español

Driver para imprimir con una **HP LaserJet 1018** desde una Mac actual (Apple Silicon o Intel). HP solo hizo drivers para Windows para esta impresora, y los drivers genéricos de HP que trae macOS no funcionan con ella.

### Instalación

1. Instalá las herramientas de línea de comandos de Apple si no las tenés: `xcode-select --install`
2. Bajá el driver de **Windows** de la LaserJet 1018 desde [support.hp.com](https://support.hp.com) (por ejemplo `lj1018-HB-pnp-win64-es.exe`). La impresora necesita el firmware de HP, y el instalador lo saca de ese archivo.
3. Conectá la impresora por USB y prendela.
4. Corré:

```bash
git clone https://github.com/Gonzalopineiro/hp-laserjet-1018-mac.git
cd hp-laserjet-1018-mac
sh install.sh ~/Downloads/lj1018-HB-pnp-win64-es.exe
```

Agregá `--letter` al final si usás papel Carta en vez de A4. La impresora aparece como **HP LaserJet 1018** en el menú de impresión de cualquier app.

Para desinstalarlo: `sh uninstall.sh`

### Para tener en cuenta

- **Papel:** A4 y Carta, a 600 dpi.
- **La primera hoja después de prenderla tarda unos 5 s más:** la impresora pierde el firmware cada vez que se apaga, así que el driver se lo manda con cada trabajo.
- **Si un trabajo se queda en "Enviando datos a la impresora":** cancelalo, apagá y prendé la impresora, y volvé a imprimir.
- **Si ya la tenías agregada** con un driver genérico ("HP LaserJet Series PCL", "DeskJet", etc.), borrá esa impresora en Configuración del Sistema → Impresoras y escáneres. Esas nunca funcionaron.
- Probado en macOS 26 con Apple Silicon, conectada con un hub USB-C. Todavía no se probó en Macs con Intel: si lo probás, abrí un issue contando cómo te fue.
