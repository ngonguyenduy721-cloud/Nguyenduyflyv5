local player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

-- ================= FPS =================
local fpsGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.new(0, 180, 0, 30)
fpsLabel.Position = UDim2.new(0, 10, 0, 10)
fpsLabel.BackgroundTransparency = 1
fpsLabel.TextScaled = true
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextColor3 = Color3.fromRGB(255,255,255)
fpsLabel.Parent = fpsGui

local fps = 0
local alpha = 0.1

RunService.RenderStepped:Connect(function(dt)
	local current = 1/dt
	fps = fps + (current - fps)*alpha
	fpsLabel.Text = "FPS: "..math.floor(fps)
end)

-- ================= FLY GUI =================
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 140)
frame.Position = UDim2.new(0.3, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(40,40,40)
frame.Parent = gui

-- DRAG
local dragging, dragInput, dragStart, startPos

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

frame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UIS.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- TITLE cầu vồng
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "Nguyenminhduy v5"
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local gradient = Instance.new("UIGradient", title)

RunService.RenderStepped:Connect(function()
	local t = tick()*0.3
	gradient.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromHSV(t%1,1,1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV((t+0.5)%1,1,1))
	}
end)

-- BUTTON
local function btn(text,x,y)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0,60,0,30)
	b.Position = UDim2.new(0,x,0,y)
	b.Text = text
	b.BackgroundColor3 = Color3.fromRGB(120,120,120)
	b.TextScaled = true
	b.Parent = frame
	return b
end

local bX = btn("X",0,30)
local bUp = btn("UP",0,65)
local bDown = btn("DOWN",0,100)

local bPlus = btn("+",65,65)
local bMinus = btn("-",65,100)

local bSpeed = btn("1",130,100)
local bFly = btn("FLY",195,100)

-- ================= FIX NHẢY SỐ =================
local debounce = false

local function safeClick(func)
	if debounce then return end
	debounce = true
	func()
	task.wait(0.15)
	debounce = false
end

-- ================= FLY =================
local flying = false
local speed = 1
local bg, bv

local function startFly()
	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	bg = Instance.new("BodyGyro", hrp)
	bv = Instance.new("BodyVelocity", hrp)

	bg.MaxTorque = Vector3.new(9e9,9e9,9e9)
	bv.MaxForce = Vector3.new(9e9,9e9,9e9)

	RunService.RenderStepped:Connect(function()
		if flying and hrp then
			bv.Velocity = workspace.CurrentCamera.CFrame.LookVector * (speed*50)
			bg.CFrame = workspace.CurrentCamera.CFrame
		end
	end)
end

local function stopFly()
	if bg then bg:Destroy() end
	if bv then bv:Destroy() end
end

-- EVENTS
bFly.MouseButton1Click:Connect(function()
	flying = not flying
	if flying then startFly() else stopFly() end
end)

bPlus.MouseButton1Click:Connect(function()
	safeClick(function()
		speed += 1
		bSpeed.Text = tostring(speed)
	end)
end)

bMinus.MouseButton1Click:Connect(function()
	safeClick(function()
		speed = math.max(1, speed-1)
		bSpeed.Text = tostring(speed)
	end)
end)

bUp.MouseButton1Click:Connect(function()
	safeClick(function()
		speed += 1
		bSpeed.Text = tostring(speed)
	end)
end)

bDown.MouseButton1Click:Connect(function()
	safeClick(function()
		speed = math.max(1, speed-1)
		bSpeed.Text = tostring(speed)
	end)
end)

bX.MouseButton1Click:Connect(function()
	gui:Destroy()
end)