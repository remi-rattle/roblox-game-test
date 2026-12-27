-- Monedas de Workspace.Obby.Monedas: suman 1, se ocultan y reaparecen.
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

function Monedas.iniciar()
	local carpeta = Workspace:WaitForChild("Obby"):WaitForChild("Monedas")
	carpeta.ChildAdded:Connect(conectar)
	for _, moneda in carpeta:GetChildren() do
		conectar(moneda)
	end
end

return Monedas
