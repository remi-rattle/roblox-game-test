-- Crea ReplicatedStorage.Remotos y su contenido.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local carpeta = Instance.new("Folder")
carpeta.Name = "Remotos"

local comprarVelocidad = Instance.new("RemoteFunction")
comprarVelocidad.Name = "ComprarVelocidad"
comprarVelocidad.Parent = carpeta

local efecto = Instance.new("RemoteEvent")
efecto.Name = "Efecto"
efecto.Parent = carpeta

carpeta.Parent = ReplicatedStorage

return {
	ComprarVelocidad = comprarVelocidad,
	Efecto = efecto,
}
