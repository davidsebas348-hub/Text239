if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Live = Workspace:WaitForChild("Live")

-- ===== CONFIG =====
local MAX_DISTANCE = 120
local ROTATE_SPEED = 0.35

-- ===== TOGGLE =====
if _G.CHAR_LOCK_CONN then
    _G.CHAR_LOCK_CONN:Disconnect()
    _G.CHAR_LOCK_CONN = nil
    return
end

-- ===== FUNCIONES =====
local function getMyModel()
    return Live:FindFirstChild(LocalPlayer.Name)
end

local function getRoot(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Root")
        or model:FindFirstChild("Torso")
        or model.PrimaryPart
end

-- ===== TARGET =====
local function getClosestTarget()
    local myModel = getMyModel()
    local myRoot = myModel and getRoot(myModel)
    if not myRoot then return nil end

    local closestRoot
    local closestDist = math.huge

    for _, model in ipairs(Live:GetChildren()) do
        -- SOLO modelos de Live y que no sean el mío
        if model ~= myModel then
            local root = getRoot(model)
            if root then
                local dist = (root.Position - myRoot.Position).Magnitude
                if dist < closestDist and dist <= MAX_DISTANCE then
                    closestDist = dist
                    closestRoot = root
                end
            end
        end
    end

    return closestRoot
end

-- ===== LOOP PRINCIPAL =====
_G.CHAR_LOCK_CONN = RunService.RenderStepped:Connect(function()

    local myModel = getMyModel()
    if not myModel then return end

    local myRoot = getRoot(myModel)
    local hum = myModel:FindFirstChildOfClass("Humanoid")
    if not myRoot then return end

    -- SOLO cuando exista M1ing
    if not myModel:FindFirstChild("M1ing") then
        if hum then hum.AutoRotate = true end
        return
    end

    local targetRoot = getClosestTarget()

    if targetRoot then
        if hum then hum.AutoRotate = false end

        local lookPos = Vector3.new(
            targetRoot.Position.X,
            myRoot.Position.Y,
            targetRoot.Position.Z
        )

        myRoot.CFrame = myRoot.CFrame:Lerp(
            CFrame.new(myRoot.Position, lookPos),
            ROTATE_SPEED
        )
    end

end)
