-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Variables
local AimbotEnabled = false
local IsAiming = false

-- GUI Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MobileAimbotGui"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- Главное меню
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -110, 0.3, -80)
MainFrame.Size = UDim2.new(0, 220, 0, 160)
MainFrame.Active = true

-- Скругление углов меню
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Шапка для перетаскивания меню
local TitleBar = Instance.new("TextButton")
TitleBar.Name = "TitleBar"
TitleBar.Parent = MainFrame
TitleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TitleBar.BorderSizePixel = 0
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.Font = Enum.Font.SourceSansBold
TitleBar.Text = "Delta Aimbot Menu"
TitleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleBar.TextSize = 16

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = TitleBar

-- Кнопка включения/выключения аима
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = MainFrame
ToggleButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
ToggleButton.BorderSizePixel = 0
ToggleButton.Position = UDim2.new(0.1, 0, 0.3, 0)
ToggleButton.Size = UDim2.new(0.8, 0, 0, 45)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "Aimbot: OFF"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 16

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 6)
ToggleCorner.Parent = ToggleButton

-- Мобильная кнопка захвата цели (Lock Button), которая вешается на экран
local AimButton = Instance.new("TextButton")
AimButton.Name = "AimButton"
AimButton.Parent = ScreenGui
AimButton.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
AimButton.BackgroundTransparency = 0.4
AimButton.BorderSizePixel = 0
AimButton.Position = UDim2.new(0.8, 0, 0.6, 0)
AimButton.Size = UDim2.new(0, 75, 0, 75)
AimButton.Font = Enum.Font.SourceSansBold
AimButton.Text = "AIM"
AimButton.TextColor3 = Color3.fromRGB(255, 255, 255)
AimButton.TextSize = 20
AimButton.Visible = false -- Скрыта, пока аим выключен

local AimCorner = Instance.new("UICorner")
AimCorner.CornerRadius = UDim.new(1, 0) -- Делает кнопку круглой
AimCorner.Parent = AimButton

-- Функция перетаскивания меню пальцем
local dragging, dragInput, dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
		
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

TitleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- Управление кнопкой включения
ToggleButton.MouseButton1Click:Connect(function()
	AimbotEnabled = not AimbotEnabled
	if AimbotEnabled then
		ToggleButton.Text = "Aimbot: ON"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
		AimButton.Visible = true
	else
		ToggleButton.Text = "Aimbot: OFF"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
		AimButton.Visible = false
		IsAiming = false
	end
end)

-- Обработка нажатия на плавающую кнопку прицеливания
AimButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		IsAiming = true
	end
end)

AimButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		IsAiming = false
	end
end)

-- Функция поиска ближайшего игрока
local function getClosestPlayer()
	local closestPlayer = nil
	local shortestDistance = math.huge

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				if player.Team ~= LocalPlayer.Team or not player.Team then
					local pos, onScreen = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
					if onScreen then
						local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
						local distance = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
						
						if distance < shortestDistance then
							shortestDistance = distance
							closestPlayer = player.Character.HumanoidRootPart
						end
					end
				end
			end
		end
	end

	return closestPlayer
end

-- Основной цикл аимбота
RunService.RenderStepped:Connect(function()
	if AimbotEnabled and IsAiming then
		local targetPart = getClosestPlayer()
		if targetPart then
			Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
		end
	end
end)
