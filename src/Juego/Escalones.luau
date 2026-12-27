-- Escalones del tramo 5: desaparecen poco después de tocarlos y reaparecen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Config"))

local NOMBRE = "EscalonTramo5"

local Escalones = {}

local function conectar(escalon: Instance)
	if escalon.Name ~= NOMBRE or not escalon:IsA("BasePart") then
		return
	end

	local transparencia = escalon.Transparency
	local activado = false

	escalon.Touched:Connect(function(parte)
		if activado then
			return
		end
		local personaje = parte:FindFirstAncestorOfClass("Model")
		if not personaje or not Players:GetPlayerFromCharacter(personaje) then
			return
		end

		activado = true
		task.wait(Config.EscalonDesaparece)
		escalon.Transparency = 1
		escalon.CanCollide = false
		task.wait(Config.EscalonReaparece)
		escalon.Transparency = transparencia
		escalon.CanCollide = true
		activado = false
	end)
end

function Escalones.iniciar()
	local plataformas = Workspace:WaitForChild("Obby"):WaitForChild("Plataformas")
	plataformas.ChildAdded:Connect(conectar)
	for _, pieza in plataformas:GetChildren() do
		conectar(pieza)
	end
end

return Escalones
