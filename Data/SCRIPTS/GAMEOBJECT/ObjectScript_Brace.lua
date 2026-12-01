-- Script by MaxiM
require("PGStateMachine")
local LayerUtility = require("libLayerZ")

function Definitions()
	ServiceRate = 1

	Define_State("State_Init", State_Init)
	Define_State("State_AI_Autofire", State_AI_Autofire)
	Define_State("State_Human_No_Autofire", State_Human_No_Autofire)
	Define_State("State_Human_Autofire", State_Human_Autofire)

	ability_name = "LURE"
    enemy_max_range = 2000
    enemy_trigger_number = 10
end

function State_Init(message)
	if message == OnEnter then

		-- prevent this from doing anything in galactic mode
		if Get_Game_Mode() ~= "Space" then
            ScriptExit()
		end

        LayerUtility.enterBattlefield(Object)
        nearby_enemy_count = 0
        Register_Prox(Object, Unit_Prox_Enemy, enemy_max_range)

		if Object.Get_Owner().Is_Human() then
			Set_Next_State("State_Human_No_Autofire")
		else
			Set_Next_State("State_AI_Autofire")
		end
	end
end

function State_AI_Autofire(message)
	if message == OnUpdate then
        health = nil
        health = Object.Get_Hull()
		if health < 0.8 and nearby_enemy_count >= enemy_trigger_number then
			Use_Ability_If_Able(Object, ability_name)
        end

        nearby_enemy_count = 0
	end		
end

function State_Human_No_Autofire(message)
	if message == OnUpdate then
		if Object.Is_Ability_Autofire(ability_name) then
			Set_Next_State("State_Human_Autofire")
		end

        nearby_enemy_count = 0
	end
end

function State_Human_Autofire(message)
	if message == OnUpdate then
		if Object.Is_Ability_Autofire(ability_name) then
            health = nil
            health = Object.Get_Hull()
            if health < 0.8 and nearby_enemy_count >= enemy_trigger_number then
				Use_Ability_If_Able(Object, ability_name)
			end
		else
			Set_Next_State("State_Human_No_Autofire")
		end

        nearby_enemy_count = 0
	end				
end

function Unit_Prox_Enemy(self_obj, trigger_obj)
    if not TestValid(Object) or not TestValid(trigger_obj) then
        return
    end
    local trig_owner = trigger_obj.Get_Owner()
    local my_owner = Object.Get_Owner()
    if not TestValid(trig_owner) or not TestValid(my_owner) or not trig_owner.Is_Enemy(my_owner) then
        return
    end

    if trigger_obj.Is_Category("Capital") or trigger_obj.Is_Category("Super") then
        nearby_enemy_count = nearby_enemy_count + 10
    elseif trigger_obj.Is_Category("Frigate") then
        nearby_enemy_count = nearby_enemy_count + 5
    elseif trigger_obj.Is_Category("Corvette") then
        nearby_enemy_count = nearby_enemy_count + 3
    else
        nearby_enemy_count = nearby_enemy_count + 1
    end
end
