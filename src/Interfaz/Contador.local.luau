-- T3: Contador de Monedas y Tramo en pantalla (solo lectura de leaderstats).
local Players = game:GetService("Players")

local TOTAL_TRAMOS = 5
local GUI_NAME = "ContadorGui"

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Evita duplicados si ya existiera una copia previa.
local existente = playerGui:FindFirstChild(GUI_NAME)
if existente then
	existente:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local barra = Instance.new("Frame")
barra.Name = "BarraContador"
barra.AnchorPoint = Vector2.new(0.5, 0)
barra.Position = UDim2.new(0.5, 0, 0, 8)
barra.Size = UDim2.new(0.55, 0, 0, 44)
barra.BackgroundTransparency = 1
barra.Parent = screenGui

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(210, 38)
sizeConstraint.MaxSize = Vector2.new(320, 48)
sizeConstraint.Parent = barra

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Padding = UDim.new(0, 10)
layout.Parent = barra

local function crearTarjeta(nombre: string, colorBorde: Color3, colorTexto: Color3): TextLabel
	local tarjeta = Instance.new("Frame")
	tarjeta.Name = nombre
	tarjeta.Size = UDim2.new(0.48, 0, 1, 0)
	tarjeta.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
	tarjeta.BackgroundTransparency = 0.2
	tarjeta.BorderSizePixel = 0
	tarjeta.Parent = barra

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = tarjeta

	local stroke = Instance.new("UIStroke")
	stroke.Color = colorBorde
	stroke.Thickness = 2
	stroke.Transparency = 0.15
	stroke.Parent = tarjeta

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 8)
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 4)
	padding.Parent = tarjeta

	local texto = Instance.new("TextLabel")
	texto.Name = "Texto"
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.GothamBold
	texto.TextColor3 = colorTexto
	texto.TextScaled = true
	texto.Text = "..."
	texto.Parent = tarjeta

	local textConstraint = Instance.new("UITextSizeConstraint")
	textConstraint.MinTextSize = 12
	textConstraint.MaxTextSize = 20
	textConstraint.Parent = texto

	return texto
end

local monedasLabel = crearTarjeta("Monedas", Color3.fromRGB(255, 205, 40), Color3.fromRGB(255, 232, 130))
local tramoLabel = crearTarjeta("Tramo", Color3.fromRGB(80, 210, 255), Color3.fromRGB(235, 245, 255))

local leaderstats = player:WaitForChild("leaderstats")
local monedas = leaderstats:WaitForChild("Monedas") :: IntValue
local tramo = leaderstats:WaitForChild("Tramo") :: IntValue

local function actualizarMonedas()
	monedasLabel.Text = string.format("Monedas: %d", monedas.Value)
end

local function actualizarTramo()
	tramoLabel.Text = string.format("Tramo: %d/%d", tramo.Value, TOTAL_TRAMOS)
end

actualizarMonedas()
actualizarTramo()

monedas.Changed:Connect(actualizarMonedas)
tramo.Changed:Connect(actualizarTramo)
