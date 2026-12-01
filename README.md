# Republic at War (v1.5.5) — Multiplayer Skirmish Stability Fix (`RaW_MP_Fix`)

Eine leichtgewichtige Override-Submod (~2,4 MB) für **Star Wars: Empire at War – Forces of Corruption** + **Republic at War v1.5.5 (Shadows of Deception)** (Steam Workshop ID `1129810972`), die Multiplayer-Skirmish-Desyncs (Out-of-Sync / OOS), Lua-Abstürze, fehlerhafte MP-Maps und kaputte KI-/XML-Definitionen behebt — **ohne Originaldateien zu überschreiben**.

> **English quick summary**: Lightweight override submod for *Republic at War v1.5.5* (`STEAMMOD=1129810972`) fixing Multiplayer Skirmish Out-of-Sync (OOS) errors, Lua 5.0 runtime crashes, broken MP maps, AI TaskForces, and XML asset references.

---

## Installation & Start (muss bei ALLEN Mitspielern identisch sein!)

### Option A — Fertiges ZIP aus den GitHub Releases (empfohlen)
1. Lade `RaW_MP_Fix_v1.0.0.zip` unter **Releases** herunter.
2. Entpacke den Ordner `RaW_MP_Fix` bei **allen Mitspielern** nach:
   ```text
   <SteamLibrary>\steamapps\common\Star Wars Empire at War\corruption\Mods\RaW_MP_Fix
   ```
   *(Prüfe, dass direkt darin `Data\`, `modinfo.json` und `Start_RaW_MP_Fix.bat` liegen — nicht doppelt verschachtelt wie `RaW_MP_Fix\RaW_MP_Fix`!)*

### Option B — Direkt per Git klonen
```powershell
cd "<SteamLibrary>\steamapps\common\Star Wars Empire at War\corruption\Mods"
git clone https://github.com/ericogamo/RaW_MP_Fix.git
```

### Starten über Steam (empfohlen)
1. In Steam: Rechtsklick auf **Star Wars: Empire at War - Gold Pack** → **Eigenschaften** → **Startoptionen**
2. Exakt folgende Zeile eintragen:
   ```text
   MODPATH=Mods\RaW_MP_Fix STEAMMOD=1129810972
   ```
   > **Wichtig**: `MODPATH=Mods\RaW_MP_Fix` **muss links** vor `STEAMMOD=1129810972` stehen, damit die Fixes die Basis-Mod überschreiben!
3. Spiel starten und **Forces of Corruption** wählen (oder alternativ `Start_RaW_MP_Fix.bat` nutzen, solange Steam im Hintergrund läuft).

---

## Behobene Fehler (v1.0.0)

### 1. Hauptursache für Space-Skirmish-Desyncs (OOS)
- **Geerbtes GC-Upgrade-Skript auf allen 10 Skirmish-Sternenbasen**: `Skirmish_Rebel_Star_Base_1..5` & `Skirmish_Empire_Star_Base_1..5` erbten über `<Variant_Of_Existing_Type>` das Galactic-Conquest-Skript `AI_*_STATION_UPGRADES`. Dieses rief `Find_Player("local").Get_Difficulty()` auf (client-abhängig → OOS), nutzte hardcoded `Find_Player("Rebel")`/`Find_Player("Empire")` (bricht 2v2 / Mirror-Matches) und lief doppelt zur Skirmish-KI.
  - **Fix**: Alle 10 Skirmish-Starbases per `<Lua_Script/>` entkoppelt (`Starbases_Cis.xml`, `Starbases_Republic.xml`); `RAWLIBRARY.LUA` und `AI_*_STATION_UPGRADES.lua` MP-sicher gemacht (`Is_Multiplayer_Mode()`, `Object.Get_Owner()`, deterministische Schleifen, `Bombs2`-Tippfehler behoben).
- **Z-Layering-Overhead & Thread-Leaks**:
  - `ObjectScript_GenericSpace.lua` beendet sich nun nach dem Z-Layering sauber per `ScriptExit()` statt 50–100+ Lua-Threads dauerhaft offen zu lassen.
  - `LayerZDummy.xml` von `UNIT_AI`, `TARGETING`, `REVEAL`, `AI_Combat_Power=1250` und `Has_Space_Evaluator=True` befreit; Nil-Guards in `liblayerz.lua`.

### 2. Multiplayer-Map-Fixes (alle 49 MP-Maps geprüft)
- **`_MP_LAND_KESSEL_MINES.TED`**: Fehlendes Vanilla-Objekt `UMP_Interface_Node` (`0x8d5c72cc`) in `Props_story.xml` wiederhergestellt (**0 unaufgelöste CRCs über alle 27.634 Objekte auf 49 MP-Maps**).
- **`_MP_LAND_TATOOINE.TED`**: Altes E3-2005-Demoskript (`Sandcrawler.lua`) im MP deaktiviert (verhindert `nil`-Marker-Crash).
- **`_MP_LAND_DROID_FOUNDRY.TED`**: Singleplayer-Story-Skript (`Um02_droidcrate.lua`) im MP deaktiviert.
- **`_MP_SPACE_CORUSCANT.TED`**: `TASKED_1.LUA`–`TASKED_12.LUA` mit `TestValid`-Guards für fehlende Wegpunkte abgesichert.

### 3. Lua-5.0-Abstürze, Hardcoded-Fraktionen & Taktik-KI (64 Skripte)
- **Sofortige Nil-Table-Crashes behoben**: `OBJECTSCRIPT_INVISIBLE_HAND.LUA`, `HAVOCFIGHTER.LUA`, `KITFISTO.LUA`, `Objectscript_missileshield.lua`, `Objectscript_pointdefense.lua`.
- **Owner- & `TestValid`-Fixes**: `SUPPLYSHIP.LUA`, `MALEVOLENCE.LUA`, `FF_MALEVOLENCE.LUA`, `GARRISON_CIS_L1..L3.LUA`, `GARRISON_REP_L1..L3.LUA`, `GRAVITY.LUA`, `GAIN_HEALTH.LUA`, `SPACEMINE.LUA`, `OBJECTSCRIPT_REMOTEBOMB.LUA`, `HUMAN_AUTO_REVEAL.LUA`, `DEATHPENALTY*.LUA`, `ObjectScript_Brace.lua`, `Objectscript_StabilityFire.lua`, `ObjectScript_SystemControl.lua`, `Interdictor.lua`, `Objectscript_silri.lua`, `Secondaryheavyfactory.lua`, `Secondaryminingfacility.lua`, `Proximityspawntrigger*.lua`, `CODY.LUA`, `PLOKOONPLAN.LUA`, `BOBAFETTPLAN.LUA`.
- **Taktik-KI & FreeStore**: Syntax-/TaskForce-Fehler und aktive `MessageBox()`-Aufrufe behoben in `TACTICALMULTIPLAYERBUILDLANDUNITSGENERIC.LUA`, `TACTICALMULTIPLAYERBUILDSPACEUNITSGENERIC.LUA`, `DESTROYSTRUCTURE.LUA`, `DESTROYTURBOLASER.LUA`, `PALPATINEMANAGER.LUA`, `BOBAFETTFLAMEINFANTRY.LUA`, `DROIDS.LUA`, `Bombingrun.lua` (`Get_Force_Count()`), `Buildrefineryspace.lua`, `SPACEARTILLERY.LUA`, `GROUNDTOSPACEDAMAGE.LUA`, `Busytacticalfreestore.lua`.

### 4. XML- & Asset-Fixes (18 XML-Dateien)
- `Hardpoints_Republic_Space.xml`: fehlendes `Proj_DUMMY_BONE` → `Proj_Dummy`, ungültige `Cruiser`-Inaccuracy-Einträge entfernt.
- `SpecialStructures_Production.xml`: nicht existierendes `Field_Com_Republic_P1_Team` → `Field_Com_Empire_Team`.
- `Projectiles.xml`, `Units_space_republic_rothana_destroyer.xml`, `Units_land_cis_bx_commando.xml`, `Units_land_republic_104th_battalion.xml`, `Units_land_cis_umbaran_hovertank.xml`, `IndigenousGroundUnits.xml`: `.ALO`-Modell-Tippfehler behoben.
- `Units_land_cis_octuptarra_utapau.xml`: doppelten Death-Clone-Namen behoben (`DC_Octuptarra_Utapau_01`).
- `Arms_Dealer_Special_Units.xml`: ungültige Armor-/Damage-Typen auf gültige `GameConstants.xml`-Typen (`Armor_Vehicle`, `Damage_Wampa`) korrigiert.
- Fehlende Kommas in `<Company_Units>` (`IndigenousGroundCompanies.xml`, `Units_land_Pirates.xml`, `Units_land_Hutt_Faction.xml`, `Units_land_Corp_Sector_Faction.xml`, `Units_land_cis_umbaran_hovertank.xml`) korrigiert.

---

## Hinweise für Desync-freie MP-Matches
- Alle Spieler müssen **exakt dieselbe Version** von Republic at War (`1129810972`) und `RaW_MP_Fix` geladen haben.
- Keine losen Restdateien anderer Mods in `corruption\Data\XML` oder `corruption\Data\Scripts`.

## Credits
- Basis-Mod: **Republic at War Team** (Steam Workshop `1129810972`)
- Spiel & Engine: **Petroglyph Games / LucasArts** (*Star Wars: Empire at War – Forces of Corruption*)
- Dieses Repository enthält ausschließlich gepatchte Override-Konfigurations- und Skriptdateien als nicht-kommerzielle Community-Submod.
