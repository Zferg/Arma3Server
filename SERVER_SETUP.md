# Arma 3 Server Setup Guide

Step-by-step guide for setting up the Arma 3 dedicated server.

## Step 1: Install Arma 3 Server

1. Open Steam and go to Library
2. Enable "Tools" in the dropdown filter
3. Find and install "Arma 3 Server"
4. The server installs to: `steamapps/common/Arma 3/`

## Step 2: Set Up This Launcher

1. Place the `Arma3Server` folder inside your Arma 3 directory:
   ```
   steamapps/common/Arma 3/
     arma3server_x64.exe
     Arma3Server/          <-- This folder
   ```

2. Create your server config:
   ```powershell
   copy configs\example.cfg configs\main.cfg
   ```

3. Edit `configs/main.cfg`:
   - Set `hostname` to your server name
   - Set `password` if you want a private server
   - Set `passwordAdmin` for in-game admin access
   - Add your Steam64 ID to `admins[]`

## Step 3: Set Up Mods

### Option A: Using a Preset (Recommended)

1. Subscribe to mods in Steam Workshop via Arma 3 Launcher
2. Create a preset in the Launcher with your mods
3. Export: File > Export to file > Save as HTML
4. Copy the HTML file to `servermods/`
5. Mods will be loaded from `!Workshop/` automatically

### Option B: Manual Mod Setup

1. Copy mod folders to `mods/` (client mods) or `servermods/` (server-only)
2. Ensure folder names match exactly (case-sensitive on some systems)
3. Keys will be copied automatically on server start

## Step 4: Port Forwarding

Forward these UDP ports on your router:

| Port | Purpose |
|------|---------|
| 2302 | Game port |
| 2303 | Steam query |
| 2304 | Steam port |
| 2305 | VON |
| 2306 | BattlEye |

Also allow `arma3server_x64.exe` through Windows Firewall.

## Step 5: Start the Server

```powershell
cd "path\to\Arma 3\Arma3Server"
.\start_server.ps1
```

The script will:
1. Validate server files exist
2. Copy mod keys to `keys/`
3. Load mods from preset or local folders
4. Display configuration summary
5. Launch the server

## Step 6: Connect and Test

1. Launch Arma 3 on a client machine
2. Go to Multiplayer > Server Browser
3. Search for your server name or filter by IP
4. Direct connect: `YourPublicIP:2302`

## Headless Client Setup

For AI offloading on larger missions:

1. Edit `configs/main.cfg` and add:
   ```
   headlessClients[] = {"127.0.0.1"};
   localClient[] = {"127.0.0.1"};
   ```

2. Start with headless clients:
   ```powershell
   .\start_server.ps1 -HeadlessClients 2
   ```

## Common Issues

### "Server binary not found"
- Ensure `arma3server_x64.exe` is in the parent directory
- Run the script from inside the `Arma3Server` folder

### "Config file not found"
- Copy `example.cfg` to `main.cfg` in the `configs/` folder

### Mods not matching from preset
- Run `.\get_preset_mods.ps1 -PresetFile "servermods\YourPreset.html"` to debug
- Check mod folder names in `!Workshop/` match the preset

### Players can't connect
- Verify ports 2302-2306 UDP are forwarded
- Check Windows Firewall rules
- Ensure your public IP is correct (check at whatismyip.com)

### Server crashes on startup
- Check `profiles/*.rpt` for error logs
- Try with fewer mods to isolate the issue
- Verify all mod dependencies are installed
