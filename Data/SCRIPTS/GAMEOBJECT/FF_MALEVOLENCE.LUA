-- Malevolence Friendly Fire (MP-Safe Fix by RaW_MP_Fix)
require("PGStateMachine")
require("PGStoryMode")

function Definitions()
	DebugMessage("%s -- In Definitions", tostring(Script))
	Define_State("State_Init", State_Init)
end

function State_Init(message)
	if message == OnEnter then
		local hostile = Find_Player("Hostile")
		if TestValid(Object) and TestValid(hostile) then
			Object.Change_Owner(hostile)
		end
		ScriptExit()
	end
end
