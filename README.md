# Edvion 2.0 release

Upload these four files to the `main` branch of the GitHub Pages repository:

- `Edvion-2.0.msix`
- `Edvion.appinstaller`
- `EdvionLocalTest.cer`
- `install-edvion.ps1`

Users only need to run `install-edvion.ps1`. It installs the certificate into TrustedPeople, opens App Installer, and removes temporary files and the script after launching the installer.
