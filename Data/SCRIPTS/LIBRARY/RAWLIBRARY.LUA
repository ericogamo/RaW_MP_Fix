-- Republic at War ScriptLibrary
--/////////////////////////////////////////////////////////////////////////////////////////////////
--
-- (C) Republic at War.
--
--
--  8888888b.                            888      888 d8b               
--	888   Y88b                           888      888 Y8P               
--	888    888                           888      888                   
--	888   d88P .d88b.  88888b.  888  888 88888b.  888 888  .d8888b      
--	8888888P" d8P  Y8b 888 "88b 888  888 888 "88b 888 888 d88P"         
--	888 T88b  88888888 888  888 888  888 888  888 888 888 888           
--	888  T88b Y8b.     888 d88P Y88b 888 888 d88P 888 888 Y88b.         
--	888   T88b "Y8888  88888P"   "Y88888 88888P"  888 888  "Y8888P      
--	                   888                                              
--	                   888                                              
--	                   888                                              
--
--
--	         888    
--	         888    
--	         888    
--	 8888b.  888888 
--	    "88b 888    
--	.d888888 888    
--	888  888 Y88b.  
--	"Y888888  "Y888 
--
--
--
--     
--	888       888                  
--	888   o   888                  
--	888  d8b  888                  
--	888 d888b 888  8888b.  888d888 
--	888d88888b888     "88b 888P"   
--	88888P Y88888 .d888888 888     
--	8888P   Y8888 888  888 888     
--	888P     Y888 "Y888888 888     
--
-- 		
--	Authors: Anakin, The Devangelion
--
--/////////////////////////////////////////////////////////////////////////////////////////////////
require("PGStoryMode")


RepL1 = {"Carrack", "Republic_light_frigate", "Republic_light_assault_cruiser", "CR90", "Pelta_Frigate"}	
wightRepL1 = {40, 60, 60, 40, 20}
csumRepL1 = {50, 100, 160, 200, 220}
totalSumRepL1 = 220
countRepL1 = 5

RepL2 = {"Rep_Acclamator_Assault_Ship", "Rep_Centax_Heavy_Frigate", "Pelta_Frigate", "Republic_Light_Cruiser", "Dreadnaught_Cruiser", "REP_Gladiator_Star_Destroyer"}	
wightRepL2 = {50, 40, 50 ,40, 40, 30}
csumRepL2 = {50, 90, 140, 180, 220, 250}
totalSumRepL2 = 250
countRepL2 = 6

RepL3 = {"REP_Gladiator_Star_Destroyer", "Dreadnaught_Cruiser", "Republic_Victory_Destroyer", "Venator", "Rothana_Destroyer", "Star_Destroyer", "Mandator_Super_Star_Destroyer"}	
wightRepL3 = {40, 60, 60, 60, 15, 15, 1}
csumRepL3 = {40, 100, 160, 220, 235, 250, 251}
totalSumRepL3 = 251
countRepL3 = 7


CisL1 = {"Hammer_Class_Picket", "Diamond_Cruiser", "Lupus_Missile_Frigate", "Cis_Patrol_Frigate", "Munificent_Frigate"}	
wightCisL1 = {20, 40, 60, 70, 10}
csumCisL1 = {20, 60, 120, 190, 200}
totalSumCisL1 = 200
countCisL1 = 5

CisL2 = {"Recusant_Frigate", "CIS_Carrier", "Munificent_Frigate", "Technounion_Frigate", "Wavecrest_Frigate", "Recalcitrant_Light_Cruiser", "Diamond_Cruiser"}	
wightCisL2 = {30, 50, 60 ,50, 20, 40, 20}
csumCisL2 = {30, 80, 140, 190, 210, 250, 270}
totalSumCisL2 = 270
countCisL2 = 7

CisL3 = {"TU_Ordance_Cruiser", "Providence_Class_Carrier", "CIS_Bulwark", "Wavecrest_Frigate", "Lucrehulk_Battleship", "Sabaoth_Destroyer", "Malevolence"}	
wightCisL3 = {40, 70, 50 ,40, 35, 15, 1}
csumCisL3 = {40, 110, 160, 200, 235, 250, 251}
totalSumCisL3 = 251
countCisL3 = 7


mandator = false
malevolence = false


-- Gets a specific Unit randomly but with weight from a list. 
-- Player: 1 = Republic, 2 = CIS
-- List: represents the level
function GetSpaceUnitFromList(player,list)
	if player == 1 then
		if list == 1 then
			unit =  GetUnitFrom(RepL1, countRepL1, csumRepL1, totalSumRepL1)
			return unit
		elseif list == 2 then
			unit = GetUnitFrom(RepL2, countRepL2, csumRepL2, totalSumRepL2)
			return unit
		elseif list == 3 then
			unit = GetUnitFrom(RepL3, countRepL3, csumRepL3, totalSumRepL3)
			return unit
		else
			return
		end
	elseif player == 2 then
		if list == 1 then
			unit = GetUnitFrom(CisL1, countCisL1, csumCisL1, totalSumCisL1)
			return unit
		elseif list == 2 then
			unit = GetUnitFrom(CisL2, countCisL2, csumCisL2, totalSumCisL2)
			return unit
		elseif list == 3 then
			unit = 	GetUnitFrom(CisL3, countCisL3, csumCisL3, totalSumCisL3)
			return unit
		else
			return
		end
	else
		return
	end



end


-- Gives the Unit back
-- list: name of list
-- count: how many untis are in the list
-- csum: list weights
-- totalsum: sum of weights
-- superRare: is there a unit that can only be once and is superrare (must be 200 weight)
function GetUnitFrom(list, count, csum, totalsum)
	local r = GameRandom(0, totalsum)
	local iteration = 1
	while iteration <= count do
		if csum[iteration] >= r then
			return Find_Object_Type(list[iteration])
		end
		iteration = iteration + 1
	end
	return Find_Object_Type(list[count])
end

-- Spawns and Hyperspaces in a unit at a given location
-- unitType: the unit to spawn (GameObject or string)
-- location: location where the unit gets spawned (GameObject)
-- faceDirection: the direction the unit hyperspaces in (GameObject)
-- player: the owner of the unit
function SpawnDisposableUnit(unitType, location, faceDirection, player)
	if not TestValid(location) or not TestValid(player) then
		return
	end
	if type(unitType) == "string" then
		unitType = Find_Object_Type(unitType)
	end
	if not unitType then
		return
	end
	local spawned = Spawn_Unit(unitType, location, player)
	if spawned and TestValid(spawned[1]) then
		local spawned_unit = spawned[1]
		if TestValid(faceDirection) then
			spawned_unit.Teleport_And_Face(faceDirection)
		end
		spawned_unit.Cinematic_Hyperspace_In(10)
	end
end

-- Function by MaxiM
-- Reissues move orders to air units with a target, letting air units have a higher speed
-- and prevents them from stopping over a unit
function Air_Unit_Recalculate_Movement(object)
    if not TestValid(object) then
        return
    end
    if object.Is_Category("Air") and object.Has_Attack_Target() then
        local attack_target = object.Get_Attack_Target() 
        if TestValid(attack_target) then
            object.Attack_Target(attack_target)
        end
    end
end

-- Calculates difficulty adjustment for AI scripts (MP-SAFE: uses synced owner difficulty, never Find_Player("local"))
function GetDifficultyAdjustment(ai_player)
	if Is_Multiplayer_Mode() then
		return 1
	end
	local target_player = ai_player
	if not TestValid(target_player) and TestValid(Object) then
		target_player = Object.Get_Owner()
	end
	if not TestValid(target_player) then
		return 1
	end
	local difficulty = target_player.Get_Difficulty()
	if difficulty == "Easy" then
		return 1.5
	elseif difficulty == "Normal" then
		return 1
	elseif difficulty == "Hard" then
		return 0.75
	end
	return 1
end

-- Processes a list of upgrades with randomized sleep times
-- upgrade_list: table of upgrades with sleep times and object types
-- difAdjustment: difficulty adjustment multiplier
-- basePosition: where to spawn upgrades
-- basePlayer: owner of the upgrades
function ProcessUpgradeSchedule(upgrade_schedule, difAdjustment, basePosition, basePlayer)
	for sched_idx = 1, table.getn(upgrade_schedule) do
		if not TestValid(Object) or not TestValid(basePlayer) then
			ScriptExit()
		end
		local entry = upgrade_schedule[sched_idx]
		
		-- Deterministic copy of valid upgrade types (no pairs() over sparse tables)
		local upgrades = {}
		local entry_count = table.getn(entry.Upgrades)
		for u_idx = 1, entry_count do
			local u = entry.Upgrades[u_idx]
			if u ~= nil then
				table.insert(upgrades, u)
			end
		end
		
		-- Synced Fisher-Yates Shuffle
		for shuf_i = table.getn(upgrades), 2, -1 do
			local j = GameRandom(1, shuf_i)
			upgrades[shuf_i], upgrades[j] = upgrades[j], upgrades[shuf_i]
		end

		for upg_i = 1, table.getn(upgrades) do
			if not TestValid(Object) or not TestValid(basePlayer) then
				ScriptExit()
			end
			local upgradeType = upgrades[upg_i]
			local cost = upgradeType.Get_Tactical_Build_Cost()
			if basePlayer.Get_Credits() >= cost then
				DebugMessage("%s -- Spawning upgrade %s (Cost: %d) for player %s", tostring(Script), upgradeType.Get_Name(), cost, basePlayer.Get_Name())
				Create_Generic_Object(upgradeType, Object.Get_Position(), basePlayer)
				
				local waitTime = (entry.WaitTime * difAdjustment) + GameRandom(-30, 30)
				if waitTime < 1 then
					waitTime = 1
				end
				DebugMessage("%s -- Waiting %d seconds before next upgrade", tostring(Script), waitTime)
				Sleep(waitTime)
			else
				DebugMessage("%s -- Terminating station upgrade AI: player %s has %d credits, but %s costs %d", tostring(Script), basePlayer.Get_Name(), basePlayer.Get_Credits(), upgradeType.Get_Name(), cost)
				ScriptExit()
			end
		end
	end
end

CIS_STATION_UPGRADE_CONFIG = {
	player_name = "Rebel",
	upgrade_names = {
		Engines1 = "CS_Enhanced_Engines_L1_Upgrade",
		Engines2 = "CS_Enhanced_Engines_L2_Upgrade",
		Engines3 = "CS_Enhanced_Engines_L3_Upgrade",
		Armor1 = "CS_Reinforced_Armor_L1_Upgrade",
		Armor2 = "CS_Reinforced_Armor_L2_Upgrade",
		Defense1 = "CS_Improved_Defenses_L1_Upgrade",
		Defense2 = "CS_Improved_Defenses_L2_Upgrade",
		Defense3 = "CS_Improved_Defenses_L3_Upgrade",
		Weapons1 = "CS_Improved_Weapons_L1_Upgrade",
		Weapons2 = "CS_Improved_Weapons_L2_Upgrade",
		Weapons3 = "CS_Improved_Weapons_L3_Upgrade",
		Bombs1 = "CS_Improved_Bombs_L1_Upgrade",
		Bombs2 = "CS_Improved_Bombs_L2_Upgrade",
		Garrison1 = "CS_More_Garrisons_L1_Upgrade",
		Garrison2 = "CS_More_Garrisons_L2_Upgrade",
		Garrison3 = "CS_More_Garrisons_L3_Upgrade"
	},
	get_schedule = function(upgrades, baseLevel)
		if baseLevel == 1 or baseLevel == 2 then
			return {
				{WaitTime = 60, Upgrades = {upgrades.Engines1, upgrades.Armor1, upgrades.Defense1}},
				{WaitTime = 60, Upgrades = {upgrades.Garrison1, upgrades.Weapons1, upgrades.Bombs1}},
				{WaitTime = 90, Upgrades = {upgrades.Garrison2}}
			}
		elseif baseLevel == 3 then
			return {
				{WaitTime = 60, Upgrades = {upgrades.Engines1, upgrades.Armor1, upgrades.Defense1}},
				{WaitTime = 60, Upgrades = {upgrades.Garrison1, upgrades.Weapons1, upgrades.Bombs1}},
				{WaitTime = 80, Upgrades = {upgrades.Engines2, upgrades.Defense2}},
				{WaitTime = 80, Upgrades = {upgrades.Garrison2, upgrades.Weapons2}}
			}
		elseif baseLevel == 4 then
			return {
				{WaitTime = 60, Upgrades = {upgrades.Engines1, upgrades.Armor1, upgrades.Defense1}},
				{WaitTime = 60, Upgrades = {upgrades.Garrison1, upgrades.Weapons1, upgrades.Bombs1}},
				{WaitTime = 90, Upgrades = {upgrades.Engines2, upgrades.Defense2}},
				{WaitTime = 90, Upgrades = {upgrades.Garrison2, upgrades.Weapons2}},
				{WaitTime = 200, Upgrades = {upgrades.Garrison3}}
			}
		elseif baseLevel == 5 then
			return {
				{WaitTime = 60, Upgrades = {upgrades.Engines1, upgrades.Armor1, upgrades.Defense1}},
				{WaitTime = 60, Upgrades = {upgrades.Garrison1, upgrades.Weapons1, upgrades.Bombs1}},
				{WaitTime = 90, Upgrades = {upgrades.Engines2, upgrades.Defense2}},
				{WaitTime = 90, Upgrades = {upgrades.Garrison2, upgrades.Weapons2}},
				{WaitTime = 125, Upgrades = {upgrades.Engines3, upgrades.Armor2, upgrades.Defense3}},
				{WaitTime = 125, Upgrades = {upgrades.Garrison3, upgrades.Weapons3, upgrades.Bombs2}}
			}
		end
	end
}

REP_STATION_UPGRADE_CONFIG = {
	player_name = "Empire",
	upgrade_names = {
		Shields1 = "RS_Enhanced_Shielding_L1_Upgrade",
		Shields2 = "RS_Enhanced_Shielding_L2_Upgrade",
		Shields3 = "RS_Enhanced_Shielding_L3_Upgrade",
		Armor1 = "RS_Reinforced_Armor_L1_Upgrade",
		Armor2 = "RS_Reinforced_Armor_L2_Upgrade",
		Armor3 = "RS_Reinforced_Armor_L3_Upgrade",
		Defense1 = "RS_Improved_Defenses_L1_Upgrade",
		Defense2 = "RS_Improved_Defenses_L2_Upgrade",
		Defense3 = "RS_Improved_Defenses_L3_Upgrade",
		Weapons1 = "RS_Improved_Weapons_L1_Upgrade",
		Weapons2 = "RS_Improved_Weapons_L2_Upgrade",
		Weapons3 = "RS_Improved_Weapons_L3_Upgrade",
		Bombs1 = "RS_Improved_Bombs_L1_Upgrade",
		Bombs2 = "RS_Improved_Bombs_L2_Upgrade",
		Garrison1 = "RS_More_Garrisons_L1_Upgrade",
		Garrison2 = "RS_More_Garrisons_L2_Upgrade",
		Garrison3 = "RS_More_Garrisons_L3_Upgrade"
	},
	get_schedule = function(upgrades, baseLevel)
		if baseLevel == 1 or baseLevel == 2 then
			return {
				{WaitTime = 60, Upgrades = {upgrades.Shields1, upgrades.Armor1, upgrades.Defense1}},
				{WaitTime = 60, Upgrades = {upgrades.Garrison1, upgrades.Weapons1, upgrades.Bombs1}},
				{WaitTime = 90, Upgrades = {upgrades.Garrison2}}
			}
		elseif baseLevel == 3 then
			return {
				{WaitTime = 60, Upgrades = {upgrades.Shields1, upgrades.Armor1, upgrades.Defense1}},
				{WaitTime = 60, Upgrades = {upgrades.Garrison1, upgrades.Weapons1, upgrades.Bombs1}},
				{WaitTime = 80, Upgrades = {upgrades.Armor2, upgrades.Shields2, upgrades.Defense2}},
				{WaitTime = 80, Upgrades = {upgrades.Garrison2, upgrades.Weapons2}}
			}
		elseif baseLevel == 4 then
			return {
				{WaitTime = 60, Upgrades = {upgrades.Shields1, upgrades.Armor1, upgrades.Defense1}},
				{WaitTime = 60, Upgrades = {upgrades.Garrison1, upgrades.Weapons1, upgrades.Bombs1}},
				{WaitTime = 90, Upgrades = {upgrades.Armor2, upgrades.Shields2, upgrades.Defense2}},
				{WaitTime = 90, Upgrades = {upgrades.Garrison2, upgrades.Weapons2}},
				{WaitTime = 200, Upgrades = {upgrades.Garrison3}}
			}
		elseif baseLevel == 5 then
			return {
				{WaitTime = 60, Upgrades = {upgrades.Shields1, upgrades.Armor1, upgrades.Defense1}},
				{WaitTime = 60, Upgrades = {upgrades.Garrison1, upgrades.Weapons1, upgrades.Bombs1}},
				{WaitTime = 90, Upgrades = {upgrades.Armor2, upgrades.Shields2, upgrades.Defense2}},
				{WaitTime = 90, Upgrades = {upgrades.Garrison2, upgrades.Weapons2}},
				{WaitTime = 125, Upgrades = {upgrades.Shields3, upgrades.Armor3, upgrades.Defense3}},
				{WaitTime = 125, Upgrades = {upgrades.Garrison3, upgrades.Weapons3, upgrades.Bombs2}}
			}
		end
	end
}

-- Generalized function for running station upgrade AI
-- config: table containing faction-specific data (player_name, upgrade_names)
function RunStationUpgradeAI(config)
	if not TestValid(Object) then
		ScriptExit()
	end
	local basePlayer = Object.Get_Owner()
	if not TestValid(basePlayer) or basePlayer.Is_Human() then
		ScriptExit()
	end
	-- Never run GC free-upgrade script in Multiplayer or Skirmish (Skirmish AI buys its own upgrades via PurchaseSpaceUpgradesGeneric)
	if Is_Multiplayer_Mode() or (EvaluatePerception("Is_Skirmish_Mode", basePlayer) == 1) then
		ScriptExit()
	end
	local difAdjustment = GetDifficultyAdjustment(basePlayer)
	local baseLevel = Object.Get_Type().Get_Base_Level()
	local basePosition = Object.Get_Position()
	
	DebugMessage("%s -- Initializing station upgrade AI for player %s, base level %d, difficulty adjustment %.2f", tostring(Script), basePlayer.Get_Name(), baseLevel, difAdjustment)

	-- Dynamically resolve upgrade names to object types
	local upgrades = {}
	for key, name in pairs(config.upgrade_names) do
		upgrades[key] = Find_Object_Type(name)
	end

	local upgrade_schedule = config.get_schedule(upgrades, baseLevel)

	if upgrade_schedule then
		ProcessUpgradeSchedule(upgrade_schedule, difAdjustment, basePosition, basePlayer)
	else
		DebugMessage("%s -- No upgrade schedule found for base level %d", tostring(Script), baseLevel)
	end

	DebugMessage("%s -- Station upgrade AI completed successfully", tostring(Script))
	ScriptExit()
end