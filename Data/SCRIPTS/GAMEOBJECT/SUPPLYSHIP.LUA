-- Supplyship Garrison Abilities (MP-Safe Fix by RaW_MP_Fix)
require("PGStateMachine")
require("PGSpawnUnits")
require("PGMoveUnits")
local LayerUtility = require("libLayerZ")

function Definitions()
	DebugMessage("%s -- In Definitions", tostring(Script))
	Define_State("State_Init", State_Init)
	victory = false
	locked = false
	garrisoned_units = {}
	max_garrison = 7
end

function State_Init(message)
	if message == OnEnter then
		if Get_Game_Mode() ~= "Space" or not TestValid(Object) then
			ScriptExit()
		end

		LayerUtility.enterBattlefield(Object)
		if not TestValid(Object) then
			ScriptExit()
		end

		owner = Object.Get_Owner()
		if not TestValid(owner) or not owner.Is_Human() then
			ScriptExit()
		end

		garrison_list = {"Vulture_Droid_Squadron", "CIS_Bomber_Squadron", "Tri_Droid_Squadron"}
		possible_garrison_units = {"Vulture_Team", "CIS_Bomber_Squadron", "Tri_Droid_Squadron"}
		container_unit_list = {"Vulture_Droid_Squadron"}
		garrisoned_units = {}
		max_garrison = 7
		locked = false

		Create_Thread("Random_Spawn")
		Object.Event_Object_In_Range(Garrison_Units, 600, owner)

	elseif message == OnUpdate then
		if not TestValid(Object) then
			ScriptExit()
		end
		if Object.Is_Ability_Active("POWER_TO_WEAPONS") then
			Object.Activate_Ability("TURBO", false)
			if locked == false then
				if table.getn(garrisoned_units) > 0 and TestValid(owner) then
					SpawnList(garrisoned_units, Object.Get_Bone_Position("SPAWN_00"), owner, false, true)
					garrisoned_units = {}
				end
				Object.Activate_Ability("POWER_TO_WEAPONS", false)
			else
				Game_Message("SUPPLY_SHIP_REPAIRING_SQUADRONS")
				Object.Activate_Ability("POWER_TO_WEAPONS", false)
				return
			end
		end
	end
end

function Garrison_Units(self_obj, trigger_obj)
	if not TestValid(Object) or not TestValid(trigger_obj) then
		return
	end
	if Object.Is_Ability_Active("TURBO") then
		if table.getn(garrisoned_units) < max_garrison then
			local parent_obj = trigger_obj.Get_Parent_Object()
			if not TestValid(parent_obj) then
				return
			end
			local parent_type = parent_obj.Get_Type()
			for i = 1, table.getn(possible_garrison_units) do
				local unit_name = possible_garrison_units[i]
				if parent_type == Find_Object_Type(unit_name) then
					if parent_type == Find_Object_Type("Vulture_Team") then
						table.insert(garrisoned_units, container_unit_list[1])
					else
						table.insert(garrisoned_units, unit_name)
					end
					parent_obj.Despawn()
					locked = true
					Register_Timer(Set_false, 20)
					break
				end
			end
		end
	end
end

function Random_Spawn()
	while TestValid(Object) and not victory do
		local unit_1 = GameRandom(1, table.getn(garrison_list))
		local unit_2 = GameRandom(1, table.getn(garrison_list))
		local spawn_list_1 = { garrison_list[unit_1] }
		local spawn_list_2 = { garrison_list[unit_2] }
		Sleep(GameRandom(30, 180))
		if not TestValid(Object) or not TestValid(owner) then
			return
		end
		SpawnList(spawn_list_1, Object.Get_Bone_Position("SPAWN_00"), owner, false, true)
		SpawnList(spawn_list_2, Object.Get_Bone_Position("SPAWN_01"), owner, false, true)
	end
end

function Set_false()
	if locked == false then
		return
	end
	locked = false
	if TestValid(Object) then
		Game_Message("SUPPLY_SHIP_CAN_EJECT")
	end
end
