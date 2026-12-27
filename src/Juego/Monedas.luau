-- Monedas de Workspace.Obby.Monedas: suman 1, se ocultan y reaparecen.
-- El saldo vuelve a 0 cuando el jugador muere.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Config"))
local Remotos = require(script.Parent.Remotos)

local Monedas = {}

local function obtenerSaldo(jugador: Player): IntValue?
	local leaderstats = jugador:FindFirstChild("leaderstats")
	return leaderstats and leaderstats:FindFirstChild("Monedas") :: IntValue?
end

local function conectar(moneda: Instance)
	if not moneda:IsA("BasePart") then
		return
	end

	local transparencia = moneda.Transparency
	local tomada = false

	moneda.Touched:Connect(function(parte)
		if tomada then
			return
		end

		local personaje = parte:FindFirstAncestorOfClass("Model")
		local jugador = personaje and Players:GetPlayerFromCharacter(personaje)
		if not jugador then
			return
		end

		local humanoide = personaje:FindFirstChildOfClass("Humanoid")
		local saldo = obtenerSaldo(jugador)
		if not humanoide or humanoide.Health <= 0 or not saldo then
			return
		end

		-- Se marca antes de sumar para que ningún otro toque cuente.
		tomada = true
		moneda.CanTouch = false
		moneda.Transparency = 1
		saldo.Value += 1
		Remotos.Efecto:FireClient(jugador, "moneda", moneda.Position)

		task.delay(Config.ReaparicionMoneda, function()
			tomada = false
			moneda.Transparency = transparencia
			moneda.CanTouch = true
		end)
	end)
end

local function reiniciarAlMorir(jugador: Player, personaje: Model)
	local humanoide = personaje:WaitForChild("Humanoid", 10) :: Humanoid?
	if not humanoide then
		return
	end
	humanoide.Died:Once(function()
		local saldo = obtenerSaldo(jugador)
		if saldo then
			saldo.Value = 0
		end
	end)
end

local function prepararJugador(jugador: Player)
	jugador.CharacterAdded:Connect(function(personaje)
		reiniciarAlMorir(jugador, personaje)
	end)
	if jugador.Character then
		task.spawn(reiniciarAlMorir, jugador, jugador.Character)
	end
end

function Monedas.iniciar()
	local carpeta = Workspace:WaitForChild("Obby"):WaitForChild("Monedas")
	carpeta.ChildAdded:Connect(conectar)
	for _, moneda in carpeta:GetChildren() do
		conectar(moneda)
	end

	Players.PlayerAdded:Connect(prepararJugador)
	for _, jugador in Players:GetPlayers() do
		prepararJugador(jugador)
	end
end

return Monedas
