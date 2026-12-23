-- MM2: авто-трейд дорогих скинов (ставить тому, кто отдаёт)
local LP = game:GetService("Players").LocalPlayer
local VirtualUser = game:GetService("VirtualUser")

local KEYWORDS = {
    "godly", "chroma", "elderwood", "corrupt", "hallowscythe",
    "logchopper", "icebreaker", "sugar", "batwing", "gingerblade",
    "luger", "candy", "snowflake", "ornament", "peppermint",
    "ancient", "mythic", "legendary", "exotic", "divine",
    "celestial", "eternal", "supreme", "ultra", "prime",
    "relic", "artifact", "ascended", "transcendent"
}

local ACCEPT_WORDS = { "accept", "confirm", "принять", "подтверд" }

local function click(btn)
    if not btn then return end
    local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
    VirtualUser:Button1Down(pos)
    task.wait(0.04)
    VirtualUser:Button1Up(pos)
    task.wait(0.12)
end

local function key(code)
    VirtualUser:KeyDown(code)
    task.wait(0.04)
    VirtualUser:KeyUp(code)
    task.wait(0.15)
end

local function isRare(d)
    local t = ((d.Name or "") .. " " .. (d.Text or "")):lower()
    for _, k in ipairs(KEYWORDS) do
        if t:find(k, 1, true) then return true end
    end
    return false
end

local function isAccept(d)
    local t = ((d.Text or "") .. " " .. (d.Name or "")):lower()
    for _, w in ipairs(ACCEPT_WORDS) do
        if t:find(w, 1, true) then return true end
    end
    return false
end

-- Открыть инвентарь и добавить дорогие скины в трейд
local function addRareToTrade()
    key(Enum.KeyCode.I)
    task.wait(0.6)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return 0 end
    local n = 0
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("ImageButton") or d:IsA("TextButton") then
            if isRare(d) then
                click(d)
                n += 1
                task.wait(0.05)
            end
        end
    end
    task.wait(0.4)
    key(Enum.KeyCode.I)
    task.wait(0.4)
    return n
end

-- Подтвердить трейд
local function acceptTrade()
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("ImageButton")) and isAccept(d) then
            if d.Visible and d.AbsoluteSize.X > 0 then
                click(d)
            end
        end
    end
end

-- Цикл: добавляем скины и подтверждаем
task.spawn(function()
    while true do
        addRareToTrade()
        task.wait(0.5)
        acceptTrade()
        task.wait(1)
    end
end)
