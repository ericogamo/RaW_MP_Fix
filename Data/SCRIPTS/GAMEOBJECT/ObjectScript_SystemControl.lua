--Author MaxiM--
require("PGStateMachine")

function Definitions()

    ServiceRate = 1

    Define_State("State_Init", State_Init);
    Define_State("State_AI_Autofire", State_AI_Autofire)
    Define_State("State_Human_No_Autofire", State_Human_No_Autofire)
    Define_State("State_Human_Autofire", State_Human_Autofire)

    ability_name = "LURE"
    enemy_max_range = 700
    enemy_trigger_number = 10
end

function State_Init(message)
    if message == OnEnter then

        -- prevent this from doing anything in galactic mode
        if Get_Game_Mode() ~= "Land" then
            ScriptExit()
        end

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
        if health < 0.8 then
            if Object.Is_Ability_Ready(ability_name)
                    and nearby_enemy_count >= enemy_trigger_number then
                Object.Activate_Ability(ability_name, true)
            end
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
            if health < 0.8 then
                if Object.Is_Ability_Ready(ability_name)
                        and nearby_enemy_count >= enemy_trigger_number then
                    Object.Activate_Ability(ability_name, true)
                end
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

    if trigger_obj.Is_Category("Vehicle") then
        nearby_enemy_count = nearby_enemy_count + 5
    elseif trigger_obj.Is_Category("Air") then
        nearby_enemy_count = nearby_enemy_count + 5
    elseif trigger_obj.Is_Category("Infantry") then
        nearby_enemy_count = nearby_enemy_count + 1
    else
        nearby_enemy_count = nearby_enemy_count + 1
    end
end
