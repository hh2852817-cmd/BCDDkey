ji--!nonstrict
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

-- 你的卡密地址（已填好）
local KEY_LIST_URL = "https://raw.githubusercontent.com/hh2852817-cmd/BCDDkey/main/keys.txt"

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local Patriot = loadstring(game:HttpGet("https://raw.githubusercontent.com/SyndromeXph/Patriot-Key-System-Ui-Library/refs/heads/main/PatriotUi.luau"))()

local isVerified = false
local isSpeedEnabled = false
local targetSpeed = 25
local SPEED_MIN = 16
local SPEED_MAX = 100
local VARIANCE = 0.12
local SPOOF_VALUE = 16

local speedState = {
    hookInstalled = false,
    hookActive = false,
    targetSpeed = 25,
    currentSpeed = 25,
    lastChange = tick(),
    suspicion = 0,
}

local isNoclipEnabled = false
local targetJumpPower = 50
local jumpModified = false
local isAntiRagdollEnabled = false
local isInfJumpEnabled = false
local isFOVEnabled = false
local DEFAULT_FOV = 70
local EXPANDED_FOV = 100
local WindWindow = nil

local function getHumanoid()
    local char = LP.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function stopSpeedAndZeroVelocity()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
        end)
    end
end

local function installSpeedHook()
    if speedState.hookInstalled then return true end
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        if not mt then error("no mt") end
        local oldIndex = mt.__index
        setreadonly(mt, false)
        mt.__index = newcclosure(function(self, key)
            if key == "WalkSpeed" then
                if type(checkcaller) == "function" and checkcaller() then
                    return oldIndex(self, key)
                elseif speedState.hookActive then
                    return SPOOF_VALUE
                else
                    return oldIndex(self, key)
                end
            end
            return oldIndex(self, key)
        end)
        setreadonly(mt, true)
    end)
    speedState.hookInstalled = ok
    return ok
end

local function restoreCharacterCollision()
    local char = LP.Character
    if not char then return end
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and not part.CanCollide then
            pcall(function() part.CanCollide = true end)
        end
    end
end

local function panicMode()
    isVerified = false
    isSpeedEnabled = false
    speedState.hookActive = false
    stopSpeedAndZeroVelocity()
    isNoclipEnabled = false
    isInfJumpEnabled = false
    isFOVEnabled = false
    isAntiRagdollEnabled = false
    jumpModified = false

    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.WalkSpeed = 16
                hum.JumpPower = 50
            end)
        end
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                pcall(function() part.CanCollide = true end)
            end
        end
    end
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = DEFAULT_FOV end
    pcall(function() if WindWindow then WindWindow:Destroy() end end)
    pcall(function() if Patriot and Patriot.Close then Patriot:Close() end end)
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.P then panicMode() end
end)

function createWindUI()
    installSpeedHook()
    WindWindow = WindUI:CreateWindow({
        Title = "BCNB_wanted",
        Author = "v8.3",
        Icon = "lucide:user",
        Theme = "Dark",
        Size = UDim2.fromOffset(400, 340),
        ToggleKey = Enum.KeyCode.LeftControl,
        Transparent = true,
        Resizable = true,
        SideBarWidth = 120
    })

    local Tabs = {
        Player = WindWindow:Tab({ Title = "玩家", Icon = "lucide:user" }),
        Settings = WindWindow:Tab({ Title = "设置", Icon = "lucide:settings" })
    }

    Tabs.Player:Toggle({
        Title = "开启加速",
        Value = false,
        Callback = function(state)
            isSpeedEnabled = state
            speedState.hookActive = state
            if state then
                speedState.currentSpeed = targetSpeed
                speedState.lastChange = tick()
                installSpeedHook()
            else
                stopSpeedAndZeroVelocity()
            end
        end
    })

    Tabs.Player:Slider({
        Title = "加速强度",
        Step = 1,
        Value = { Min = 16, Max = 100, Default = 25 },
        Callback = function(value)
            targetSpeed = value
            speedState.targetSpeed = value
        end
    })

    Tabs.Player:Slider({
        Title = "跳跃高度",
        Step = 1,
        Value = { Min = 50, Max = 500, Default = 50 },
        Callback = function(value)
            targetJumpPower = value
            jumpModified = (value ~= 50)
        end
    })

    Tabs.Player:Toggle({
        Title = "无限跳跃",
        Value = false,
        Callback = function(state) isInfJumpEnabled = state end
    })

    Tabs.Player:Toggle({
        Title = "穿墙 Noclip",
        Value = false,
        Callback = function(state)
            isNoclipEnabled = state
            if not state then restoreCharacterCollision() end
        end
    })

    Tabs.Player:Toggle({
        Title = "防布娃娃",
        Value = false,
        Callback = function(state) isAntiRagdollEnabled = state end
    })

    Tabs.Player:Toggle({
        Title = "扩大视野 FOV",
        Value = false,
        Callback = function(state)
            isFOVEnabled = state
            if not state and workspace.CurrentCamera then
                workspace.CurrentCamera.FieldOfView = DEFAULT_FOV
            end
        end
    })

    Tabs.Settings:Button({
        Title = "关闭脚本",
        Callback = function() panicMode() end
    })
end

RunService.Stepped:Connect(function()
    if not isVerified then return end
    local char = LP.Character
    local hum = getHumanoid()
    if not char or not hum then return end

    if isSpeedEnabled and speedState.hookActive then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0.01 then
                if tick() - speedState.lastChange > 0.08 + math.random() * 0.12 then
                    local target = speedState.targetSpeed * (1 + (math.random() * 2 - 1) * VARIANCE)
                    local ceiling = speedState.suspicion > 2 and SPEED_MIN or SPEED_MAX
                    speedState.currentSpeed = math.clamp(target, SPEED_MIN, ceiling)
                    speedState.lastChange = tick()
                end
                local desired = moveDir.Unit * speedState.currentSpeed
                hrp.AssemblyLinearVelocity = Vector3.new(
                    desired.X,
                    hrp.AssemblyLinearVelocity.Y,
                    desired.Z
                )
            else
                local vel = hrp.AssemblyLinearVelocity
                if vel.X ~= 0 or vel.Z ~= 0 then
                    hrp.AssemblyLinearVelocity = Vector3.new(0, vel.Y, 0)
                end
            end
        end
    end

    if isNoclipEnabled then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if not isVerified then return end
    local char = LP.Character
    local hum = getHumanoid()
    if not char or not hum then return end

    if jumpModified or isInfJumpEnabled then
        pcall(function()
            if hum.UseJumpPower ~= true then hum.UseJumpPower = true end
            if hum.JumpPower ~= targetJumpPower then hum.JumpPower = targetJumpPower end
        end)
    end

    if not isNoclipEnabled then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") and not part.CanCollide and part.Name ~= "HumanoidRootPart" then
                part.CanCollide = true
            end
        end
    end

    if isAntiRagdollEnabled then
        if hum.PlatformStand then pcall(function() hum.PlatformStand = false end) end
        local state = hum:GetState()
        if state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
    end

    if isFOVEnabled then
        local cam = workspace.CurrentCamera
        if cam and cam.FieldOfView ~= EXPANDED_FOV then cam.FieldOfView = EXPANDED_FOV end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if not isVerified then return end
    if isInfJumpEnabled then
        local hum = getHumanoid()
        if hum then
            pcall(function()
                hum.UseJumpPower = true
                hum.JumpPower = targetJumpPower
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end)
        end
    end
end)

-- ================= Patriot 卡密系统（已彻底移除 "1"） =================
Patriot.Callbacks.OnVerify = function(key)
    local cleanKey = tostring(key or ""):gsub("%s+", ""):upper()
    if cleanKey == "" then
        return { valid = false, error = "EMPTY_KEY", message = "请输入卡密" }
    end

    local url = KEY_LIST_URL .. "?t=" .. tostring(os.time())
    local ok, response = pcall(function()
        return game:HttpGet(url)
    end)

    if not ok or type(response) ~= "string" or response == "" then
        return { valid = false, error = "NETWORK_ERROR", message = "无法连接卡密列表" }
    end

    for line in response:gmatch("[^\r\n]+") do
        local lineKey = line:gsub("%s+", ""):upper()
        if lineKey ~= "" and not lineKey:match("^#") and lineKey == cleanKey then
            return true
        end
    end

    return { valid = false, error = "INVALID_KEY", message = "卡密无效或已失效" }
end

Patriot.Appearance = {
    Title = "BCNB_wanted",
    Subtitle = "Verify Key to enjoy",
    Icon = "rbxassetid://95721401302279",
    IconSize = UDim2.new(0, 30, 0, 30)
}

Patriot.Links = { GetKey = "", Discord = "" }
Patriot.Storage = { FileName = "Patriot_Key", Remember = true, AutoLoad = false }
Patriot.Options = { Keyless = false, Blur = true, Draggable = true }

Patriot.Theme = {
    Accent = Color3.fromRGB(220, 20, 60),
    AccentHover = Color3.fromRGB(255, 30, 80),
    Background = Color3.fromRGB(0, 0, 0),
    Header = Color3.fromRGB(10, 10, 10),
    Input = Color3.fromRGB(20, 20, 20),
    Text = Color3.fromRGB(255, 255, 255),
    TextDim = Color3.fromRGB(150, 150, 150),
    Success = Color3.fromRGB(50, 255, 50),
    Error = Color3.fromRGB(255, 30, 80),
    Warning = Color3.fromRGB(255, 255, 0),
    StatusIdle = Color3.fromRGB(180, 40, 60),
    Discord = Color3.fromRGB(220, 20, 60),
    DiscordHover = Color3.fromRGB(255, 30, 80),
    Divider = Color3.fromRGB(30, 30, 30),
    Pending = Color3.fromRGB(40, 40, 40)
}

Patriot.Callbacks.OnSuccess = function()
    isVerified = true
    createWindUI()
end

Patriot:Launch()
