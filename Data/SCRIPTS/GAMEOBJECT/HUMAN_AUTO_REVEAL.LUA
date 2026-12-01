-- Republic at War Map AutoReveal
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
-- 	Author: Anakin_Sklavenwalker
--
--/////////////////////////////////////////////////////////////////////////////////////////////////
require("PGStateMachine")
require("PGSpawnUnits")

function Definitions()
		DebugMessage("%s -- In Definitions", tostring(Script))
		
		ServiceRate = 2

        Define_State("State_Init", State_Init)	
		Define_State("State_Reveal_Space", State_Reveal_Space)
		Define_State("State_Reveal_Land", State_Reveal_Land)
		player = nil
		enemy = nil
		
		land_structure_ignore_list = {"Secondary_Abandoned_Turbolaser_Tower", "Secondary_Abandoned_Heavy_Turbolaser_Tower", "Secondary_Abandoned_Sensor", "SKIRMISH_BUILD_PAD"}
		
		enemy_unit_list = {}
		unit_count = 0
end

function State_Init(message)
	if message == OnEnter then
		if Is_Multiplayer_Mode() then
			ScriptExit()
		end		
		if Get_Game_Mode() == "Land" then
			Set_Players(0)
			
			if UnderworldAsEnemy() then
				enemy = Find_Player("Underworld")
			end
			
			Sleep(30) -- give it some time.
			Set_Next_State("State_Reveal_Land")
		end
		if Get_Game_Mode() == "Space" then
			Set_Players(7)
					
			if UnderworldAsEnemy() then
				enemy = Find_Player("Underworld")
			end
				
			Sleep(30) -- give it some time.
			Set_Next_State("State_Reveal_Space")
		end
	end
end


function State_Reveal_Land(message)
	if message == OnUpdate then
		enemy_unit_list = Find_All_Objects_Of_Type(enemy)
		if not Has_Reveal_Restrict_Units_Land(enemy_unit_list) then -- Check if we all restriction about Unit-Types are clear
			if unit_count <= 4 then
				-- Game_Message("AI_REVEALED_BY_SCRIPT")
				FogOfWar.Reveal_All(player)
			end
		end
	end		
end

function State_Reveal_Space(message)
	if message == OnUpdate then	
		enemy_unit_list = Find_All_Objects_Of_Type(enemy)
		if not Has_Reveal_Restrict_Units_Space(enemy_unit_list) then -- Check if we all restriction about Unit-Types are clear
			if unit_count <= 10 then
				-- Game_Message("AI_REVEALED_BY_SCRIPT")
				FogOfWar.Reveal_All(player)
			end
		end
	end		
end

function Set_Players(sleeptime)

	Sleep(sleeptime)

	minEmpDistance = nil
	minRebDistance = nil
	
	local emp = Find_Player("Empire")
	local reb = Find_Player("Rebel")
	if not TestValid(Object) or not TestValid(emp) or not TestValid(reb) then
		ScriptExit()
	end
	closest_unit_empire = Find_Nearest(Object, emp, true)
	closest_unit_rebel = Find_Nearest(Object, reb, true)
	if not TestValid(closest_unit_empire) or not TestValid(closest_unit_rebel) then
		ScriptExit()
	end
	minEmpDistance = Object.Get_Distance(closest_unit_empire)
	minRebDistance = Object.Get_Distance(closest_unit_rebel)
		
	--Empire is attacker
	if minEmpDistance < minRebDistance then	
		-- if closest_unit is Human then Republic is Human and Attacker
		if Find_Player("Empire").Is_Human() then
			player = Find_Player("Empire")
			-- Game_Message("AI_GAR_Human_Attack")
		else
			player = Find_Player("Rebel")
			-- Game_Message("AI_GAR_AI_Attack")
		end
		enemy = player.Get_Enemy()
	else
		if Find_Player("Rebel").Is_Human() then
			player = Find_Player("Rebel")
			-- Game_Message("AI_CIS_Human_Attack")
		else
			player = Find_Player("Empire")
			-- Game_Message("AI_CIS_AI_Attack")
		end
		enemy = player.Get_Enemy()
	end
end

-- Do not reveal if the enemy still has:
-- Structures (excluded: any turrets, any secondary_)
-- An Hero-Unit
-- Also counts how many relevant Units are on the filed
function Has_Reveal_Restrict_Units_Land(unit_list)

	temp_parent = nil
	unit_count = 0
	for i, unit in pairs(unit_list) do
		if not unit.Is_Category("AutoRevealIgnore") then
			--Define Rules which units prevent for revealing
			if unit.Is_Category("Structure") or unit.Is_Category("LandHero") then
				return true
			end
			
			--fill the relevant UnitCount Variable
			if unit.Is_Category("Vehicle") then
				unit_count = unit_count + 2
			end
			
			if unit.Is_Category("Infantry") then
				if TestValid(unit.Get_Parent_Object()) then
					if temp_parent ~= unit.Get_Parent_Object() then
						temp_parent = unit.Get_Parent_Object()
						unit_count = unit_count + 1
					end	
				end
			end
		end
	end
	return false
end

function Has_Reveal_Restrict_Units_Space(unit_list)
	unit_count = 0
	if table.getn(unit_list) == 0 then
		return false
	end
	for i, unit in pairs(unit_list) do
		if not unit.Is_Category("AutoRevealIgnore") then
			--Define Rules which units prevent for revealing
						
			if unit.Is_Category("Hero") or unit.Is_Category("SpaceHero") or unit.Is_Category("Capital") or unit.Is_Category("Super") then
				return true
			end
			
			--fill the relevant UnitCount Variable
			if unit.Is_Category("Frigate") then
				unit_count = unit_count + 2
			end
			if unit.Is_Category("Corvette") then
				unit_count = unit_count + 1
			end
		end
	end
	return false
end

function UnderworldAsEnemy()
	hostile_units = Find_All_Objects_Of_Type(Find_Player("Underworld"))
	count = 0
	for i, unit in pairs(hostile_units) do
		count = count + 1 
	end	
	
	if count > 0 then
		return true
	end	
	return false
end