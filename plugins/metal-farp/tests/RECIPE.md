# Metal FARP — DCS Visual Test Recipe

Step-by-step procedure to play and iterate on the Metal FARP construction
animation using dcs-bridge, without reloading the mission between iterations.

---

## Prerequisites

- DCS World running with `mission/Test_CTLD-plugins.miz` loaded.
- Take the **`uh1-1`** (UH-1H) pilot slot — the scene spawns 100 m ahead of
  this unit.
- dcs-bridge active (see [CTLD repo setup](../../../CTLD/tools/dcs-bridge/install.ps1)).
- Both repos cloned side-by-side:
  ```
  Documents/GitHub/
  ├── CTLD/            ← CTLD runtime
  └── CTLD_plugins/    ← this repo
  ```
  All paths below are relative to the `CTLD_plugins/` root.

---

## Injection method

Use whichever dcs-bridge interface you prefer to send each `.lua` file to DCS:

- **MCP (Claude Code):** ask Claude to inject the file via the dcs-bridge MCP tool.
- **TUI:** `dcs-client tui` → paste the file content in the exec panel.
- **REST API directly:**
  ```powershell
  $cfg  = Get-Content ../CTLD/dcs-client.yaml | ConvertFrom-Yaml
  $body = @{ lua = Get-Content <file.lua> -Raw } | ConvertTo-Json
  Invoke-RestMethod -Uri "http://$($cfg.host):$($cfg.port)/api/exec" `
      -Method Post -Headers @{"X-Api-Key"=$cfg.api_key} `
      -ContentType "application/json" -Body $body
  ```

---

## Dev / test loop

### Step 1 — Initial setup (once per mission session)

Inject the two files below **in order**. This loads the CTLD runtime and
registers the Metal FARP scene model. Only needed once; skip on subsequent
iterations unless you changed the plugin lua.

```
../CTLD/CTLD.lua
plugins/metal-farp/src/CTLD_metalFarpScene.lua
```

### Step 2 — Play the scene

```
plugins/metal-farp/tests/inject_scene.lua
```

The scene starts immediately. Watch the animation in-game using the timing
checkpoints below.

### Step 3 — If a problem is found: cleanup → fix → replay

1. Inject **`plugins/metal-farp/tests/cleanup.lua`** — destroys all spawned
   objects, leaves `uh1-1` intact. An on-screen message confirms the count.
2. Fix `plugins/metal-farp/src/CTLD_metalFarpScene.lua`.
3. Re-inject **both** setup files (Step 1) to reload the updated scene model.
4. Re-inject the scene script (Step 2).

Repeat until satisfied.

---

## Visual checkpoints

| t (approx.) | What you should see |
|-------------|---------------------|
| t+0 s       | Fuel truck, repair truck and the FARP tent covering them |
| t+0.5 s     | Tower Crane appears ~20 m to the right of the pad zone |
| t+5.5 s     | FG_small_Helipad_Under_Construction materialises under the crane |
| t+25.5 s    | Under-construction helipad disappears; finished FG_small_Helipad revealed |
| t+30.5 s    | Tower Crane disappears; ammo cargo and M92 light panel appear |
| t+35 s      | Windsock and carrier seaman appear; on-screen message "Metal FARP Deployment … Complete!" |

---

## Notes

- Positions (crane at 59 m / 20°, pads at 58 m / 0°) are tuned visually.
  Adjust `polar` values in `CTLD_metalFarpScene.lua` and iterate.
- `cleanup.lua` sweeps **all** coalitions and object categories — it is safe
  to use for any plugin, not just Metal FARP.
- The scene stocks the warehouse at t+35 s, 9.5 s after the finished helipad
  appears.
