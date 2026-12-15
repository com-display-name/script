local cloneref = cloneref or function(...) return ... end

if not game:IsLoaded() then repeat task.wait() until game:IsLoaded() end

local Players = cloneref()


local function Glue(part)
    local character = LP.Character
    if character ~= glueCachedCharacter then
        glueCachedCharacter = character
        glueCachedRoot = getCharacterRoot(character)
        glueCachedHumanoid = character and character:FindFirstChildOfClass("Humanoid")
    end
    local humanoid = glueCachedHumanoid
    local root = glueCachedRoot
    if not root or part == nil or not part.Parent then
        return false
    end
    if glueRoot ~= nil and glueRoot ~= root then
        Unglue()
    end
    if glueSetHidden ~= nil then
        if glueRoot ~= root then
            glueRoot = root
            glueOriginalPart = readHiddenProperty(root, "PhysicsRepRootPart")
            glueOriginalRef = readHiddenProperty(root, "PhysicsRepRootRef")
            gluePart = nil
            glueHandle = nil
            glueAppliedPart = nil
            glueAppliedRef = nil
        end
        ensureGlueSimulationRadius()
        local hasHandleLibrary = type(glueInstanceHandle) == "table" and type(glueInstanceHandle.new) == "function"
        if gluePart ~= part or (hasHandleLibrary and glueHandle == nil) then
            local handle = nil
            if hasHandleLibrary then
                local ok, value = pcall(glueInstanceHandle.new, part)
                if ok and value then
                    handle = value
                end
            end
            glueHandle = handle
            if glueHandle ~= nil or not hasHandleLibrary then
                gluePart = part
            else
                gluePart = nil
            end
            glueAppliedRef = nil
            glueAppliedPart = nil
        end
        if glueHandle ~= nil and glueAppliedRef ~= glueHandle then
            local ok = pcall(glueSetHidden, root, "PhysicsRepRootRef", glueHandle)
            if ok then
                glueAppliedRef = glueHandle
            end
        end
        if gluePart ~= nil and glueAppliedPart ~= gluePart then
            local ok = pcall(glueSetHidden, root, "PhysicsRepRootPart", gluePart)
            if ok then
                glueAppliedPart = gluePart
            end
        end
    end
    if humanoid ~= nil and humanoid.Parent then
        if glueHumanoid ~= humanoid then
            glueHumanoid = humanoid
            gluePreviousPlatformStand = humanoid.PlatformStand
        end
        if not humanoid.PlatformStand then
            pcall(function()
                humanoid.PlatformStand = true
            end)
        end
    end
    local ok = pcall(function()
        root.CFrame = part.CFrame
        root.AssemblyLinearVelocity = Vector3.zero
    end)
    return ok
end