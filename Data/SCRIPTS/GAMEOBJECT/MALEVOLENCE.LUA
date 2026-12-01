-- Malevolence Ion-Canon Recharge Script (MP-Safe Fix by RaW_MP_Fix)
require("PGStateMachine")
require("PGSpawnUnits")
require("PGMoveUnits")
local LayerUtility = require("libLayerZ")

function Definitions()
	DebugMessage("%s -- In Definitions", tostring(Script))
	Define_State("State_Init", State_Init)
	ability_name = "ROCKET_ATTACK"
	is_AI = false
	player_time = 60
	ai_time = 180
	use_time = 60
	locked = false
	showed = false
end

function State_Init(message)
	if message == OnEnter then
		if Get_Game_Mode() ~= "Space" or not TestValid(Object) then
			ScriptExit()
		end
		local owner = Object.Get_Owner()
		if TestValid(owner) and not owner.Is_Human() then
			is_AI = true
			use_time = ai_time
		else
			is_AI = false
			use_time = player_time
		end
		locked = false
		showed = false
	elseif message == OnUpdate then
		if not TestValid(Object) then
			ScriptExit()
		end
		if not locked then
			local ion_proj = Find_Nearest(Object, "Proj_Ship_Malevolence_Megaweapon_Ion")
			if TestValid(ion_proj) and Object.Get_Distance(ion_proj) < 1200 then
				Sleep(7)
				if not TestValid(Object) then
					ScriptExit()
				end
				Object.Activate_Ability(ability_name, false)
				locked = true
				Register_Timer(Set_false, use_time)
				if showed == false then
					if is_AI == false then
						Game_Message("MALEVOLENCE_NEEDS_RECHARGE")
						showed = true
					end
				end
			end
		end
		if Object.Is_Ability_Active(ability_name) then
			if locked == true then
				if is_AI == false then
					Game_Message("MALEVOLENCE_NEEDS_RECHARGE")
				end
				Object.Activate_Ability(ability_name, false)
			end
		end
	end
end

function Set_false()
	if locked == false then
		return
	end
	locked = false
	showed = false
	if is_AI == false and TestValid(Object) then
		Game_Message("MALEVOLENCE_RECHARGED")
	end
end
