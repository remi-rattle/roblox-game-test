-- leaderstats, avance por checkpoints y reaparición.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Remotos = require(script.Parent.Remotos)

local META = 5

local checkpoints = Workspace:WaitForChild("Obby"):WaitForChild("Checkpoints")

local Progreso = {}

local function crearValor(nombre: string, padre: Instance)
	local valor = Instance.new("IntValue")
	valor.Name = nombre
	valor.Value = 0
	valor.Parent = padre
end

local function obtenerTramo(jugador: Player): IntValue?
	local leaderstats = jugador:FindFirstChild("leaderstats")
	return leaderstats and leaderstats:FindFirstChild("Tramo") :: IntValue?
end

local function colocarEnCheckpoint(jugador: Player, personaje: Model)
	-- Espera a que Roblox termine de ponerlo en el SpawnLocation.
	task.wait()
	local tramo = obtenerTramo(jugador)
	if not tramo or jugador.Character ~= personaje or not personaje:IsDescendantOf(Workspace) then
		return
	end
	local checkpoint = checkpoints:FindFirstChild(tostring(tramo.Value)) :: BasePart?
	if checkpoint then
		personaje:PivotTo(checkpoint.CFrame * CFrame.new(0, checkpoint.Size.Y / 2 + 4, 0))
	end
end

local function prepararJugador(jugador: Player)
	if jugador:FindFirstChild("leaderstats") then
		return
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	crearValor("Monedas", leaderstats)
	crearValor("Tramo", leaderstats)
	leaderstats.Parent = jugador

	jugador.CharacterAdded:Connect(function(personaje)
		colocarEnCheckpoint(jugador, personaje)
	end)
	if jugador.Character then
		task.spawn(colocarEnCheckpoint, jugador, jugador.Character)
	end
end

local function alTocar(checkpoint: BasePart, numero: number, parte: BasePart)
	local personaje = parte:FindFirstAncestorOfClass("Model")
	local jugador = personaje and Players:GetPlayerFromCharacter(personaje)
	if not jugador then
		return
	end

	local humanoide = personaje:FindFirstChildOfClass("Humanoid")
	local tramo = obtenerTramo(jugador)
	if not humanoide or humanoide.Health <= 0 or not tramo then
		return
	end

	-- Solo cuenta el siguiente: no se repite, no se regresa y no se salta.
	if numero ~= tramo.Value + 1 then
		return
	end

	tramo.Value = numero
	Remotos.Efecto:FireClient(jugador, if numero == META then "meta" else "checkpoint", checkpoint.Position)
end

function Progreso.iniciar()
	for numero = 1, META do
		local checkpoint = checkpoints:WaitForChild(tostring(numero)) :: BasePart
		checkpoint.Touched:Connect(function(parte)
			alTocar(checkpoint, numero, parte)
		end)
	end

	Players.PlayerAdded:Connect(prepararJugador)
	for _, jugador in Players:GetPlayers() do
		prepararJugador(jugador)
	end
end

return Progreso
