# 🚗 NPK Trunks

A trunk system for FiveM servers by NPK Studios. Players can hide in a car trunk, and put dead or handcuffed players into it or pull them out. Whoever is in the trunk rides along with the car and can look around it with a free camera.

📖 **Documentation:** [docs.npkstudios.pl/fivem/npk-trunks](https://docs.npkstudios.pl/fivem/npk-trunks)
💬 **Discord / Support:** [Join us](https://discord.gg/npkstudios)

## ✨ Features

- Get in and out of the trunk through your target resource
- Put dead or handcuffed players into a trunk and pull them out
- Free camera around the car that stops at walls and the ground, or a fixed camera behind the car
- Ready-made positions for 299 vehicle models
- In-game position editor for admins, for adding your own cars
- The player drops out when the car is destroyed, sinks or gets too far away
- Configurable progress bars and list of keys allowed in the trunk
- State bags and events for other scripts
- 20 languages
- No database and no items

## 🔧 Requirements

| Resource | Purpose |
|---|---|
| FiveM server 5848 or newer | required by `fxmanifest.lua` |
| OneSync | server-side vehicles and state bags |
| `ox_lib` | commands and translations |
| `npk-bridge` | target, progress bars, notifications, callbacks, animations |
| Target | any target supported by `npk-bridge` (`ox_target`, `qb-target`, ...) |

## 📦 Installation

1. Download the latest version and put the `npk-trunks` folder into your server's `resources/` directory. Keep the folder name.
2. Add to `server.cfg`, after your target resource:

```cfg
ensure ox_lib
ensure npk-bridge
ensure npk-trunks
```

3. Adjust `shared/config.lua` and restart the server.

The UI is already built in `web/dist`, so there is nothing to compile.

## ⌨️ Commands

| Command | Access | Description |
|---|---|---|
| `/trunk_leave` | `Config.AdminGroups` | emergency exit from the trunk for the admin who typed it |
| `/trunk_create` | `Config.AdminGroups`, only with `Config.DevMode = true` | position editor for the nearest car |

Players can only get into models listed in `modules/offsets/server.lua`. Back that file up before you save anything in the editor, because saving rewrites it. Keep `DevMode = false` on a production server.

## 🔌 Integration

| State bag | Value |
|---|---|
| `Player(id).state.InTrunk` | network ID of the car, or `nil` |
| `Entity(vehicle).state.Trunk` | server ID of the player in the trunk, or `nil` |

Your death and handcuff scripts have to set these states:

- dead: player state bags `isDead` and `Dead` set to `true`
- handcuffed: player state bag `Cuffed` set to `true` and the native `SetEnableHandcuffs(ped, true)`

Pull a player out of the trunk from the server:

```lua
TriggerClientEvent('npk-trunks:forceExit', playerId)
```

## 🌍 Languages

Set `Config.Language` in `shared/config.lua`. Available: `ar`, `bg`, `cs`, `de`, `en`, `es`, `fr`, `hu`, `it`, `ja`, `ko`, `nl`, `pl`, `pt`, `ro`, `ru`, `sv`, `tr`, `uk`, `zh`.

To add a language, copy `locales/en.json`, translate the values and keep the keys.

## 🛠️ Building the UI

Only needed if you change the files in `web/src`:

```bash
cd web
npm install
npm run build
```

## 🆘 Support

Jump on our Discord: https://discord.gg/npkstudios

Full configuration guide, position editor and integration: https://docs.npkstudios.pl/fivem/npk-trunks

## 📄 License

Released under the MIT License, see [LICENSE](LICENSE). The UI in `web/` has its own MIT notice in [web/LICENSE](web/LICENSE).

---

Made with ❤️ by NPK Studios
