-- Issue #7: Control del Dash en cliente (botón táctil para celular + teclas Q / LeftShift).
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local GUI_NAME = "DashGui"
local DURACION_IMPULSO = 0.18

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Config = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Config"))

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

local botonDash = Instance.new("TextButton")
botonDash.Name = "BotonDash"
botonDash.AnchorPoint = Vector2.new(1, 0.5)
botonDash.Position = UDim2.new(1, -16, 0.56, 0)
botonDash.Size = UDim2.new(0, 96, 0, 48)
botonDash.BackgroundColor3 = Color3.fromRGB(45, 185, 210)
botonDash.BorderSizePixel = 0
botonDash.Font = Enum.Font.GothamBold
botonDash.Text = "Dash (Q)"
botonDash.TextColor3 = Color3.fromRGB(255, 255, 255)
botonDash.TextScaled = true
botonDash.Visible = false
botonDash.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = botonDash

local stroke = Instance.new("UIStroke")
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Color = Color3.fromRGB(170, 240, 255)
stroke.Thickness = 2
stroke.Parent = botonDash

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.PaddingTop = UDim.new(0, 6)
padding.PaddingBottom = UDim.new(0, 6)
padding.Parent = botonDash

local textConstraint = Instance.new("UITextSizeConstraint")
textConstraint.MinTextSize = 13
textConstraint.MaxTextSize = 18
textConstraint.Parent = botonDash

local enCooldown = false

local function actualizarVisibilidad()
	botonDash.Visible = player:GetAttribute("TieneDash") == true
end

local function reproducirEfectoDash(raiz: BasePart)
	local sonido = Instance.new("Sound")
	sonido.Name = "SonidoDash"
	sonido.SoundId = "rbxasset://sounds/electronicpingshort.wav"
	sonido.PlaybackSpeed = 1.65
	sonido.Volume = 0.5
	sonido.Parent = SoundService
	sonido:Play()
	Debris:AddItem(sonido, 1.5)

	local emisor = Instance.new("ParticleEmitter")
	emisor.Name = "ParticulasDash"
	emisor.Color = ColorSequence.new(Color3.fromRGB(110, 235, 255))
	emisor.LightEmission = 0.7
	emisor.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.65),
		NumberSequenceKeypoint.new(1, 0),
	})
	emisor.Lifetime = NumberRange.new(0.25, 0.4)
	emisor.Speed = NumberRange.new(4, 9)
	emisor.SpreadAngle = Vector2.new(60, 60)
	emisor.Rate = 0
	emisor.Parent = raiz
	emisor:Emit(18)
	Debris:AddItem(emisor, 0.55)
end

local function hacerDash()
	if enCooldown or player:GetAttribute("TieneDash") ~= true then
		return
	end

	local personaje = player.Character
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not humanoide or humanoide.Health <= 0 or not raiz then
		return
	end

	local union = raiz:FindFirstChild("RootAttachment") :: Attachment?
	if not union then
		return
	end

	enCooldown = true

	-- Dirección horizontal hacia adelante del personaje.
	local look = raiz.CFrame.LookVector
	local direccion = Vector3.new(look.X, 0, look.Z)
	if direccion.Magnitude < 0.01 then
		direccion = Vector3.new(0, 0, -1)
	else
		direccion = direccion.Unit
	end

	local anterior = raiz:FindFirstChild("ImpulsoDash")
	if anterior then
		anterior:Destroy()
	end

	local velocidad = Instance.new("LinearVelocity")
	velocidad.Name = "ImpulsoDash"
	velocidad.Attachment0 = union
	velocidad.RelativeTo = Enum.ActuatorRelativeTo.World
	velocidad.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	velocidad.MaxAxesForce = Vector3.new(1e5, 0, 1e5)
	velocidad.VectorVelocity = direccion * Config.FuerzaDash
	velocidad.Parent = raiz
	Debris:AddItem(velocidad, DURACION_IMPULSO)

	reproducirEfectoDash(raiz)

	-- Enfriamiento con cuenta regresiva visible en el botón.
	botonDash.BackgroundColor3 = Color3.fromRGB(85, 95, 110)
	botonDash.Active = false
	botonDash.AutoButtonColor = false

	local fin = os.clock() + Config.CooldownDash
	task.spawn(function()
		while os.clock() < fin do
			local restante = math.max(0, fin - os.clock())
			botonDash.Text = string.format("%.1fs", restante)
			task.wait(0.1)
		end
		enCooldown = false
		botonDash.Text = "Dash (Q)"
		botonDash.BackgroundColor3 = Color3.fromRGB(45, 185, 210)
		botonDash.Active = true
		botonDash.AutoButtonColor = true
	end)
end

botonDash.Activated:Connect(hacerDash)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.LeftShift then
		hacerDash()
	end
end)

player:GetAttributeChangedSignal("TieneDash"):Connect(actualizarVisibilidad)
actualizarVisibilidad()
