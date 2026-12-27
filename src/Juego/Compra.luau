-- Compra de velocidad. El servidor decide todo e ignora lo que mande el cliente.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Config"))
local Remotos = require(script.Parent.Remotos)

local Compra = {}

local function aplicarVelocidad(jugador: Player, personaje: Model)
	local humanoide = personaje:WaitForChild("Humanoid", 10) :: Humanoid?
	if humanoide then
		humanoide.WalkSpeed = if jugador:GetAttribute("TieneVelocidad")
			then Config.VelocidadComprada
			else Config.VelocidadNormal
	end
end

local function comprar(jugador: Player)
	local leaderstats = jugador:FindFirstChild("leaderstats")
	local saldo = leaderstats and leaderstats:FindFirstChild("Monedas") :: IntValue?
	if not saldo then
		return { ok = false, motivo = "no_disponible" }
	end
	if jugador:GetAttribute("TieneVelocidad") then
		return { ok = false, motivo = "ya_comprado" }
	end
	if saldo.Value < Config.PrecioVelocidad then
		return { ok = false, motivo = "sin_monedas" }
	end

	-- Sin esperas entre revisar y cobrar: así no se puede cobrar dos veces.
	jugador:SetAttribute("TieneVelocidad", true)
	saldo.Value -= Config.PrecioVelocidad

	if jugador.Character then
		task.spawn(aplicarVelocidad, jugador, jugador.Character)
	end
	Remotos.Efecto:FireClient(jugador, "compra", nil)
	return { ok = true, motivo = "comprado" }
end

local function prepararJugador(jugador: Player)
	if jugador:GetAttribute("TieneVelocidad") == nil then
		jugador:SetAttribute("TieneVelocidad", false)
	end
	jugador.CharacterAdded:Connect(function(personaje)
		aplicarVelocidad(jugador, personaje)
	end)
	if jugador.Character then
		task.spawn(aplicarVelocidad, jugador, jugador.Character)
	end
end

function Compra.iniciar()
	Players.PlayerAdded:Connect(prepararJugador)
	for _, jugador in Players:GetPlayers() do
		prepararJugador(jugador)
	end

	-- Solo se recibe al jugador; cualquier otro argumento se descarta.
	Remotos.ComprarVelocidad.OnServerInvoke = function(jugador)
		return comprar(jugador)
	end
end

return Compra
