-- Script by Small_Pox and Kad_Venku
require("PGSpawnUnits")
require("PGStateMachine")

local libLayerZ = { }

--- Only function that needs to be called from the gameobject script.
-- @tparam GameObject gameObject
function libLayerZ.enterBattlefield(gameObject)
    if not TestValid(gameObject) then
        return
    end
    libLayerZ.disableObject(gameObject)
    gameObject.Cancel_Hyperspace()
    libLayerZ.hideObject(gameObject)
    libLayerZ.setLayerZ(gameObject)
    if TestValid(gameObject) then
        gameObject.Cinematic_Hyperspace_In(1)
        libLayerZ.enableObject(gameObject)
    end
end

--- Disables a given GameObject.
-- @tparam GameObject gameObject
-- @tparam Boolean spawnsFighters [optional]
function libLayerZ.disableObject(gameObject, spawnsFighters)
    local spawns = false
    if spawnsFighters then
        spawns = spawnsFighters
    end
    gameObject.Prevent_AI_Usage(true)
    if spawns then
        gameObject.Set_Garrison_Spawn(false)
    end
    gameObject.Make_Invulnerable(true)
    gameObject.Set_Selectable(false)
    gameObject.Prevent_All_Fire(true)
end

--- Enables a given GameObject.
-- @tparam GameObject gameObject
-- @tparam Boolean spawnsFighters [optional]
function libLayerZ.enableObject(gameObject, spawnsFighters)
    local spawns = false
    if spawnsFighters then
        spawns = spawnsFighters
    end
    gameObject.Prevent_AI_Usage(false)
    if spawns then
        gameObject.Set_Garrison_Spawn(true)
    end
    gameObject.Make_Invulnerable(false)
    gameObject.Set_Selectable(true)
    gameObject.Prevent_All_Fire(false)
end

--- Hides a given game object.
-- It's a wrapper around two consecutive GameObject.Hide(true) calls - don't even ask why we need those.
-- @tparam GameObject gameObject
function libLayerZ.hideObject(gameObject)
    gameObject.Hide(true)
    gameObject.Hide(true)
end

--- Teleports the given object to a randomized Z-Layer.
-- @tparam GameObject gameObject
function libLayerZ.setLayerZ(gameObject)
    if not TestValid(gameObject) then
        return
    end
    local dummyType = Find_Object_Type("LAYER_Z_DUMMY")
    local owner = gameObject.Get_Owner()
    if not dummyType or not TestValid(owner) then
        return
    end
    local spawned = Spawn_Unit(dummyType, gameObject.Get_Position(), owner)
    if not spawned or not TestValid(spawned[1]) then
        return
    end
    local layerZObj = spawned[1]
    local layer = "CORVETTE"
    if gameObject.Is_Category("Frigate") then
        layer = "FRIGATE"
    elseif gameObject.Is_Category("Capital") then
        layer = "CAPITAL"
    elseif gameObject.Is_Category("Super") then
        layer = "SUPER"
    end
    local layerMarkerTable = {
        ["CORVETTE"] = {
			"CORVETTE_00",
            "CORVETTE_01",
            "CORVETTE_02",
            "CORVETTE_03",
            "CORVETTE_04"
        },
        ["FRIGATE"] = {
            "FRIGATE_00",
            "FRIGATE_01",
            "FRIGATE_02",
            "FRIGATE_03",
            "FRIGATE_04"
        },
        ["CAPITAL"] = {
            "CAPITAL_00",
			"CAPITAL_01",
			"CAPITAL_02"
        },
        ["SUPER"] = {
           "SUPER_00"
        },
    }
    local finalBoneTab = layerMarkerTable[layer]
    if finalBoneTab then
        local bone = finalBoneTab[GameRandom(1, table.getn(finalBoneTab))]
        local pos = layerZObj.Get_Bone_Position(bone)
        if pos then
            gameObject.Teleport(pos)
        else
            gameObject.Teleport(layerZObj.Get_Position())
        end
    else
        gameObject.Teleport(layerZObj.Get_Position())
    end
    if TestValid(layerZObj) then
        layerZObj.Despawn()
    end
end

return libLayerZ
