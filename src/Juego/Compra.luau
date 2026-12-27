-- Compras de la tienda. El servidor decide todo e ignora lo que mande el cliente.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Config"))
local GravityCoil = require(script.Parent.GravityCoil)
local Remotos = require(script.Parent.Remotos)

type Articulo = {
	remoto: RemoteFunction,
	atributo: string,
	precio: number,
	-- Se llama al aparecer y al comprar, tenga o no el artículo.
	aplicar: ((jugador: Player, personaje: Model, loTiene: boolean) -> ())?,
}

local Compra = {}

local ARTICULOS: { Articulo } = {
	{
		remoto = Remotos.ComprarVelocidad,
		atributo = "TieneVelocidad",
		precio = Config.PrecioVelocidad,
		aplicar = function(_, personaje, loTiene)
			local humanoide = personaje:WaitForChild("Humanoid", 10) :: Humanoid?
			if humanoide then
				humanoide.WalkSpeed = if loTiene then Config.VelocidadComprada else Config.VelocidadNormal
			end
		end,
	},
	{
		remoto = Remotos.ComprarSalto,
		atributo = "TieneSalto",
		precio = Config.PrecioSalto,
		aplicar = function(_, personaje, loTiene)
			local humanoide = personaje:WaitForChild("Humanoid", 10) :: Humanoid?
			if humanoide then
				humanoide.UseJumpPower = false
				humanoide.JumpHeight = if loTiene then Config.SaltoComprado else Config.SaltoNormal
			end
		end,
	},
	{
		remoto = Remotos.ComprarGravityCoil,
		atributo = "TieneGravityCoil",
		precio = Config.PrecioGravityCoil,
		aplicar = function(jugador, personaje, loTiene)
			if loTiene then
				GravityCoil.entregar(jugador, personaje)
			end
		end,
	},
	{
		-- El impulso lo activa el cliente; aquí solo se valida la compra.
		remoto = Remotos.ComprarDash,
		atributo = "TieneDash",
		precio = Config.PrecioDash,
	},
}

local function aplicar(articulo: Articulo, jugador: Player, personaje: Model)
	if articulo.aplicar then
		task.spawn(articulo.aplicar, jugador, personaje, jugador:GetAttribute(articulo.atributo) == true)
	end
end

local function comprar(articulo: Articulo, jugador: Player)
	local leaderstats = jugador:FindFirstChild("leaderstats")
	local saldo = leaderstats and leaderstats:FindFirstChild("Monedas") :: IntValue?
	if not saldo then
		return { ok = false, motivo = "no_disponible" }
	end
	if jugador:GetAttribute(articulo.atributo) then
		return { ok = false, motivo = "ya_comprado" }
	end
	if saldo.Value < articulo.precio then
		return { ok = false, motivo = "sin_monedas" }
	end

	-- Sin esperas entre revisar y cobrar: así no se puede cobrar dos veces.
	jugador:SetAttribute(articulo.atributo, true)
	saldo.Value -= articulo.precio

	if jugador.Character then
		aplicar(articulo, jugador, jugador.Character)
	end
	Remotos.Efecto:FireClient(jugador, "compra", nil)
	return { ok = true, motivo = "comprado" }
end

local function prepararJugador(jugador: Player)
	for _, articulo in ARTICULOS do
		if jugador:GetAttribute(articulo.atributo) == nil then
			jugador:SetAttribute(articulo.atributo, false)
		end
	end

	local function alAparecer(personaje: Model)
		for _, articulo in ARTICULOS do
			aplicar(articulo, jugador, personaje)
		end
	end
	jugador.CharacterAdded:Connect(alAparecer)
	if jugador.Character then
		alAparecer(jugador.Character)
	end
end

function Compra.iniciar()
	Players.PlayerAdded:Connect(prepararJugador)
	for _, jugador in Players:GetPlayers() do
		prepararJugador(jugador)
	end

	for _, articulo in ARTICULOS do
		-- Solo se recibe al jugador; cualquier otro argumento se descarta.
		articulo.remoto.OnServerInvoke = function(jugador)
			return comprar(articulo, jugador)
		end
	end
end

return Compra
