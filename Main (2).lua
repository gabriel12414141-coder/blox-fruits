local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "FruitTracker"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(360, 420)
frame.Position = UDim2.new(0, 30, 0.5, -210)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

-- Título
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundTransparency = 1
title.Text = "🍎 FRUTAS SPAWNADAS"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 21
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Lista
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 1, -65)
list.Position = UDim2.fromOffset(10, 55)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = list

-- Atualizar lista
local function atualizarFrutas()

	for _, item in ipairs(list:GetChildren()) do
		if item:IsA("TextButton") or item:IsA("TextLabel") then
			item:Destroy()
		end
	end

	local pasta = Workspace:FindFirstChild("Fruits")
	local quantidade = 0

	if pasta then

		for _, fruta in ipairs(pasta:GetChildren()) do

			if fruta:IsA("Model") or fruta:IsA("BasePart") then

				quantidade += 1

				local posicao

				if fruta:IsA("Model") then
					posicao = fruta:GetPivot().Position
				else
					posicao = fruta.Position
				end

				local texto = string.format(
					"🍎 %s\n📍 X: %.0f | Y: %.0f | Z: %.0f",
					fruta.Name,
					posicao.X,
					posicao.Y,
					posicao.Z
				)

				local item = Instance.new("TextButton")
				item.Size = UDim2.new(1, -5, 0, 60)
				item.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
				item.BorderSizePixel = 0
				item.Text = texto
				item.TextColor3 = Color3.new(1, 1, 1)
				item.TextSize = 15
				item.Font = Enum.Font.Gotham
				item.TextXAlignment = Enum.TextXAlignment.Left
				item.TextYAlignment = Enum.TextYAlignment.Center
				item.Parent = list

				local itemCorner = Instance.new("UICorner")
				itemCorner.CornerRadius = UDim.new(0, 8)
				itemCorner.Parent = item

				-- Clicar mostra a posição no Output
				item.MouseButton1Click:Connect(function()
					if fruta.Parent then
						print(
							"Fruta:",
							fruta.Name,
							"Posição:",
							fruta:GetPivot().Position
						)
					end
				end)
			end
		end
	end

	if quantidade == 0 then

		local vazio = Instance.new("TextLabel")
		vazio.Size = UDim2.new(1, -5, 0, 50)
		vazio.BackgroundTransparency = 1
		vazio.Text = "Nenhuma fruta spawnada."
		vazio.TextColor3 = Color3.fromRGB(180, 180, 180)
		vazio.TextSize = 16
		vazio.Font = Enum.Font.Gotham
		vazio.Parent = list
	end

	list.CanvasSize = UDim2.new(
		0,
		0,
		0,
		layout.AbsoluteContentSize.Y + 10
	)
end

-- Atualiza quando uma fruta aparece/desaparece
local pasta = Workspace:FindFirstChild("Fruits")

if pasta then
	pasta.ChildAdded:Connect(atualizarFrutas)
	pasta.ChildRemoved:Connect(atualizarFrutas)
end

-- Atualização periódica da posição
task.spawn(function()
	while task.wait(1) do
		atualizarFrutas()
	end
end)

-- =========================
-- ARRASTAR PAINEL
-- =========================

local arrastando = false
local inicioMouse
local inicioFrame

title.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		arrastando = true
		inicioMouse = input.Position
		inicioFrame = frame.Position
	end

end)

UserInputService.InputEnded:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		arrastando = false
	end

end)

UserInputService.InputChanged:Connect(function(input)

	if arrastando and input.UserInputType == Enum.UserInputType.MouseMovement then

		local delta = input.Position - inicioMouse

		frame.Position = UDim2.new(
			inicioFrame.X.Scale,
			inicioFrame.X.Offset + delta.X,
			inicioFrame.Y.Scale,
			inicioFrame.Y.Offset + delta.Y
		)

	end

end)

-- Primeira atualização
atualizarFrutas()