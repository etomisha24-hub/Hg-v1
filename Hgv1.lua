-- LocalScript: три кнопки (Flight, Fling, TP Tool)
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local uis = game:GetService("UserInputService")
local runService = game:GetService("RunService")

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "CustomHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 120, 0, 150)
frame.Position = UDim2.new(0, 20, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
frame.BorderSizePixel = 0
frame.Parent = gui

local function createButton(text, position)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 35)
	btn.Position = position
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 16
	btn.Parent = frame
	return btn
end

local flightBtn = createButton("Flight", UDim2.new(0, 10, 0, 10))
local flingBtn = createButton("Fling", UDim2.new(0, 10, 0, 55))
local tpToolBtn = createButton("TP Tool", UDim2.new(0, 10, 0, 100))

-- ===== Flight =====
local flying = false
local flightConnection = nil
local bg = nil
local bv = nil
local hum = nil

local function startFlight()
	if flying then return end
	local char = player.Character
	if not char then return end
	hum = char:FindFirstChildWhichIsA("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end

	-- BodyGyro для удержания ориентации
	bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(1, 1, 1) * 1e5
	bg.D = 500
	bg.P = 10000
	bg.Parent = root

	-- BodyVelocity для движения
	bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(1, 1, 1) * 1e5
	bv.Velocity = Vector3.zero
	bv.Parent = root

	hum.PlatformStand = true
	flying = true

	-- Обновление каждый кадр
	flightConnection = runService.RenderStepped:Connect(function()
		if not flying then return end
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end

		-- Направление движения относительно камеры
		local cam = workspace.CurrentCamera
		local moveDir = Vector3.zero
		if uis:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
		if uis:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
		if uis:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
		if uis:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
		if uis:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
		if uis:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0, 1, 0) end

		local speed = uis:IsKeyDown(Enum.KeyCode.LeftShift) and 80 or 40
		if moveDir.Magnitude > 0 then
			bv.Velocity = moveDir.Unit * speed
		else
			bv.Velocity = Vector3.zero
		end
		bg.CFrame = CFrame.lookAt(root.Position, root.Position + cam.CFrame.LookVector)
	end)
end

local function stopFlight()
	flying = false
	if flightConnection then
		flightConnection:Disconnect()
		flightConnection = nil
	end
	if bv then bv:Destroy(); bv = nil end
	if bg then bg:Destroy(); bg = nil end
	local char = player.Character
	if char then
		local h = char:FindFirstChildWhichIsA("Humanoid")
		if h then h.PlatformStand = false end
	end
end

flightBtn.MouseButton1Click:Connect(function()
	if flying then
		stopFlight()
		flightBtn.Text = "Flight"
	else
		startFlight()
		flightBtn.Text = "Flight ON"
	end
end)

-- Остановить полёт при смерти
player.CharacterAdded:Connect(function(char)
	if flying then
		stopFlight()
		flightBtn.Text = "Flight"
	end
end)

-- ===== Fling =====
local function flingCharacter(char)
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildWhichIsA("Humanoid")
	if not root or not hum then return end

	-- Сильный импульс в случайном направлении с вращением
	local direction = Vector3.new(
		math.random(-100, 100),
		math.random(50, 150),
		math.random(-100, 100)
	)
	root.AssemblyLinearVelocity = direction * 10
	root.AssemblyAngularVelocity = Vector3.new(
		math.random(-20, 20),
		math.random(-20, 20),
		math.random(-20, 20)
	)

	-- Дополнительный тряска (AngularVelocity на короткое время)
	local av = Instance.new("AngularVelocity")
	av.MaxTorque = Vector3.new(1, 1, 1) * 1e6
	av.AngularVelocity = Vector3.new(
		math.random(-50, 50),
		math.random(-50, 50),
		math.random(-50, 50)
	)
	av.Parent = root
	task.delay(1, function()
		av:Destroy()
	end)

	-- Подбросить с анимацией (опционально)
	hum:ChangeState(Enum.HumanoidStateType.Physics)
	task.wait(0.1)
	hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end

flingBtn.MouseButton1Click:Connect(function()
	local char = player.Character
	if char then
		flingCharacter(char)
	end
end)

-- ===== TP Tool =====
local function giveTPTool()
	local backpack = player:WaitForChild("Backpack")
	-- Проверим, не существует ли уже
	if backpack:FindFirstChild("TP Tool") or (player.Character and player.Character:FindFirstChild("TP Tool")) then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "TP Tool"
	tool.RequiresHandle = true
	tool.ToolTip = "Кликни для телепортации"

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(1, 1.5, 1)
	handle.Shape = Enum.PartType.Cylinder
	handle.BrickColor = BrickColor.new("Bright blue")
	handle.Material = Enum.Material.Neon
	handle.Parent = tool

	-- Локальный скрипт внутри инструмента
	local toolScript = Instance.new("LocalScript")
	toolScript.Name = "TPHandler"
	toolScript.Source = [[
		local tool = script.Parent
		local player = game.Players.LocalPlayer
		local mouse = player:GetMouse()

		tool.Activated:Connect(function()
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and mouse.Hit then
				local pos = mouse.Hit.Position
				-- Телепорт с небольшим смещением вверх, чтобы не провалиться
				root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
			end
		end)
	]]
	toolScript.Parent = tool

	tool.Parent = backpack
end

tpToolBtn.MouseButton1Click:Connect(function()
	giveTPTool()
end)
