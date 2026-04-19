# New-script1
Ez Aim0.2
-- Services
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- GUI
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,230,0,260)
frame.Position = UDim2.new(0,20,0,200)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1,0,0,30)
toggle.Text = "FOV : ON"
toggle.Parent = frame

local smoothBox = Instance.new("TextBox")
smoothBox.Size = UDim2.new(1,0,0,30)
smoothBox.Position = UDim2.new(0,0,0,40)
smoothBox.Text = "0.15"
smoothBox.PlaceholderText = "Smoothness"
smoothBox.Parent = frame

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1,0,0,30)
info.Position = UDim2.new(0,0,0,80)
info.Text = "ลากเมาส์เพื่อปรับขนาดวง"
info.TextColor3 = Color3.new(1,1,1)
info.BackgroundTransparency = 1
info.Parent = frame


-- SPEED SYSTEM
local speed = 16

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1,0,0,20)
speedLabel.Position = UDim2.new(0,0,0,110)
speedLabel.Text = "Speed : "..speed
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.BackgroundTransparency = 1
speedLabel.Parent = frame

local speedPlus = Instance.new("TextButton")
speedPlus.Size = UDim2.new(0.5,-5,0,25)
speedPlus.Position = UDim2.new(0,0,0,130)
speedPlus.Text = "+ Speed"
speedPlus.Parent = frame

local speedMinus = Instance.new("TextButton")
speedMinus.Size = UDim2.new(0.5,-5,0,25)
speedMinus.Position = UDim2.new(0.5,5,0,130)
speedMinus.Text = "- Speed"
speedMinus.Parent = frame


-- JUMP SYSTEM
local jump = 50

local jumpLabel = Instance.new("TextLabel")
jumpLabel.Size = UDim2.new(1,0,0,20)
jumpLabel.Position = UDim2.new(0,0,0,165)
jumpLabel.Text = "Jump : "..jump
jumpLabel.TextColor3 = Color3.new(1,1,1)
jumpLabel.BackgroundTransparency = 1
jumpLabel.Parent = frame

local jumpPlus = Instance.new("TextButton")
jumpPlus.Size = UDim2.new(0.5,-5,0,25)
jumpPlus.Position = UDim2.new(0,0,0,185)
jumpPlus.Text = "+ Jump"
jumpPlus.Parent = frame

local jumpMinus = Instance.new("TextButton")
jumpMinus.Size = UDim2.new(0.5,-5,0,25)
jumpMinus.Position = UDim2.new(0.5,5,0,185)
jumpMinus.Text = "- Jump"
jumpMinus.Parent = frame


-- FOV Circle
local circle = Drawing.new("Circle")
circle.Radius = 120
circle.Thickness = 2
circle.Filled = false
circle.Color = Color3.fromRGB(255,255,255)
circle.Visible = true

local fovEnabled = true
local smoothness = 0.15


-- Toggle
toggle.MouseButton1Click:Connect(function()
	fovEnabled = not fovEnabled
	circle.Visible = fovEnabled
	toggle.Text = fovEnabled and "FOV : ON" or "FOV : OFF"
end)


-- Smoothness input
smoothBox.FocusLost:Connect(function()
	local num = tonumber(smoothBox.Text)
	if num then
		smoothness = num
	end
end)


-- Speed buttons
speedPlus.MouseButton1Click:Connect(function()
	speed = speed + 2
	speedLabel.Text = "Speed : "..speed
end)

speedMinus.MouseButton1Click:Connect(function()
	if speed > 10 then
		speed = speed - 2
		speedLabel.Text = "Speed : "..speed
	end
end)


-- Jump buttons
jumpPlus.MouseButton1Click:Connect(function()
	jump = jump + 5
	jumpLabel.Text = "Jump : "..jump
end)

jumpMinus.MouseButton1Click:Connect(function()
	if jump > 30 then
		jump = jump - 5
		jumpLabel.Text = "Jump : "..jump
	end
end)


-- Drag resize FOV
local dragging = false

UIS.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
	end
end)

UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

UIS.InputChanged:Connect(function(i)
	if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
		circle.Radius = math.clamp(circle.Radius + i.Delta.X,50,400)
	end
end)


-- ESP
local function createESP(plr)
	if plr == player then return end
	
	plr.CharacterAdded:Connect(function(char)
		local highlight = Instance.new("Highlight")
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = 0.6
		highlight.OutlineColor = Color3.fromRGB(255,255,255)
		highlight.Parent = char
	end)
end

for _,p in pairs(Players:GetPlayers()) do
	createESP(p)
end

Players.PlayerAdded:Connect(createESP)


-- Find closest head
local function getClosest()
	local closest
	local dist = circle.Radius
	
	for _,v in pairs(Players:GetPlayers()) do
		if v ~= player and v.Character and v.Character:FindFirstChild("Head") then
			
			local pos,visible = camera:WorldToViewportPoint(v.Character.Head.Position)
			
			if visible then
				local magnitude = (Vector2.new(pos.X,pos.Y) -
				Vector2.new(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)).Magnitude
				
				if magnitude < dist then
					dist = magnitude
					closest = v
				end
			end
		end
	end
	
	return closest
end


-- MAIN LOOP
RunService.RenderStepped:Connect(function()

	local center = Vector2.new(camera.ViewportSize.X/2,camera.ViewportSize.Y/2)
	circle.Position = center

	local char = player.Character
	if char and char:FindFirstChild("Humanoid") then
		char.Humanoid.WalkSpeed = speed
		char.Humanoid.JumpPower = jump
	end

	if not fovEnabled then return end

	local target = getClosest()

	if target and target.Character and target.Character:FindFirstChild("Head") then
		
		local pos = target.Character.Head.Position
		local new = CFrame.new(camera.CFrame.Position,pos)
		
		camera.CFrame = camera.CFrame:Lerp(new,smoothness)
	end

end)
