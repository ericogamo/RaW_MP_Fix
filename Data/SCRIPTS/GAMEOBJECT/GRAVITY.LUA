-- Black Hole Gravity (MP-Safe Fix by RaW_MP_Fix)
require("PGStateMachine")
require("PGStoryMode")

function Definitions()
	Define_State("State_Init", State_Init)
	registered_deaths = {}
end

function State_Init(message)
	if message == OnEnter then
		if Get_Game_Mode() ~= "Space" or not TestValid(Object) then
			ScriptExit()
		end
		registered_deaths = {}
		local hostile = Find_Player("Hostile")
		if TestValid(hostile) then
			Object.Change_Owner(hostile)
		end
		Object.Activate_Ability("INTERDICT", true)

		Object.Event_Object_In_Range(a_long_time_ago, 1300)
		Object.Event_Object_In_Range(in_a_galaxy_far_far_away, 690)
		Object.Event_Object_In_Range(star_wars_republic_at_war, 400)
	end
end

function Is_Affected_By_Black_Hole(obj)
	if not TestValid(obj) then
		return false
	end
	if obj.Is_Category("Super") or obj.Is_Category("Capital") or obj.Is_Category("Structure") then
		return false
	end
	return obj.Is_Category("Fighter") or obj.Is_Category("Bomber") or obj.Is_Category("Corvette") or obj.Is_Category("Frigate") or obj.Is_Category("Transport")
end

function Safe_Register_BH_Death(obj)
	if TestValid(obj) and registered_deaths[obj] == nil then
		registered_deaths[obj] = true
		Register_Death_Event(obj, Unit_Destroyed)
	end
end

function a_long_time_ago(self_obj, trigger_obj)
	if not TestValid(self_obj) or not Is_Affected_By_Black_Hole(trigger_obj) then
		return
	end
	local parent_obj = trigger_obj.Get_Parent_Object()
	if TestValid(parent_obj) then
		parent_obj.Override_Max_Speed(2)
		parent_obj.Move_To(self_obj)
	else
		trigger_obj.Override_Max_Speed(2)
		trigger_obj.Move_To(self_obj)
	end
end

function in_a_galaxy_far_far_away(self_obj, trigger_obj)
	if not TestValid(self_obj) or not Is_Affected_By_Black_Hole(trigger_obj) then
		return
	end
	local parent_obj = trigger_obj.Get_Parent_Object()
	if TestValid(parent_obj) then
		parent_obj.Override_Max_Speed(5)
		parent_obj.Move_To(self_obj)
	else
		trigger_obj.Override_Max_Speed(5)
		trigger_obj.Move_To(self_obj)
	end
	Safe_Register_BH_Death(trigger_obj)
	trigger_obj.Take_Damage(200)
end

function star_wars_republic_at_war(self_obj, trigger_obj)
	if not TestValid(trigger_obj) or trigger_obj.Is_Category("Super") or trigger_obj.Is_Category("Structure") then
		return
	end
	if trigger_obj.Is_Category("Fighter") or trigger_obj.Is_Category("Bomber") or trigger_obj.Is_Category("Corvette") or trigger_obj.Is_Category("Frigate") or trigger_obj.Is_Category("Capital") or trigger_obj.Is_Category("Transport") then
		Safe_Register_BH_Death(trigger_obj)
		trigger_obj.Take_Damage(400)
	end
end

function Unit_Destroyed()
	Game_Message("BLACK_HOLE_DESTROYED")
end
