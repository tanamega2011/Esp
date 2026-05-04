local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "TitanUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0,50,0,50)
openBtn.Position = UDim2.new(0.5,-25,0.2,0)
openBtn.BackgroundColor3 = Color3.fromRGB(0,0,0)
openBtn.Text = "T"
openBtn.TextColor3 = Color3.new(1,1,1)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 22
openBtn.Parent = gui

Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1,0)

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,220,0,170)
frame.Position = UDim2.new(0.5,-110,0.5,-85)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.Visible = false
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0,18)

local ESP = false
local BODY = false
local NAME = false

local highlights = {}
local nametags = {}

local function clearAll()
	for _,v in pairs(highlights) do
		if v then v:Destroy() end
	end
	for _,v in pairs(nametags) do
		if v then v:Destroy() end
	end
	highlights = {}
	nametags = {}
end

local function updateESP()
	clearAll()
	if not ESP then return end

	for _,plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
			
			if BODY then
				local hl = Instance.new("Highlight")
				hl.FillTransparency = 1
				hl.OutlineColor = Color3.new(1,1,1)
				hl.OutlineTransparency = 0
				hl.Parent = plr.Character
				table.insert(highlights, hl)
			end
			
			if NAME then
				local bill = Instance.new("BillboardGui")
				bill.Size = UDim2.new(0,70,0,18)
				bill.StudsOffset = Vector3.new(0,2,0)
				bill.AlwaysOnTop = true
				bill.Parent = plr.Character.Head
				
				local txt = Instance.new("TextLabel")
				txt.Size = UDim2.new(1,0,1,0)
				txt.BackgroundTransparency = 1
				txt.Text = plr.Name
				txt.TextColor3 = Color3.new(1,1,1)
				txt.TextScaled = false
				txt.TextSize = 13 -- 👈 ปรับเป็น 13
				txt.Font = Enum.Font.GothamBold
				txt.Parent = bill
				
				table.insert(nametags, bill)
			end
		end
	end
end

local function createToggle(name, yPos, callback)
	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(0.6,0,0,40)
	text.Position = UDim2.new(0,15,0,yPos)
	text.BackgroundTransparency = 1
	text.Text = name
	text.TextColor3 = Color3.new(1,1,1)
	text.Font = Enum.Font.Gotham
	text.TextSize = 20
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Parent = frame

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0,30,0,30)
	btn.Position = UDim2.new(1,-55,0,yPos+5)
	btn.BackgroundColor3 = Color3.fromRGB(255,0,0)
	btn.Text = ""
	btn.Parent = frame

	Instance.new("UICorner", btn).CornerRadius = UDim.new(1,0)

	local state = false

	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.BackgroundColor3 = state and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
		callback(state)
	end)
end

createToggle("Esp", 10, function(v)
	ESP = v
	updateESP()
end)

createToggle("Body", 60, function(v)
	BODY = v
	updateESP()
end)

createToggle("Name", 110, function(v)
	NAME = v
	updateESP()
end)

openBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)

local function makeDraggable(obj)
	local dragging, dragInput, dragStart, startPos

	local function update(input)
		local delta = input.Position - dragStart
		obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end

	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = obj.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	obj.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

makeDraggable(openBtn)
makeDraggable(frame)

Players.PlayerAdded:Connect(function()
	task.wait(1)
	updateESP()
end)

Players.PlayerRemoving:Connect(updateESP)

while true do
	task.wait(2)
	updateESP()
end
