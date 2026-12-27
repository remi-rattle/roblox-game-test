-- CilindroGiratorio del tramo 4: gira y, al golpear, pone en ragdoll y avienta.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Config"))

-- Con estos valores se cae siempre sobre el piso rojo, no afuera de él.
local EMPUJE_AFUERA = 25
local EMPUJE_ARRIBA = 30
local PAUSA_ENTRE_GOLPES = 0.5

local Cilindro = {}

local enRagdoll: { [Model]: boolean } = {}

-- Suelta las articulaciones y devuelve una función que las restaura.
local function soltarArticulaciones(personaje: Model): () -> ()
	local originales = {}
	for _, articulacion in personaje:GetDescendants() do
		if articulacion:IsA("AnimationConstraint") and articulacion.Name ~= "Root" then
			originales[articulacion] = { articulacion.IsKinematic, articulacion.MaxTorque }
			articulacion.MaxTorque = 0
			articulacion.IsKinematic = false
		end
	end
	return function()
		for articulacion, valores in originales do
			articulacion.IsKinematic = valores[1]
			articulacion.MaxTorque = valores[2]
		end
	end
end

local function golpear(jugador: Player, personaje: Model, humanoide: Humanoid, raiz: BasePart, centro: Vector3)
	enRagdoll[personaje] = true

	local afuera = (raiz.Position - centro) * Vector3.new(1, 0, 1)
	afuera = if afuera.Magnitude > 0.1 then afuera.Unit else Vector3.xAxis

	-- El servidor toma el control físico para que el empuje no dependa del cliente.
	humanoide.PlatformStand = true
	local restaurar = soltarArticulaciones(personaje)
	raiz:SetNetworkOwner(nil)
	raiz.AssemblyLinearVelocity = afuera * EMPUJE_AFUERA + Vector3.yAxis * EMPUJE_ARRIBA

	task.wait(Config.CilindroRagdoll)

	if personaje:IsDescendantOf(Workspace) and humanoide.Health > 0 then
		restaurar()
		-- Lo endereza; si no, a veces se queda tirado sin poder levantarse.
		local _, giro = raiz.CFrame:ToOrientation()
		personaje:PivotTo(CFrame.new(raiz.Position + Vector3.yAxis * 2) * CFrame.Angles(0, giro, 0))
		raiz.AssemblyAngularVelocity = Vector3.zero
		humanoide.PlatformStand = false
		humanoide:ChangeState(Enum.HumanoidStateType.GettingUp)
		if jugador.Parent then
			raiz:SetNetworkOwner(jugador)
		end
		task.wait(PAUSA_ENTRE_GOLPES)
	end
	enRagdoll[personaje] = nil
end

function Cilindro.iniciar()
	local peligros = Workspace:WaitForChild("Obby"):WaitForChild("Peligros")
	local cilindro = peligros:WaitForChild("CilindroGiratorio") :: BasePart
	local base = cilindro.CFrame
	local angulo = 0

	RunService.Heartbeat:Connect(function(dt)
		angulo = (angulo + dt * 2 * math.pi / Config.CilindroVuelta) % (2 * math.pi)
		-- Gira sobre el eje Y del mundo sin cambiar la posición.
		cilindro.CFrame = CFrame.new(base.Position) * CFrame.Angles(0, angulo, 0) * base.Rotation
	end)

	cilindro.Touched:Connect(function(parte)
		local personaje = parte:FindFirstAncestorOfClass("Model")
		local jugador = personaje and Players:GetPlayerFromCharacter(personaje)
		if not jugador or enRagdoll[personaje] then
			return
		end
		local humanoide = personaje:FindFirstChildOfClass("Humanoid")
		local raiz = personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
		if humanoide and humanoide.Health > 0 and raiz then
			golpear(jugador, personaje, humanoide, raiz, base.Position)
		end
	end)
end

return Cilindro
