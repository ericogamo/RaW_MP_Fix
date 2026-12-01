--Author MaxiM--
require("PGStateMachine")

function Definitions()
    -- Object script stuff
    ServiceRate = 1

    Define_State("State_Init", State_Init)
    Define_State("State_AI_Autofire", State_AI_Autofire)
    Define_State("State_Human_No_Autofire", State_Human_No_Autofire)
    Define_State("State_Human_Autofire", State_Human_Autofire)

    ability_name = "MISSILE_SHIELD"
    attack_range = 650
end

function State_Init(message)
    if message == OnEnter then

        -- prevent this from doing anything in galactic mode
        if Get_Game_Mode() ~= "Land" then
            ScriptExit()
        end

        if Object.Get_Owner().Is_Human() then
            Set_Next_State("State_Human_No_Autofire")
        else
            Set_Next_State("State_AI_Autofire")
        end
    end
end

function State_AI_Autofire(message)
    if message == OnUpdate then
        if Object.Has_Attack_Target() then
            current_target = Object.Get_Attack_Target()
            if TestValid(current_target) and (current_target.Get_Hull() > 0.8) and (Object.Get_Distance(current_target) < attack_range) and (current_target.Is_Category("Vehicle") or current_target.Is_Category("Structure")) then
                Use_Ability_If_Able(Object, ability_name)
            end
        end
    end
end

function State_Human_No_Autofire(message)
    if message == OnUpdate then
        if Object.Is_Ability_Autofire(ability_name) then
            Set_Next_State("State_Human_Autofire")
        end
    end
end

function State_Human_Autofire(message)
    if message == OnUpdate then

        if Object.Is_Ability_Autofire(ability_name) then
            if Object.Has_Attack_Target() then
                current_target = Object.Get_Attack_Target()
                if TestValid(current_target) and (current_target.Get_Hull() > 0.8) and (Object.Get_Distance(current_target) < attack_range) and (current_target.Is_Category("Vehicle") or current_target.Is_Category("Structure")) then
                    Use_Ability_If_Able(Object, ability_name)
                end
            end
        else
            Set_Next_State("State_Human_No_Autofire")
        end
    end
end