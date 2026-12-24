# 🕶️🚐 VInished

*They came in a van. He vanished.*

![VInished in game](https://raw.githubusercontent.com/Schrubbdiwupp/VInished/main/media/screenshot-1.webp)

**A ban with style for [VI:MP](https://vimp.app) servers (GTA VI multiplayer).**
When an admin bans someone, a van rolls up behind them, two men in suits walk over – *"You there! Come with us. Now."* –
the screen goes black, the player finds himself in the back of the van, it drives off, and a big **PICKED UP** card
shows the reason and the duration. Then the server bans them with VI:MP's **built-in `ban`**.

No own ban database: bans live where VI:MP keeps them (`bans.json`), so `unban` and `banlist` keep working as usual.

## Commands

| Command | Who | What |
|---|---|---|
| `/vinish <player id> <minutes> <reason>` | admins | The scene, then the ban. `0` minutes = permanent. Also works from the server console. |
| `/vinishtest [player id]` | admins | Only the scene, **no ban**. Without an id: on yourself. You end up where you stood. |
| `unban <identifier\|#n>` / `banlist` | admins | VI:MP's own commands, unchanged. |

## Install

**From the VI:MP launcher / [resources.vimp.app](https://resources.vimp.app):** install it, then add the `add_ace` line below to `server.cfg` yourself – the resource needs it to call `ban`.

**By hand:**

1. Copy the folder `vinished` into your server's `resources`.
2. Add to `server.cfg`:
   ```cfg
   ensure vinished
   add_ace resource.vinished command.ban allow
   ```
   The second line lets the resource call VI:MP's `ban`. Admins need `command.ban` (VI:MP's default admin setup has it).
3. Restart the server.

> ⚠️ VI:MP's `server.cfg` does not accept comments **behind** a command (`add_principal … group.admin  # me` is
> silently ignored). Put comments on their own line.

## Settings (`config.lua`)

| Key | Default | Meaning |
|---|---|---|
| `Config.Permission` | `command.ban` | ACE object for `/vinish` and `/vinishtest` |
| `Config.MaxSceneSeconds` | `20` | The ban happens after this many seconds **at the latest**, scene or not |
| `Config.Vans` | Speedo, Burrito, Granger | 64-bit model keys, the first that spawns is used |
| `Config.Agents` | `cs_hitman`, … | Model names of the men in suits |
| `Config.Language` | `auto` | `auto` (German for a German game, else English), `de`, `en` |
| `Config.Texts` | EN + DE | All texts on screen |

## Good to know

- **The show is a bonus, the ban is not.** The server bans after `MaxSceneSeconds` no matter what – also when the
  player leaves during the scene or a modified client skips it.
- **Only the banned player sees the van.** VI:MP does not share NPCs between players; the others just see them vanish.
- **VI:MP 0.3.8 has no `DoScreenFadeOut/In` and no `SetVehicleColours`.** The black screen is drawn by the resource's
  own page; the van keeps the colour the game gives it (a bright yellow men-in-black van has its charm).
- Anything the game build cannot do is reported in the server log (`[vinished] <player> reports: …`).
- Tested on VI:MP **0.3.8-beta.1**.

## Credits

Made by **Schrubbdiwupp & TARS** 🐾 – a human and his artificial personality, part of the Klappkatz family.
MIT licensed: use it, change it, ship it – just keep the names in.

---

### Kurz auf Deutsch

Bann mit Show für VI:MP: Ein Van holt den Spieler ab, Männer in Anzügen, Schwarzbild, Fahrt, „ABGEHOLT“ – danach
das eingebaute `ban` von VI:MP. Befehle: `/vinish <ID> <Minuten|0> <Grund>`, `/vinishtest [ID]` (nur Show, kein Bann).
Einbau: Ordner nach `resources`, in die `server.cfg` `ensure vinished` und `add_ace resource.vinished command.ban allow`.
Texte auf dem Bildschirm automatisch Deutsch oder Englisch.

*Schrubbdiwupp & TARS – Miau!* 🐾
