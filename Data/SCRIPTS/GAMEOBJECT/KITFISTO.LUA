-- KitFisto Ability Code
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
-- Original Author: Petroglyph
-- 			Author: Anakin_Sklavenwalker
--
--/////////////////////////////////////////////////////////////////////////////////////////////////
require("HeroPlanAttach")
require("PGStateMachine")

function Definitions()
	DebugMessage("%s -- In Definitions", tostring(Script))

	-- only join plans that meet our expense requirements.
	MinPlanAttachCost = 5000
	MaxPlanAttachCost = 0

	-- Commander hit list.
	Attack_Ability_Type_Names = { 
		"Infantry",	-- Attack these types.
		"Darth_Team" ,"Jango_Fett_Team" 				-- Stay away from these types.
	}
	Attack_Ability_Weights = { 
		10,   				-- attack type weights.
		BAD_WEIGHT, BAD_WEIGHT   				-- feared type weights.
	}
	Attack_Ability_Types = WeightedTypeList.Create()
	Attack_Ability_Types.Parse(Attack_Ability_Type_Names, Attack_Ability_Weights)

	-- Prefer task forces with these units.
	Escort_Ability_Type_Names = { "Infantry", "Vehicle", "Air", "Fleet_Com_Rebel_Team", "Fleet_Com_Empire_Team" }
	Escort_Ability_Weights = { 3, 10, 3, BAD_WEIGHT, BAD_WEIGHT }
	Escort_Ability_Types = WeightedTypeList.Create()
	Escort_Ability_Types.Parse(Escort_Ability_Type_Names, Escort_Ability_Weights)
	
	-- tactical behavior stuff

	Define_State("State_Init", State_Init)
	Define_State("State_AI_Autofire", State_AI_Autofire)
	Define_State("State_Human_No_Autofire", State_Human_No_Autofire)
	Define_State("State_Human_Autofire", State_Human_Autofire)

	heal_ability_name = "AREA_EFFECT_HEAL"
	infantry_trigger_number = 1
	divert_range = 500
	min_threat_to_use_heal = 100
	max_health_considered = 0.4
	heal_area_of_effect = 300
	
	invulnerability_ability_name = "TARGETED_INVULNERABILITY"
	min_threat_to_use_invulnerability = 400
	
	
	unit_trigger_number = 16
	min_threat_to_use_ability = 16
	ability_name = "FORCE_WHIRLWIND"
	area_of_effect = 75
end

function Evaluate_Attack_Ability(target, goal)
	return Get_Target_Weight(target, Attack_Ability_Types, Attack_Ability_Weights)
end

function Get_Escort_Ability_Weights(goal)
	return Escort_Ability_Types
end

function HeroService()

end


function State_Init(message)
	if message == OnEnter then

		-- prevent this from doing anything in galactic mode
		if Get_Game_Mode() ~= "Land" or not TestValid(Object) then
			ScriptExit()
		end

		nearby_infantry_count = 0
		recent_tracked_infantry = {}
		nearby_unit_count = 0
		recent_enemy_units = {}

		local my_owner = Object.Get_Owner()
		if TestValid(my_owner) then
			Register_Prox(Object, Divert_Prox, divert_range, my_owner)
		end

		if Object.Get_Owner().Is_Human() then
			Register_Prox(Object, Unit_Prox, area_of_effect)
			Set_Next_State("State_Human_No_Autofire")
		else
			Register_Prox(Object, Unit_Prox, divert_range)
			Set_Next_State("State_AI_Autofire")
		end
	end
end

-- If an ally enters the prox, the unit may want to chase them down to use the ability
function Divert_Prox(self_obj, trigger_obj)
	if not TestValid(self_obj) or not TestValid(Object) or not TestValid(trigger_obj) then
		return
	end
	local my_owner = Object.Get_Owner()
	if not TestValid(my_owner) then
		return
	end
	if my_owner.Is_Human() and not Object.Is_Ability_Autofire(invulnerability_ability_name) then
		return
	end
	local trig_owner = trigger_obj.Get_Owner()
	if not TestValid(trig_owner) or not trig_owner.Is_Ally(my_owner) then
		return
	end

	if self_obj.Is_Ability_Ready(invulnerability_ability_name)
		and TestValid(FindDeadlyEnemy(trigger_obj))
		and ((trigger_obj.Get_Type().Get_Combat_Rating() > min_threat_to_use_invulnerability) or trigger_obj.Get_Type().Is_Hero()) then
		self_obj.Activate_Ability(invulnerability_ability_name, trigger_obj)
	end
end

function State_AI_Autofire(message)
	if message == OnUpdate then
		if (nearby_unit_count >= unit_trigger_number) then
			ConsiderDivertAndAOE(Object, ability_name, area_of_effect, recent_enemy_units, min_threat_to_use_ability)
		end
		
		-- reset tracked units each service.
		nearby_unit_count = 0
		recent_enemy_units = {}
		nearby_infantry_count = 0
		recent_tracked_infantry = {}
	end		
end

function State_Human_No_Autofire(message)
	if message == OnUpdate then
		if Object.Is_Ability_Autofire(ability_name) then
			Set_Next_State("State_Human_Autofire")
		end
		nearby_unit_count = 0
		recent_enemy_units = {}
	end
end

function State_Human_Autofire(message)
	if message == OnUpdate then
	
		if Object.Is_Ability_Autofire(ability_name) then
			if nearby_unit_count > 8 then
				Object.Activate_Ability(ability_name, true)
			end
				
			-- reset tracked units each service.
			nearby_unit_count = 0
			recent_enemy_units = {}
		else
			Set_Next_State("State_Human_No_Autofire")
		end
	end				
end

-- If an enemy enters the prox, the unit may want to chase them down to use the ability
function Unit_Prox(self_obj, trigger_obj)
	if not TestValid(Object) or not TestValid(trigger_obj) then
		return
	end
	if not trigger_obj.Is_Category("Infantry") then
		return
	end
	if trigger_obj.Is_Category("LandHero") then
		return
	end
	local trig_owner = trigger_obj.Get_Owner()
	local my_owner = Object.Get_Owner()
	if not TestValid(trig_owner) or not TestValid(my_owner) or not trig_owner.Is_Enemy(my_owner) then
		return
	end

	if trigger_obj.Is_In_Garrison() then
		return
	end

	-- Note: we're explicitly tracking individual infantry here (as opposed to their parents, the squads)

	-- If we haven't seen this unit recently, track him
	if recent_enemy_units[trigger_obj] == nil then
		recent_enemy_units[trigger_obj] = trigger_obj
		nearby_unit_count = nearby_unit_count + 1
	end
end


