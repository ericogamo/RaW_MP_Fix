-- Space Mines (MP-Safe Fix by RaW_MP_Fix)
require("PGStateMachine")

function Definitions()
	DebugMessage("%s -- In Definitions", tostring(Script))
	Define_State("State_Init", State_Init)
end

function State_Init(message)
	if message == OnEnter then
		if TestValid(Object) then
			Register_Prox(Object, Unit_Prox, 200, nil)
		end
	end
end

function Unit_Prox(self_obj, trigger_obj)
	if not TestValid(self_obj) or not TestValid(trigger_obj) then
		return
	end
	local trig_owner = trigger_obj.Get_Owner()
	local my_owner = self_obj.Get_Owner()
	if TestValid(trig_owner) and TestValid(my_owner) and trig_owner.Is_Enemy(my_owner) then
		self_obj.Take_Damage(10000)
	end
end
