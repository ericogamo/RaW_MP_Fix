-- Safe Freighter Waypoint Script (RaW_MP_Fix)
require("PGStateMachine")
require("PGSpawnUnits")

function Definitions()
	DebugMessage("%s -- In Definitions", tostring(Script))
	Define_State("State_Init", State_Init)
end

function State_Init(message)
	if message == OnEnter then
		local waypoints = {
			Find_First_Object("TASKED12_WAYPOINT1"),
			Find_First_Object("TASKED12_WAYPOINT2"),
			Find_First_Object("TASKED12_WAYPOINT3"),
			Find_First_Object("TASKED12_WAYPOINT4"),
			Find_First_Object("TASKED12_WAYPOINT5")
		}
		if not TestValid(waypoints[1]) then
			ScriptExit()
		end
		local tasked = Find_All_Objects_With_Hint("tasked12")
		if not tasked or table.getn(tasked) == 0 then
			ScriptExit()
		end
		for u_idx = 1, table.getn(tasked) do
			local u = tasked[u_idx]
			if TestValid(u) then
				u.Set_Selectable(true)
				u.Prevent_AI_Usage(false)
				for lap = 1, 3 do
					for w_idx = 1, 5 do
						if not TestValid(u) then
							break
						end
						if TestValid(waypoints[w_idx]) then
							u.Move_To(waypoints[w_idx])
							Sleep(15)
						end
					end
				end
			end
		end
		ScriptExit()
	end
end
