-- Herramienta Gravity Coil, creada por código. Baja la gravedad al equiparla.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Config"))

local NOMBRE = "Gravity Coil"

local GravityCoil = {}

local function crearHerramienta(): Tool
	local herramienta = Instance.new("Tool")
	herramienta.Name = NOMBRE
	herramienta.ToolTip = "Baja la gravedad"
	herramienta.CanBeDropped = false

	local mango = Instance.new("Part")
	mango.Name = "Handle"
	mango.Shape = Enum.PartType.Cylinder
	mango.Size = Vector3.new(2, 0.8, 0.8)
	mango.Color = Color3.fromRGB(90, 200, 255)
	mango.Material = Enum.Material.Neon
	mango.CanCollide = false
	mango.Massless = true
	mango.Parent = herramienta

	local fuerza: VectorForce? = nil

	local function quitarFuerza()
		if fuerza then
			fuerza:Destroy()
			fuerza = nil
		end
	end

	herramienta.Equipped:Connect(function()
		quitarFuerza()
		local personaje = herramienta.Parent
		local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
		local union = raiz and raiz:FindFirstChild("RootAttachment") :: Attachment?
		if not raiz or not union then
			return
		end

		local nueva = Instance.new("VectorForce")
		nueva.Name = "FuerzaGravityCoil"
		nueva.Attachment0 = union
		nueva.ApplyAtCenterOfMass = true
		nueva.RelativeTo = Enum.ActuatorRelativeTo.World
		nueva.Force = Vector3.yAxis * raiz.AssemblyMass * Workspace.Gravity * (1 - Config.GravedadCoil)
		nueva.Parent = raiz
		fuerza = nueva
	end)
	herramienta.Unequipped:Connect(quitarFuerza)
	herramienta.Destroying:Connect(quitarFuerza)

	return herramienta
end

function GravityCoil.entregar(jugador: Player, personaje: Model)
	local mochila = jugador:WaitForChild("Backpack", 10)
	if not mochila or mochila:FindFirstChild(NOMBRE) or personaje:FindFirstChild(NOMBRE) then
		return
	end
	crearHerramienta().Parent = mochila
end

return GravityCoil
