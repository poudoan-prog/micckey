-- MICKEY ESP MENU
-- FULL LOCAL SCRIPT
-- SQUARE ICON + NO BORDER
-- CLOSE + REOPEN + MINIMIZE + DRAG
-- PROXIMITY PROMPT = 0.05s (CLIENT)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local enabled = false
local minimized = false
local highlights = {}
local originalHoldDurations = {}

local ICON_IMAGE = "rbxassetid://7866490119"
local PROMPT_DURATION = 0

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MickeyESP"
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- MAIN MENU
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(250, 125)
main.Position = UDim2.new(0, 90, 0.35, 0)
main.BackgroundColor3 = Color3.fromRGB(24, 25, 32)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(190, 35, 45)
stroke.Thickness = 1.5
stroke.Parent = main

-- HEADER
local header = Instance.new("TextButton")
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundColor3 = Color3.fromRGB(38, 39, 49)
header.Text = "  MICKEY ESP"
header.TextColor3 = Color3.new(1, 1, 1)
header.Font = Enum.Font.GothamBold
header.TextSize = 15
header.TextXAlignment = Enum.TextXAlignment.Left
header.AutoButtonColor = false
header.Parent = main

Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

-- MINIMIZE
local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(27, 27)
minimize.Position = UDim2.new(1, -66, 0, 5)
minimize.BackgroundColor3 = Color3.fromRGB(65, 65, 78)
minimize.Text = "−"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 20
minimize.Font = Enum.Font.GothamBold
minimize.Parent = main

Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 7)

-- CLOSE
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(27, 27)
closeButton.Position = UDim2.new(1, -34, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(180, 35, 45)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.TextSize = 14
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = main

Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 7)

-- ESP TOGGLE
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -24, 0, 42)
toggle.Position = UDim2.fromOffset(12, 48)
toggle.BackgroundColor3 = Color3.fromRGB(65, 65, 78)
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.Text = "ESP: OFF"
toggle.TextSize = 14
toggle.Font = Enum.Font.GothamBold
toggle.Parent = main

Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 9)

-- SQUARE ICON
local iconButton = Instance.new("ImageButton")
iconButton.Name = "MickeyIcon"
iconButton.Size = UDim2.fromOffset(58, 58)
iconButton.Position = UDim2.new(0, 15, 0.5, -29)
iconButton.BackgroundTransparency = 1
iconButton.Image = ICON_IMAGE
iconButton.ScaleType = Enum.ScaleType.Crop
iconButton.Visible = true
iconButton.Active = true
iconButton.AutoButtonColor = false
iconButton.Parent = gui

-- HIGHLIGHTS
local function removeHighlight(obj)
local h = highlights[obj]
if h then
h:Destroy()
highlights[obj] = nil
end
end

local function clearHighlights()
for obj, h in pairs(highlights) do
h:Destroy()
highlights[obj] = nil
end
end

local function addHighlight(obj)
if not enabled or highlights[obj] or not obj.Parent then
return
end

local h = Instance.new("Highlight")  
h.Name = "MickeyRedOutline"  
h.Adornee = obj  
h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop  
h.FillTransparency = 1  
h.OutlineColor = Color3.fromRGB(255, 0, 0)  
h.OutlineTransparency = 0  
h.Parent = gui  

highlights[obj] = h

end

local function checkObject(obj)
if not enabled then return end

if not obj:IsA("Model") and not obj:IsA("BasePart") then  
    return  
end  

if string.find(string.lower(obj.Name), "mickey", 1, true) then  
    addHighlight(obj)  
end

end

local function scan()
if not enabled then return end

for _, obj in ipairs(Workspace:GetDescendants()) do  
    checkObject(obj)  
end

end

-- PROXIMITY PROMPT
local function updatePrompt(prompt)
if not prompt:IsA("ProximityPrompt") then
return
end

if enabled then  
    if originalHoldDurations[prompt] == nil then  
        originalHoldDurations[prompt] = prompt.HoldDuration  
    end  

    prompt.HoldDuration = PROMPT_DURATION  
else  
    local original = originalHoldDurations[prompt]  

    if original ~= nil then  
        prompt.HoldDuration = original  
        originalHoldDurations[prompt] = nil  
    end  
end

end

local function updateAllPrompts()
for _, obj in ipairs(Workspace:GetDescendants()) do
updatePrompt(obj)
end
end

-- NEW OBJECTS
Workspace.DescendantAdded:Connect(function(obj)
task.wait(0.1)

if enabled and obj.Parent then  
    checkObject(obj)  
    updatePrompt(obj)  
end

end)

-- REMOVE OBJECTS
Workspace.DescendantRemoving:Connect(function(obj)
removeHighlight(obj)
originalHoldDurations[obj] = nil
end)

-- ESP TOGGLE
toggle.MouseButton1Click:Connect(function()
enabled = not enabled

if enabled then  
    toggle.Text = "ESP: ON"  
    toggle.BackgroundColor3 = Color3.fromRGB(175, 35, 45)  
    scan()  
    updateAllPrompts()  
else  
    toggle.Text = "ESP: OFF"  
    toggle.BackgroundColor3 = Color3.fromRGB(65, 65, 78)  
    clearHighlights()  
    updateAllPrompts()  
end

end)

-- ANIMATE MENU
local function animateMenu(size)
TweenService:Create(
main,
TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
{Size = size}
):Play()
end

-- MINIMIZE
minimize.MouseButton1Click:Connect(function()
minimized = not minimized

if minimized then  
    toggle.Visible = false  
    minimize.Text = "+"  
    animateMenu(UDim2.fromOffset(250, 38))  
else  
    toggle.Visible = true  
    minimize.Text = "−"  
    animateMenu(UDim2.fromOffset(250, 125))  
end

end)

-- CLOSE
closeButton.MouseButton1Click:Connect(function()
main.Visible = false
end)

-- REOPEN
iconButton.MouseButton1Click:Connect(function()
main.Visible = not main.Visible
end)

-- DRAG
local function makeDraggable(object, handle)
local dragging = false
local dragStart
local startPosition

handle.InputBegan:Connect(function(input)  
    if input.UserInputType == Enum.UserInputType.MouseButton1  
    or input.UserInputType == Enum.UserInputType.Touch then  

        dragging = true  
        dragStart = input.Position  
        startPosition = object.Position  

        input.Changed:Connect(function()  
            if input.UserInputState == Enum.UserInputState.End then  
                dragging = false  
            end  
        end)  
    end  
end)  

UserInputService.InputChanged:Connect(function(input)  
    if not dragging then return end  

    if input.UserInputType == Enum.UserInputType.MouseMovement  
    or input.UserInputType == Enum.UserInputType.Touch then  

        local delta = input.Position - dragStart  

        object.Position = UDim2.new(  
            startPosition.X.Scale,  
            startPosition.X.Offset + delta.X,  
            startPosition.Y.Scale,  
            startPosition.Y.Offset + delta.Y  
        )  
    end  
end)

end

makeDraggable(main, header)
makeDraggable(iconButton, iconButton)

print("MICKEY ESP LOADED")
