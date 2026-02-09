-- =========================================
-- AUTO ELEMENT PICKER (UNIVERSAL AFK MODE)
-- =========================================

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer

------------------------------------------------
-- ELEMENT LIST
------------------------------------------------

local AllElements = {
    "Fire","Water","Earth","Air","Ice","Light","Electric","Gravity",
    "Nature","Poison","Metal","Shadow","Time","Space","Heart",
    "Celestial","Ghost"
}

------------------------------------------------
-- CONFIG
------------------------------------------------

_G.AutoPickEnabled = false

local Wanted = {}
for _, el in ipairs(AllElements) do
    Wanted[el] = false
end

local ScanDelay = 0.7
local MaxDistance = 8

------------------------------------------------
-- UNIVERSAL GET PLOT
------------------------------------------------

local function GetPlot()

    local myName = LP.Name:lower()
    local myId = tostring(LP.UserId)

    for _, plot in ipairs(Workspace.Plots:GetChildren()) do

        for _, gui in ipairs(plot:GetDescendants()) do

            if gui:IsA("TextLabel") or gui:IsA("TextButton") then

                local txt = (gui.Text or ""):lower()
                txt = txt:gsub("@",""):gsub("%s+","")

                if txt:find(myName,1,true) or txt:find(myId,1,true) then
                    return plot
                end

            end

        end

    end

end

------------------------------------------------
-- WAIT FOR PLOT
------------------------------------------------

local Plot

repeat
    Plot = GetPlot()
    task.wait(1)
until Plot

print("[AUTO] Plot:", Plot.Name)

------------------------------------------------
-- GET ELEMENT
------------------------------------------------

local function GetElement(plot)

    local folder = plot:FindFirstChild("element")
    if not folder then return end

    for _, model in ipairs(folder:GetChildren()) do

        local board = model:FindFirstChild("elementBillboard", true)

        if board then

            local name = board:FindFirstChild("name", true)

            if name and name.Text then
                return name.Text, model
            end

        end

    end

end

------------------------------------------------
-- GET PICKUP PROMPT
------------------------------------------------

local function GetPickup(model)

    return model:FindFirstChildWhichIsA("ProximityPrompt", true)

end

------------------------------------------------
-- DISTANCE CHECK
------------------------------------------------

local function IsNear(part)

    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp then return false end

    return (hrp.Position - part.Position).Magnitude <= MaxDistance

end

------------------------------------------------
-- GET MONEY
------------------------------------------------

local function GetMoney()

    local stats = LP:FindFirstChild("leaderstats")
    if not stats then return nil end

    for _, v in ipairs(stats:GetChildren()) do
        if v:IsA("IntValue") or v:IsA("NumberValue") then
            return v.Value
        end
    end

end

------------------------------------------------
-- GET PRICE
------------------------------------------------

local function GetPrice(model)

    local board = model:FindFirstChild("elementBillboard", true)
    if not board then return nil end

    local price = board:FindFirstChild("price", true)
    if not price or not price.Text then return nil end

    local num = price.Text:match("%d+")
    if num then
        return tonumber(num)
    end

end

------------------------------------------------
-- UI
------------------------------------------------

local gui = Instance.new("ScreenGui", LP.PlayerGui)
gui.Name = "AutoPickUI"
gui.ResetOnSpawn = false

-- Main
local main = Instance.new("Frame", gui)
main.Size = UDim2.fromScale(0.28,0.45)
main.Position = UDim2.fromScale(0.03,0.25)
main.BackgroundColor3 = Color3.fromRGB(25,25,25)
main.Active = true
main.Draggable = true

Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

-- Title
local title = Instance.new("TextLabel", main)
title.Size = UDim2.fromScale(1,0.1)
title.BackgroundTransparency = 1
title.Text = "Auto Element AFK (Universal)"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextScaled = true

-- Status
local status = Instance.new("TextLabel", main)
status.Size = UDim2.fromScale(1,0.07)
status.Position = UDim2.fromScale(0,0.1)
status.BackgroundTransparency = 1
status.Text = "Status: OFF"
status.TextColor3 = Color3.fromRGB(255,80,80)
status.Font = Enum.Font.Gotham
status.TextScaled = true

-- Toggle
local toggle = Instance.new("TextButton", main)
toggle.Size = UDim2.fromScale(0.8,0.08)
toggle.Position = UDim2.fromScale(0.1,0.18)
toggle.Text = "ENABLE"
toggle.Font = Enum.Font.GothamBold
toggle.TextScaled = true
toggle.BackgroundColor3 = Color3.fromRGB(60,180,80)
toggle.TextColor3 = Color3.new(1,1,1)

Instance.new("UICorner", toggle).CornerRadius = UDim.new(0,10)

------------------------------------------------
-- LIST
------------------------------------------------

local list = Instance.new("ScrollingFrame", main)
list.Size = UDim2.fromScale(0.9,0.65)
list.Position = UDim2.fromScale(0.05,0.3)
list.CanvasSize = UDim2.new(0,0,0,0)
list.ScrollBarThickness = 6
list.BackgroundTransparency = 1

local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0,6)

------------------------------------------------
-- TOGGLE
------------------------------------------------

toggle.MouseButton1Click:Connect(function()

    _G.AutoPickEnabled = not _G.AutoPickEnabled

    if _G.AutoPickEnabled then
        status.Text = "Status: ON"
        status.TextColor3 = Color3.fromRGB(80,255,120)
        toggle.Text = "DISABLE"
        toggle.BackgroundColor3 = Color3.fromRGB(200,70,70)
    else
        status.Text = "Status: OFF"
        status.TextColor3 = Color3.fromRGB(255,80,80)
        toggle.Text = "ENABLE"
        toggle.BackgroundColor3 = Color3.fromRGB(60,180,80)
    end

end)

------------------------------------------------
-- CREATE BUTTON
------------------------------------------------

local function MakeButton(name)

    local btn = Instance.new("TextButton", list)

    btn.Size = UDim2.new(1,-10,0,36)
    btn.Text = name.." : OFF"
    btn.Font = Enum.Font.GothamBold
    btn.TextScaled = true
    btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
    btn.TextColor3 = Color3.new(1,1,1)

    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)

    btn.MouseButton1Click:Connect(function()

        Wanted[name] = not Wanted[name]

        if Wanted[name] then
            btn.Text = name.." : ON"
            btn.BackgroundColor3 = Color3.fromRGB(70,180,90)
        else
            btn.Text = name.." : OFF"
            btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
        end

    end)

end

------------------------------------------------
-- BUILD LIST
------------------------------------------------

for _, el in ipairs(AllElements) do
    MakeButton(el)
end

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    list.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 10)
end)

------------------------------------------------
-- MAIN LOOP
------------------------------------------------

task.spawn(function()

    print("[AUTO] Universal AFK Ready")

    while true do

        if _G.AutoPickEnabled then

            local name, model = GetElement(Plot)

            if name and Wanted[name] then

                local price = GetPrice(model)
                local money = GetMoney()

                if money and price and money < price then

                    _G.AutoPickEnabled = false

                    status.Text = "STOP (NO MONEY)"
                    status.TextColor3 = Color3.fromRGB(255,180,60)

                    toggle.Text = "ENABLE"
                    toggle.BackgroundColor3 = Color3.fromRGB(60,180,80)

                    warn("[AUTO] GOOD ELEMENT NO MONEY:", name)

                else

                    local prompt = GetPickup(model)

                    if prompt and IsNear(prompt.Parent) then
                        print("[AUTO] Buying:", name)
                        fireproximityprompt(prompt)
                    end

                end

            end

        end

        task.wait(ScanDelay)

    end

end)
