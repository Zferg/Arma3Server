# Arma 3 Dedicated Server

A native Windows Arma 3 Dedicated Server launcher with automatic mod loading from Workshop presets.

## Quick Start

```powershell
cd "path\to\Arma 3\Arma3Server"
.\start_server.ps1
```

With custom parameters:
```powershell
.\start_server.ps1 -MaxMemory 16384 -Port 2302 -HeadlessClients 2
```

## Requirements

- Arma 3 server files installed in the parent directory (`../arma3server_x64.exe`)
- PowerShell 5.1+ (included with Windows 10/11)
- Ports 2302-2306 (UDP) forwarded on your router
- Minimum 8GB RAM available

## Directory Structure

```
Arma 3/
  arma3server_x64.exe    # Server binary (parent directory)
  !Workshop/              # Steam Workshop mods
  Arma3Server/            # This folder
    start_server.ps1      # Main launcher script
    get_preset_mods.ps1   # Preset parser helper
    configs/
      main.cfg            # Your server config (gitignored)
      example.cfg         # Example config template
    servermods/           # Preset HTML files go here
    mods/                 # Local client mods (optional)
    keys/                 # Auto-generated from mods
    profiles/             # Server profiles (auto-created)
```

## Configuration

### Server Settings

Copy `configs/example.cfg` to `configs/main.cfg` and edit:

| Setting | Description |
|---------|-------------|
| `hostname` | Server name in browser |
| `password` | Server password (empty = public) |
| `passwordAdmin` | In-game admin password |
| `maxPlayers` | Player limit (default: 32) |
| `admins[]` | Steam64 IDs for admin access |

### Environment Variables

Copy `example.env` to `.env` for additional configuration (optional).

## Mod Management

### Using Presets (Recommended)

The launcher automatically loads mods from Arma 3 Launcher preset files:

1. In Arma 3 Launcher, create your mod preset
2. Export as HTML: File > Export to file (HTML)
3. Save to `servermods/` folder
4. The launcher finds matching mods in the `!Workshop/` folder

This avoids duplicating mod files - the server reads directly from Workshop.

### Local Mods

Place mod folders directly in:
- `mods/` - Client-required mods
- `servermods/` - Server-only mods (used as fallback if no preset found)

The launcher automatically copies `.bikey` files to `keys/` for signature verification.

## Script Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `-ConfigName` | `main.cfg` | Config file in `configs/` |
| `-ProfileName` | `main` | Server profile name |
| `-MaxMemory` | `8192` | RAM allocation in MB |
| `-MaxVRAM` | `4096` | VRAM allocation in MB |
| `-LimitFPS` | `100` | Server FPS limit |
| `-Port` | `2302` | Main server port |
| `-World` | (empty) | Starting world |
| `-HeadlessClients` | `0` | Number of HC instances |

## Creator DLC

The launcher automatically includes all Creator DLCs in the mod line:

| DLC | Code |
|-----|------|
| Global Mobilization | gm |
| S.O.G. Prairie Fire | vn |
| Spearhead 1944 | spe |
| CSLA Iron Curtain | csla |
| Western Sahara | ws |
| Reaction Forces | rf |
| Expeditionary Forces | ef |

## Troubleshooting

### Server won't start
- Verify `arma3server_x64.exe` exists in the parent directory
- Check that `configs/main.cfg` exists
- Ensure no other process is using port 2302

### Mods not loading
- Check that preset HTML is in `servermods/`
- Verify mods exist in `!Workshop/` folder
- Run `get_preset_mods.ps1` manually to debug matching

### Connection issues
- Forward UDP ports 2302-2306 on your router
- Check Windows Firewall allows `arma3server_x64.exe`

## Resources

- [Arma 3 Dedicated Server Wiki](https://community.bistudio.com/wiki/Arma_3:_Dedicated_Server)
- [Steam Branches](https://community.bistudio.com/wiki/Arma_3:_Steam_Branches)
- [Creator DLC Codes](https://community.bistudio.com/wiki/Category:Arma_3:_CDLCs)
