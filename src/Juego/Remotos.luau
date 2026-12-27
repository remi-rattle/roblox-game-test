-- Crea ReplicatedStorage.Remotos y su contenido.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local carpeta = Instance.new("Folder")
carpeta.Name = "Remotos"

local function crear(clase: string, nombre: string): any
	local remoto = Instance.new(clase)
	remoto.Name = nombre
	remoto.Parent = carpeta
	return remoto
end

local Remotos = {
	ComprarVelocidad = crear("RemoteFunction", "ComprarVelocidad") :: RemoteFunction,
	ComprarSalto = crear("RemoteFunction", "ComprarSalto") :: RemoteFunction,
	ComprarGravityCoil = crear("RemoteFunction", "ComprarGravityCoil") :: RemoteFunction,
	ComprarDash = crear("RemoteFunction", "ComprarDash") :: RemoteFunction,
	Efecto = crear("RemoteEvent", "Efecto") :: RemoteEvent,
}

carpeta.Parent = ReplicatedStorage

return Remotos
