-- Las piezas de Workspace.Obby.Peligros eliminan al tocarlas.
-- Excepción: CilindroGiratorio empuja en lugar de eliminar (ver Cilindro.luau).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Peligros = {}

local function alTocar(parte: BasePart)
	local personaje = parte:FindFirstAncestorOfClass("Model")
	if not personaje or not Players:GetPlayerFromCharacter(personaje) then
		return
	end
	local humanoide = personaje:FindFirstChildOfClass("Humanoid")
	if humanoide and humanoide.Health > 0 then
		humanoide.Health = 0
	end
end

local function conectar(pieza: Instance)
	if pieza:IsA("BasePart") and pieza.Name ~= "CilindroGiratorio" then
		pieza.Touched:Connect(alTocar)
	end
end

function Peligros.iniciar()
	local carpeta = Workspace:WaitForChild("Obby"):WaitForChild("Peligros")
	carpeta.DescendantAdded:Connect(conectar)
	for _, pieza in carpeta:GetDescendants() do
		conectar(pieza)
	end
end

return Peligros
