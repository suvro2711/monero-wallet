# Problems and Solutions

## Problem: Accessing Monero Daemon RPC from Different Machines

### Issue

The Monero daemon (`monerod`) was running inside a Docker container, but we needed to access its RPC interface from:

1. The host Linux machine
2. A Windows computer on the same local network

Initially, the daemon was started without RPC bindings, making it inaccessible for remote calls.

### Root Cause

- `monerod` was started with basic flags only: `./monerod --testnet --data-dir /wallet_data_testnet --log-level 0`
- No RPC server was bound to external interfaces
- Docker port mapping existed (`-p 28081:28081`) but the daemon wasn't listening on the port

### Solution

#### 1. Start daemon with RPC flags

```bash
./monerod --testnet --data-dir /wallet_data_testnet --log-level 0 \
  --rpc-bind-ip 0.0.0.0 \
  --rpc-bind-port 28081 \
  --confirm-external-bind
```

**Flag explanations:**

- `--rpc-bind-ip 0.0.0.0` - Binds RPC server to all network interfaces (allows external access)
- `--rpc-bind-port 28081` - Specifies the RPC port (default testnet RPC port)
- `--confirm-external-bind` - Required confirmation when binding to `0.0.0.0`

#### 2. Ensure Docker port mapping:

```bash
docker run -it --name current \
  -p 8000:8000 \
  -p 28081:28081 \
  -v /home/user/personal/monero_wallet/wallet_data_testnet:/wallet_data_testnet \
  -v /home/user/personal/monero_wallet/backend:/backend \
  monero_wallet bash
```

The `-p 28081:28081` maps host port 28081 to container port 28081.

#### 3. Allow firewall access (if needed):

```bash
sudo ufw allow 28081/tcp
```

### Testing

**From Linux host:**

```bash
curl http://localhost:28081/json_rpc -d '{"jsonrpc":"2.0","id":"0","method":"get_info"}' -H 'Content-Type: application/json'
```

**From Windows machine on same network (using host IP: 192.168.29.187):**

PowerShell:
```powershell
Invoke-WebRequest -Uri "http://192.168.29.187:28081/json_rpc" -Method POST -Body '{"jsonrpc":"2.0","id":"0","method":"get_info"}' -ContentType "application/json"
```

Command Prompt (Windows 10+):
```cmd
curl http://192.168.29.187:28081/json_rpc -d "{\"jsonrpc\":\"2.0\",\"id\":\"0\",\"method\":\"get_info\"}" -H "Content-Type: application/json"
```

### Result
Successfully exposed the Monero daemon RPC interface, making it accessible from both the host machine and other computers on the local network. The daemon can now receive JSON-RPC calls for blockchain queries and wallet operations.

### Key Takeaways
- Docker port mapping alone is insufficient; the service inside must bind to `0.0.0.0`
- `--confirm-external-bind` is required for security when exposing RPC to network
- Use local network IP (192.168.x.x) for cross-machine communication, not localhost
- Firewall rules may need adjustment for network accessibility

## Steps to Perform After Adding a New Flutter Library

1. **Add the Library to pubspec.yaml**
   - Under `dependencies:`, add the new package and its version.
   - Example:
     ```yaml
     dependencies:
       flutter_nfc_kit: ^3.3.2
     ```

2. **Run `flutter pub get`**
   - Open a terminal in your project directory.
   - Run:
     ```sh
     flutter pub get
     ```
   - This downloads and integrates the new package.

3. **Stop and Rebuild the App**
   - If the app is running, stop it completely (do not just hot reload).
   - Run:
     ```sh
     flutter clean
     flutter pub get
     flutter run
     ```
   - This ensures plugins are registered and native code is rebuilt.

4. **Update Platform-Specific Files (if needed)**
   - Some libraries require changes to Android/iOS config files (e.g., permissions in AndroidManifest.xml or Info.plist).
   - Check the package documentation for any extra setup steps.

5. **Test the Integration**
   - Import and use the new library in your Dart code.
   - Run the app and verify the new functionality works as expected.

6. **Troubleshooting**
   - If you see errors like `MissingPluginException`, repeat the clean and rebuild steps.
   - Check for platform compatibility and required permissions.

---

Add these steps to your workflow whenever you add a new Flutter/Dart package to your project.