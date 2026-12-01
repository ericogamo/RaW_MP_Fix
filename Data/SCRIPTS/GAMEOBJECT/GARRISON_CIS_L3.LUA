-- MP-Safe Garrison Upgrade Script (RaW_MP_Fix)
require("PGStateMachine")
require("PGSpawnUnits")
require("RaWLibrary")

function Definitions()
	Define_State("State_Init", State_Init)
end

function State_Init(message)
	if message == OnEnter then
		if not TestValid(Object) then
			ScriptExit()
		end
		local owner = Object.Get_Owner()
		if not TestValid(owner) then
			ScriptExit()
		end
		local markerList = Find_All_Objects_Of_Type("Defending Forces Position")
		if markerList then
			for i = 1, table.getn(markerList) do
				local marker = markerList[i]
				if TestValid(marker) and TestValid(owner) then
					SpawnDisposableUnit(GetSpaceUnitFromList(2, 3), marker, marker, owner)
					Sleep(1)
				end
			end
		end
		if TestValid(Object) then
			Object.Play_SFX_Event("UHD_Reinforcements_Available")
		end
		ScriptExit()
	end
end
