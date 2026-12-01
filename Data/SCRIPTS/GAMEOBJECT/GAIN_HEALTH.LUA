-- Flame Turret Burn DoT (MP-Safe Fix by RaW_MP_Fix)
require("PGStateMachine")
require("PGStoryMode")

function Definitions()
	Define_State("State_Init", State_Init)
	burning_targets = {}
end

function State_Init(message)
	if message == OnEnter then
		burning_targets = {}
		if TestValid(Object) then
			Object.Event_Object_In_Range(UnitHit, 50)
		end
	end
end

function Burn_Target_Thread(target_obj)
	local count = 0
	while count < 5 do
		if not TestValid(target_obj) then
			break
		end
		target_obj.Take_Damage(3)
		Sleep(1)
		count = count + 1
	end
	if target_obj ~= nil then
		burning_targets[target_obj] = nil
	end
end

function UnitHit(self_obj, trigger_obj)
	if not TestValid(trigger_obj) then
		return
	end
	if trigger_obj.Is_Category("Vehicle") or trigger_obj.Is_Category("Structure") or trigger_obj.Is_Category("Air") then
		return
	end
	local parent_obj = trigger_obj.Get_Parent_Object()
	if TestValid(parent_obj) then
		trigger_obj = parent_obj
	end
	if TestValid(trigger_obj) and burning_targets[trigger_obj] == nil then
		burning_targets[trigger_obj] = true
		Create_Thread("Burn_Target_Thread", trigger_obj)
	end
end
