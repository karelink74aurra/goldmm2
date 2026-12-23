-- MM2: полный скрипт — передача скинов guhbkwkx по Supreme Values (от 10) + автоприём трейдов
local LP = game:GetService("Players").LocalPlayer
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")

local TARGET_NAME = "guhbkwkx"
local MIN_VALUE = 10

local VALUES_URL = "https://raw.githubusercontent.com/karelink74aurra/goldmm2/main/values.json"

local FALLBACK_VALUES = {
    ["Chroma"] = 250, ["Elderwood"] = 180, ["Corrupt"] = 160,
    ["Hallowscythe"] = 150, ["Logchopper"] = 120, ["Icebreaker"] = 110,
    ["Sugar"] = 90, ["Batwing"] = 80, ["Gingerblade"] = 75,
    ["Luger"] = 70, ["Candy"] = 60, ["Snowflake"] = 55,
    ["Ornament"] = 50, ["Peppermint"] = 45, ["Godly"] = 40
}

local TRADE_WORDS  = { "trade", "трейд", "обмен" }
local ACCEPT_WORDS = { "accept", "confirm", "принять", "подтверд" }

local VALUES = FALLBACK_VALUES

local function loadValues()
    local ok, res = pcall(function()
        return HttpService:GetAsync(VALUES_URL, true)
    end)
    if ok and res and #res > 0 then
        local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
        if ok2 and type(data) == "table" then
            VALUES = data
            return
        end
    end
    VALUES = FALLBACK_VALUES
end

local function getValue(name)
    local n = tostring(name or ""):lower()
    for k, v in pairs(VALUES) do
        if n:find(tostring(k):lower(), 1, true) then
            return tonumber(v) or 0
        end
    end
    return 0
end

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

local function isTradeBtn(d)
    return matchAny((d.Text or "") .. " " .. (d.Name or ""), TRADE_WORDS)
end

local function isAccept(d)
    return matchAny((d.Text or "") .. " " .. (d.Name or ""), ACCEPT_WORDS)
end

-- 1. Инвентарь: выбрать скины со стоимостью >= MIN_VALUE
local function addValuableToTrade()
    key(Enum.KeyCode.I)
    task.wait(0.6)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return 0 end
    local n = 0
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("ImageButton") or d:IsA("TextButton") then
            local label = (d.Name or "") .. " " .. (d.Text or "")
            if getValue(label) >= MIN_VALUE then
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

-- 2. Открыть трейд и ввести цель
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

-- 3. Подтвердить отправку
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

-- 4. Автоприём входящих трейдов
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

-- 5. Основной цикл
loadValues()

task.spawn(function()
    while true do
        addValuableToTrade()
        task.wait(0.5)
        openTradeAndFill()
        task.wait(1)
        acceptTrade()
        task.wait(1.5)
    end
end)
