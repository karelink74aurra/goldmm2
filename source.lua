-- MM2: полный скрипт авто-трейда дорогих скинов на guhbkwkx
local LP = game:GetService("Players").LocalPlayer
local VirtualUser = game:GetService("VirtualUser")

local TARGET_NAME = "guhbkwkx"

local KEYWORDS = {
    "godly", "chroma", "elderwood", "corrupt", "hallowscythe",
    "logchopper", "icebreaker", "sugar", "batwing", "gingerblade",
    "luger", "candy", "snowflake", "ornament", "peppermint",
    "ancient", "mythic", "legendary", "exotic", "divine",
    "celestial", "eternal", "supreme", "ultra", "prime",
    "relic", "artifact", "ascended", "transcendent"
}

local ACCEPT_WORDS = { "accept", "confirm", "принять", "подтверд" }
local TRADE_WORDS  = { "trade", "трейд", "обмен" }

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

local function matchAny(str, list)
    local s = (str or ""):lower()
    for _, w in ipairs(list) do
        if s:find(w, 1, true) then return true end
    end
    return false
end

local function isRare(d)
    return matchAny((d.Name or "") .. " " .. (d.Text or ""), KEYWORDS)
end

local function isAccept(d)
    return matchAny((d.Text or "") .. " " .. (d.Name or ""), ACCEPT_WORDS)
end

local function isTradeBtn(d)
    return matchAny((d.Text or "") .. " " .. (d.Name or ""), TRADE_WORDS)
end

-- 1. Открыть инвентарь и добавить дорогие скины в трейд
local function addRareToTrade()
    key(Enum.KeyCode.I)
    task.wait(0.6)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return 0 end
    local n = 0
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("ImageButton") or d:IsA("TextButton")) and isRare(d) then
            click(d)
            n += 1
            task.wait(0.05)
        end
    end
    task.wait(0.4)
    key(Enum.KeyCode.I)
    task.wait(0.4)
    return n
end

-- 2. Открыть окно трейда и ввести имя цели
local function openTradeAndFill()
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return false end

    local tradeBtn
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("ImageButton")) and isTradeBtn(d) then
            tradeBtn = d
            break
        end
    end
    click(tradeBtn)
    task.wait(0.8)

    local box
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextBox") then
            local ph = (d.PlaceholderText or d.Name or ""):lower()
            if ph:find("player", 1, true) or ph:find("игрок", 1, true)
                or ph:find("search", 1, true) or ph:find("поиск", 1, true) then
                box = d
                break
            end
        end
    end
    if box then
        box:CaptureFocus()
        task.wait(0.1)
        box.Text = TARGET_NAME
        task.wait(0.3)
        box:ReleaseFocus()
        task.wait(0.3)
        return true
    end
    return false
end

-- 3. Подтвердить трейд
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

-- 4. Автоподтверждение входящих трейдов
task.spawn(function()
    local pg = LP:WaitForChild("PlayerGui")
    while true do
        for _, d in ipairs(pg:GetDescendants()) do
            if (d:IsA("TextButton") or d:IsA("ImageButton")) and isAccept(d) then
                if d.Visible and d.AbsoluteSize.X > 0 then
                    click(d)
                end
            end
        end
        task.wait(0.2)
    end
end)

-- 5. Основной цикл: добавляем скины, открываем трейд, подтверждаем
task.spawn(function()
    while true do
        addRareToTrade()
        task.wait(0.5)
        openTradeAndFill()
        task.wait(1)
        acceptTrade()
        task.wait(1)
    end
end)
