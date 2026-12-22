# Outpost: Zombie Survival Tycoon

**Simulator + Tycoon + Survival** жанрларын біріктіретін Rojo-негізделген Roblox ойыны.

## Жоба құрылымы

- `default.project.json` — Rojo конфигурациясы (`ServerStorage/AssetTemplates` папкасымен бірге)
- `src/ReplicatedStorage/Shared/`
  - `GameConfig.luau` — барлық баланс (құралдар, ғимараттар, турельдер, зомби толқындары, rebirth)
  - `AssetConfig.luau` — 3D модельдер каталогы (Studio шаблоны немесе Creator Store `AssetId`)
  - `AssetRegistry.luau` — 3D модельдерді автоматты түрде жүктейтін жүйе
  - `ProceduralFallbacks.luau` — дайын модель қойылмаған кезде бірден іске қосылатын временный 3D модельдер
  - `UITheme.luau` — UI түстері мен шрифттері
- `src/ServerScriptService/`
  - `GameServer.server.luau` — негізгі сервер (RemoteEvents, дүкен, пассив табыс, rebirth)
  - `DataManager.luau` — DataStore сақтау және leaderstats
  - `WorldBuilder.luau` — карта, 8 база учаскесі (plots), ресурс нүктелері
  - `ResourceManager.luau` — ағаш пен металл жинау (`ProximityPrompt` + respawn)
  - `WaveManager.luau` — Күн/Ымырт/Түн циклі, зомби толқындары, турельдердің автоматты атуы
- `src/StarterPlayer/StarterPlayerScripts/`
  - `ClientMain.client.luau` — HUD, толқын таймері, құрылыс/жақсарту/rebirth терезесі

## Сапалы 3D модельдерді қалай қосу керек? (Код жазбай!)

1. **Ең оңай тәсіл (`ServerStorage/AssetTemplates`):**
   - Roblox Studio-да **Creator Store / Toolbox**-тан өзіңізге ұнаған сапалы 3D модельді тауып алыңыз.
   - Оны `ServerStorage/AssetTemplates` папкасының ішіне салып, `AssetConfig.luau` файлындағы атпен атаңыз (мысалы: `Turret_Sentry`, `Zombie_Walker`, `Node_Tree`, `Outpost_Core`, `Building_CommandBunker`).
   - Ойын автоматты түрде сіздің 3D моделіңізді қолданады!
2. **Екінші тәсіл (`assetId`):**
   - `src/ReplicatedStorage/Shared/AssetConfig.luau` файлын ашып, қажетті элементтің `assetId = nil` орнына Creator Store ID нөмірін жазыңыз.

## Іске қосу (Rojo)

```bash
rojo build -o Outpost_ZombieSurvivalTycoon.rbxl
# немесе Studio-мен тікелей синхрондау:
rojo serve
```
