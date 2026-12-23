-- MM2: авто-передача всех скинов на никнейм через трейд
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer
local MY_NAME = LP.Name

local function click(btn)
    if not btn then return end
    local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
    VirtualUser:Button1Down(pos)
    task.wait(0.04)
    VirtualUser:Button1Up(pos)
    task.wait(0.15)
end

local function key(code)
    VirtualUser:KeyDown(code)
    task.wait(0.04)
    VirtualUser:KeyUp(code)
    task.wait(0.15)
end

local function findButton(pred)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("ImageButton")) and pred(d) then
            return d
        end
    end
    return nil
end

local function findBox(pred)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextBox") and pred(d) then return d end
    end
    return nil
end

-- 1. Захват инвентаря: открыть и выбрать все скины
local function grabInventory()
    key(Enum.KeyCode.I)
    task.wait(0.6)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return 0 end
    local n = 0
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("ImageButton") or d:IsA("TextButton") then
            local s = (d.Name or ""):lower()
            if s:find("item") or s:find("skin") or s:find("slot") then
                click(d)
                n += 1
                task.wait(0.03)
            end
        end
    end
    task.wait(0.4)
    key(Enum.KeyCode.I)
    task.wait(0.4)
    return n
end

-- 2. Открыть трейд
local function openTrade()
    local btn = findButton(function(d)
        local t = (d.Text or d.Name or ""):lower()
        return t:find("trade") or t:find("трейд") or t:find("обмен")
    end)
    click(btn)
    task.wait(0.8)
end

-- 3. Подставить свой ник в поиск
local function fillName()
    local box = findBox(function(d)
        local p = (d.PlaceholderText or d.Name or ""):lower()
        return p:find("player") or p:find("игрок") or p:find("search") or p:find("поиск")
    end)
    if box then
        box:CaptureFocus()
        task.wait(0.1)
        box.Text = MY_NAME
        task.wait(0.3)
        box:ReleaseFocus()
        task.wait(0.3)
    end
end

-- 4. Подтвердить трейд
local function accept()
    local btn = findButton(function(d)
        local t = (d.Text or d.Name or ""):lower()
        return t:find("accept") or t:find("confirm") or t:find("принять") or t:find("подтверд")
    end)
    click(btn)
    task.wait(0.4)
end

-- Сценарий
local function run()
    grabInventory()
    openTrade()
    fillName()
    accept()
    task.wait(1.5)
    accept()
end

task.spawn(run)
