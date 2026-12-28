# Docker on Windows 11 (School ERP)

## Error: "Virtualization support not detected"

Docker Desktop needs **CPU virtualization in BIOS** and usually **WSL 2** on Windows.

### Step 1 — Enable virtualization in BIOS/UEFI

1. Restart the PC and open firmware setup (often **F2**, **F10**, **Del**, or **Esc** at boot; varies by Dell model).
2. Find **Intel Virtualization Technology (VT-x)** or **AMD SVM Mode** and set it to **Enabled**.
3. On some Dell laptops also disable **Hyper-V** conflicts only if you use another hypervisor; for Docker, VT-x must be **on**.
4. Save and reboot.

Verify in Task Manager → **Performance** → **CPU** → **Virtualization: Enabled**.

### Step 2 — Enable Windows features (Admin PowerShell)

```powershell
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
wsl --install
```

Restart when prompted.

### Step 3 — Docker Desktop

1. Open **Docker Desktop** and wait until the engine shows **Running** (not "Engine stopped").
2. **Settings → General**: ensure **Use the WSL 2 based engine** is checked.
3. From the project root:

```powershell
cd e:\dello
.\scripts\start-docker-stack.ps1
```

MySQL listens on **127.0.0.1:3307** (see `school_erp_server/.env`).

---

## Work without Docker (temporary dev)

If BIOS virtualization cannot be enabled yet, use in-memory repositories:

In `school_erp_server/.env`:

```env
USE_MYSQL_REPOSITORIES=false
```

Then start only the API (no MySQL/Redis required):

```powershell
cd e:\dello\school_erp_server
dart run bin/main.dart
```

Data will not persist across restarts until MySQL is available.
