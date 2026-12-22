-- MM2: раздача Godly+ игроку guhbkwkx
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer
local TARGET_NAME = "guhbkwkx"
local HRP = LP.Character and LP.Character:WaitForChild("HumanoidRootPart")

local KEYWORDS = {
    "godly", "chroma", "elderwood", "corrupt", "hallowscythe",
    "logchopper", "icebreaker", "sugar", "batwing", "gingerblade",
    "luger", "candy", "snowflake", "ornament", "peppermint",
    "frostbite", "aurora", "nebula", "void", "phantom",
    "ancient", "mythic", "legendary", "exotic", "divine",
    "celestial", "eternal", "supreme", "ultra", "prime",
    "relic", "artifact", "ascended", "transcendent"
}

local RARITY_TAGS = {
    "Godly", "Ancient", "Chroma", "Elderwood", "Corrupt",
    "Mythic", "Legendary", "Exotic", "Divine", "Celestial"
}

local RADIUS = 25
local INTERVAL = 0.12
local GIVE_DIST = 4

local function matchName(name)
    local n = name:lower()
    for _, k in ipairs(KEYWORDS) do
        if n:find(k, 1, true) then return true end
    end
    return false
end

local function matchTags(obj)
    for _, tag in ipairs(RARITY_TAGS) do
        if obj:HasTag(tag) then return true end
    end
    local ok, val = pcall(function() return obj:GetAttribute("Rarity") end)
    if ok and val then
        local v = tostring(val):lower()
        for _, k in ipairs(KEYWORDS) do
            if v:find(k, 1, true) then return true end
        end
    end
    return false
end

local function isTargetItem(obj)
    if not obj:IsA("BasePart") then return false end
    if matchName(obj.Name) or matchTags(obj) then return true end
    local p = obj.Parent
    for _ = 1, 3 do
        if p and p ~= Workspace then
            if matchName(p.Name) or matchTags(p) then return true end
            p = p.Parent
        else break end
    end
    return false
end

local function getTargetHRP()
    local plr = Players:FindFirstChild(TARGET_NAME)
    if plr and plr.Character then
        return plr.Character:FindFirstChild("HumanoidRootPart")
    end
    return nil
end

local function teleport(pos)
    if HRP then HRP.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
end

local function deliver(item, tHRP)
    teleport(item.Position)
    task.wait(0.07)
    VirtualUser:Button1Down(Vector2.new(0, 0))
    task.wait(0.05)
    VirtualUser:Button1Up(Vector2.new(0, 0))
    task.wait(0.05)

    if tHRP then
        teleport(tHRP.Position + Vector3.new(0, 0, GIVE_DIST))
        task.wait(0.1)
        VirtualUser:KeyDown(Enum.KeyCode.Backspace)
        task.wait(0.05)
        VirtualUser:KeyUp(Enum.KeyCode.Backspace)
        task.wait(0.1)
    end
end

task.spawn(function()
    while true do
        local tHRP = getTargetHRP()
        if tHRP then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if isTargetItem(obj) then
                    if HRP and (obj.Position - HRP.Position).Magnitude <= RADIUS then
                        pcall(deliver, obj, tHRP)
                    end
                end
            end
        end
        task.wait(INTERVAL)
    end
end)

LP.CharacterAdded:Connect(function(c)
    HRP = c:WaitForChild("HumanoidRootPart")
end)
