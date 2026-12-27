-- T6: Efectos visuales y de sonido (moneda, checkpoint, compra, meta, muerte) + tapetes de checkpoint (Issue #4).
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotos = ReplicatedStorage:WaitForChild("Remotos")
local efectoEvent = remotos:WaitForChild("Efecto") :: RemoteEvent

-- Carpeta local para partículas temporales (se vacía sola tras cada efecto).
local efectosFolder = Workspace:FindFirstChild("EfectosTemporales")
if not efectosFolder then
	efectosFolder = Instance.new("Folder")
	efectosFolder.Name = "EfectosTemporales"
	efectosFolder.Parent = Workspace
end

local SONIDOS = {
	moneda = { id = "rbxasset://sounds/electronicpingshort.wav", pitch = 1.35, volumen = 0.55 },
	checkpoint = { id = "rbxasset://sounds/electronicpingshort.wav", pitch = 1.0, volumen = 0.65 },
	compra = { id = "rbxasset://sounds/victory.wav", pitch = 1.25, volumen = 0.55 },
	meta = { id = "rbxasset://sounds/victory.wav", pitch = 1.0, volumen = 0.8 },
	muerte = { id = "rbxasset://sounds/uuhhh.wav", pitch = 1.0, volumen = 0.7 },
}

local COLOR_TAPETE_VERDE = Color3.fromRGB(60, 210, 95)

local function reproducirSonido(clave: string)
	local datos = SONIDOS[clave]
	if not datos then
		return
	end

	local sonido = Instance.new("Sound")
	sonido.Name = "Sonido_" .. clave
	sonido.SoundId = datos.id
	sonido.PlaybackSpeed = datos.pitch
	sonido.Volume = datos.volumen
	sonido.Parent = SoundService
	sonido:Play()

	Debris:AddItem(sonido, 3.5)
end

local function obtenerPosicionJugador(): Vector3?
	local personaje = player.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if raiz then raiz.Position else nil
end

local function crearRafaga(posicion: Vector3?, color: Color3, cantidad: number, velocidad: number, duracion: number)
	local pos = posicion or obtenerPosicionJugador()
	if not pos then
		return
	end

	local ancla = Instance.new("Part")
	ancla.Name = "EfectoVisual"
	ancla.Size = Vector3.new(0.5, 0.5, 0.5)
	ancla.CFrame = CFrame.new(pos)
	ancla.Transparency = 1
	ancla.Anchored = true
	ancla.CanCollide = false
	ancla.CanTouch = false
	ancla.CanQuery = false
	ancla.Parent = efectosFolder

	local emisor = Instance.new("ParticleEmitter")
	emisor.Color = ColorSequence.new(color)
	emisor.LightEmission = 0.65
	emisor.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.7),
		NumberSequenceKeypoint.new(1, 0),
	})
	emisor.Lifetime = NumberRange.new(duracion * 0.6, duracion)
	emisor.Speed = NumberRange.new(velocidad * 0.6, velocidad)
	emisor.SpreadAngle = Vector2.new(180, 180)
	emisor.Rate = 0
	emisor.Parent = ancla

	emisor:Emit(cantidad)

	-- Se limpia solo cuando terminan las partículas.
	Debris:AddItem(ancla, duracion + 0.4)
end

local function mostrarDestelloMuerte()
	local anterior = playerGui:FindFirstChild("EfectoMuerteGui")
	if anterior then
		anterior:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "EfectoMuerteGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 15
	gui.Parent = playerGui

	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.fromRGB(220, 35, 35)
	flash.BackgroundTransparency = 0.55
	flash.BorderSizePixel = 0
	flash.Parent = gui

	local tween = TweenService:Create(
		flash,
		TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 1 }
	)
	tween:Play()
	Debris:AddItem(gui, 0.65)
end

local function mostrarCartelMeta()
	local anterior = playerGui:FindFirstChild("MetaGui")
	if anterior then
		anterior:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "MetaGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 20
	gui.Parent = playerGui

	local cartel = Instance.new("Frame")
	cartel.Name = "CartelMeta"
	cartel.AnchorPoint = Vector2.new(0.5, 0.5)
	cartel.Position = UDim2.fromScale(0.5, 0.32)
	cartel.Size = UDim2.new(0.8, 0, 0, 96)
	cartel.BackgroundColor3 = Color3.fromRGB(24, 34, 52)
	cartel.BackgroundTransparency = 0.08
	cartel.BorderSizePixel = 0
	cartel.Parent = gui

	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MinSize = Vector2.new(260, 82)
	sizeConstraint.MaxSize = Vector2.new(440, 110)
	sizeConstraint.Parent = cartel

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = cartel

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 215, 70)
	stroke.Thickness = 3
	stroke.Parent = cartel

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 16)
	padding.PaddingRight = UDim.new(0, 16)
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.Parent = cartel

	local texto = Instance.new("TextLabel")
	texto.Name = "Texto"
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.GothamBlack
	texto.Text = "¡Felicidades! Llegaste a la meta"
	texto.TextColor3 = Color3.fromRGB(255, 235, 130)
	texto.TextScaled = true
	texto.Parent = cartel

	local textConstraint = Instance.new("UITextSizeConstraint")
	textConstraint.MinTextSize = 16
	textConstraint.MaxTextSize = 28
	textConstraint.Parent = texto

	-- Se limpia solo tras 4 segundos.
	Debris:AddItem(gui, 4)
end

-- Escucha los 4 efectos del servidor: moneda, checkpoint, compra y meta.
efectoEvent.OnClientEvent:Connect(function(tipo: string, posicion: Vector3?)
	if tipo == "moneda" then
		reproducirSonido("moneda")
		crearRafaga(posicion, Color3.fromRGB(255, 215, 50), 16, 10, 0.55)
	elseif tipo == "checkpoint" then
		reproducirSonido("checkpoint")
		crearRafaga(posicion, Color3.fromRGB(70, 230, 130), 26, 14, 0.8)
	elseif tipo == "compra" then
		reproducirSonido("compra")
		crearRafaga(posicion, Color3.fromRGB(90, 200, 255), 30, 14, 0.85)
	elseif tipo == "meta" then
		reproducirSonido("meta")
		crearRafaga(posicion, Color3.fromRGB(255, 225, 85), 55, 18, 1.2)
		mostrarCartelMeta()
	end
end)

-- Efecto al morir (cliente local).
local function conectarMuerte(personaje: Model)
	local humanoide = personaje:WaitForChild("Humanoid", 10) :: Humanoid?
	if not humanoide then
		return
	end
	humanoide.Died:Connect(function()
		reproducirSonido("muerte")
		crearRafaga(obtenerPosicionJugador(), Color3.fromRGB(230, 50, 50), 28, 13, 0.75)
		mostrarDestelloMuerte()
	end)
end

player.CharacterAdded:Connect(conectarMuerte)
if player.Character then
	task.spawn(conectarMuerte, player.Character)
end

-- Issue #4: cambiar tapetes de checkpoints desbloqueados de amarillo a verde (solo cliente local).
local function actualizarTapetes(tramoActual: number)
	local obby = Workspace:FindFirstChild("Obby")
	local plataformas = obby and obby:FindFirstChild("Plataformas")
	local tapetes = plataformas and plataformas:FindFirstChild("TapetesCheckpoints")
	if not tapetes then
		return
	end

	for i = 1, tramoActual do
		local tapete = tapetes:FindFirstChild("Tapete_" .. tostring(i))
		if tapete and tapete:IsA("BasePart") then
			tapete.Color = COLOR_TAPETE_VERDE
		end
	end
end

task.spawn(function()
	local leaderstats = player:WaitForChild("leaderstats")
	local tramo = leaderstats:WaitForChild("Tramo") :: IntValue
	actualizarTapetes(tramo.Value)
	tramo.Changed:Connect(actualizarTapetes)
end)
