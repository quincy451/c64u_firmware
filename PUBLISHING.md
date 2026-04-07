# Publishing To GitHub

The repository is already initialized and committed locally. To publish it to GitHub:

```powershell
$env:GITHUB_TOKEN = "YOUR_TOKEN"
.\publish-github.ps1
```

Defaults:

- Repository name: `c64-ultimate-legacy-firmware-3.14`
- Owner: the GitHub account tied to the token
- Visibility: `private`

Examples:

```powershell
.\publish-github.ps1 -Repo "c64u-legacy-3.14"
.\publish-github.ps1 -Owner "your-org" -Repo "c64-ultimate-legacy-firmware-3.14"
.\publish-github.ps1 -Visibility public
```

Use `public` only if you are sure you have redistribution rights for the firmware.
