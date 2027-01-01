-- SAB COLOR PREDICTOR V4 - 6 COLORS
-- Statistical tracker for observed outcomes.
-- IMPORTANT: This cannot know the next result of an independent server RNG.
-- It estimates from observed history only; percentages are descriptive estimates.

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

local GUI_NAME = "SABColorPredictorV4"
local COLORS = {
    "Red", "Orange", "Yellow", "Green", "Blue", "Purple"
}
local RGB = {
    Red = Color3.fromRGB(240, 70, 70),
    Orange = Color3.fromRGB(255, 145, 55),
    Yellow = Color3.fromRGB(245, 215, 65),
    Green = Color3.fromRGB(75, 205, 115),
    Blue = Color3.fromRGB(75, 145, 245),
    Purple = Color3.fromRGB(175, 105, 235)
}

local old = CoreGui:FindFirstChild(GUI_NAME)
if old then old:Destroy() end

local history = {}
local counts = {}
for _, name in ipairs(COLORS) do counts[name] = 0 end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(310, 390)
main.Position = UDim2.new(0.5, -155, 0.22, 0)
main.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 13)

local function label(parent, text, size, pos, fontSize, color)
    local obj = Instance.new("TextLabel")
    obj.BackgroundTransparency = 1
    obj.Size = size
    obj.Position = pos
    obj.Text = text
    obj.TextColor3 = color or Color3.fromRGB(235, 238, 245)
    obj.Font = Enum.Font.Gotham
    obj.TextSize = fontSize
    obj.TextWrapped = true
    obj.Parent = parent
    return obj
end

label(main, "SAB COLOR PREDICTOR V4", UDim2.new(1, -20, 0, 30),
    UDim2.fromOffset(10, 8), 17, Color3.new(1,1,1)).Font = Enum.Font.GothamBold

local prediction = label(main, "PREDICTION: Waiting for results", UDim2.new(1, -20, 0, 48),
    UDim2.fromOffset(10, 43), 16, Color3.fromRGB(120, 210, 255))
prediction.Font = Enum.Font.GothamBold

local confidence = label(main, "Estimate: not enough data", UDim2.new(1, -20, 0, 24),
    UDim2.fromOffset(10, 91), 12, Color3.fromRGB(185, 190, 205))

label(main, "ADD OBSERVED RESULT", UDim2.new(1, -20, 0, 22),
    UDim2.fromOffset(10, 120), 12, Color3.fromRGB(190, 195, 210)).Font = Enum.Font.GothamBold

local buttons = {}
for i, name in ipairs(COLORS) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(88, 34)
    b.Position = UDim2.fromOffset(10 + ((i-1)%3)*98, 147 + math.floor((i-1)/3)*42)
    b.BackgroundColor3 = RGB[name]
    b.Text = name
    b.TextColor3 = Color3.fromRGB(20,20,25)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    buttons[name] = b
end

local stats = label(main, "History: 0 results", UDim2.new(1, -20, 0, 25),
    UDim2.fromOffset(10, 235), 12, Color3.fromRGB(210,215,225))
local bars = {}
for i, name in ipairs(COLORS) do
    local line = label(main, name .. "  0.0%", UDim2.fromOffset(105, 20),
        UDim2.fromOffset(12 + ((i-1)%2)*150, 265 + math.floor((i-1)/2)*25), 11, RGB[name])
    line.TextXAlignment = Enum.TextXAlignment.Left
    bars[name] = line
end

local reset = Instance.new("TextButton")
reset.Size = UDim2.fromOffset(130, 30)
reset.Position = UDim2.new(0.5, -65, 1, -38)
reset.BackgroundColor3 = Color3.fromRGB(65, 75, 95)
reset.Text = "RESET HISTORY"
reset.TextColor3 = Color3.new(1,1,1)
reset.Font = Enum.Font.GothamBold
reset.TextSize = 12
reset.Parent = main
Instance.new("UICorner", reset).CornerRadius = UDim.new(0, 7)

local function update()
    local total = #history
    stats.Text = "History: " .. total .. " results"
    for _, name in ipairs(COLORS) do
        local pct = total > 0 and counts[name] / total * 100 or 0
        bars[name].Text = string.format("%s  %.1f%%", name, pct)
    end

    if total < 5 then
        prediction.Text = "PREDICTION: Need more results"
        prediction.TextColor3 = Color3.fromRGB(120,210,255)
        confidence.Text = "Add at least 5 observed outcomes"
        return
    end

    -- Laplace-smoothed frequency estimate (1 pseudo-count per color).
    local bestName, bestScore = COLORS[1], -1
    local denominator = total + #COLORS
    for _, name in ipairs(COLORS) do
        local score = (counts[name] + 1) / denominator
        if score > bestScore then
            bestName, bestScore = name, score
        end
    end

    prediction.Text = "MOST FREQUENT: " .. string.upper(bestName)
    prediction.TextColor3 = RGB[bestName]
    confidence.Text = string.format(
        "Historical estimate: %.1f%% • not a guaranteed next result",
        bestScore * 100
    )
end

local function addResult(name)
    if not counts[name] then return end
    table.insert(history, name)
    counts[name] = counts[name] + 1
    update()
end

for name, button in pairs(buttons) do
    button.Activated:Connect(function()
        addResult(name)
    end)
end

reset.Activated:Connect(function()
    table.clear(history)
    for _, name in ipairs(COLORS) do counts[name] = 0 end
    update()
end)

update()
