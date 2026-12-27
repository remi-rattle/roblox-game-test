-- T5: Tienda (Velocidad funcional + Salto, Gravity Coil y Dash en Próximamente).
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local GUI_NAME = "TiendaGui"

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Config = require(ReplicatedStorage:WaitForChild("Compartido"):WaitForChild("Config"))
local remotos = ReplicatedStorage:WaitForChild("Remotos")
local comprarVelocidad = remotos:WaitForChild("ComprarVelocidad") :: RemoteFunction

local MENSAJES_MOTIVO = {
	comprado = { texto = "¡Velocidad comprada!", color = Color3.fromRGB(115, 235, 145) },
	sin_monedas = { texto = "No tienes suficientes monedas.", color = Color3.fromRGB(255, 200, 90) },
	ya_comprado = { texto = "Ya compraste la velocidad.", color = Color3.fromRGB(130, 210, 255) },
	no_disponible = { texto = "La tienda no está disponible ahora.", color = Color3.fromRGB(255, 120, 120) },
}

-- Evita duplicados si ya existiera una copia previa.
local existente = playerGui:FindFirstChild(GUI_NAME)
if existente then
	existente:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Botón para abrir y cerrar la tienda (fácil de tocar con el dedo en celular).
local botonTienda = Instance.new("TextButton")
botonTienda.Name = "BotonTienda"
botonTienda.AnchorPoint = Vector2.new(0, 0.5)
botonTienda.Position = UDim2.new(0, 12, 0.42, 0)
botonTienda.Size = UDim2.new(0, 100, 0, 44)
botonTienda.BackgroundColor3 = Color3.fromRGB(35, 125, 230)
botonTienda.BorderSizePixel = 0
botonTienda.Font = Enum.Font.GothamBold
botonTienda.Text = "Tienda"
botonTienda.TextColor3 = Color3.fromRGB(255, 255, 255)
botonTienda.TextScaled = true
botonTienda.Parent = screenGui

local botonTiendaCorner = Instance.new("UICorner")
botonTiendaCorner.CornerRadius = UDim.new(0, 10)
botonTiendaCorner.Parent = botonTienda

local botonTiendaStroke = Instance.new("UIStroke")
botonTiendaStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
botonTiendaStroke.Color = Color3.fromRGB(170, 215, 255)
botonTiendaStroke.Thickness = 2
botonTiendaStroke.Parent = botonTienda

local botonTiendaPadding = Instance.new("UIPadding")
botonTiendaPadding.PaddingLeft = UDim.new(0, 10)
botonTiendaPadding.PaddingRight = UDim.new(0, 10)
botonTiendaPadding.PaddingTop = UDim.new(0, 6)
botonTiendaPadding.PaddingBottom = UDim.new(0, 6)
botonTiendaPadding.Parent = botonTienda

local botonTiendaTextConstraint = Instance.new("UITextSizeConstraint")
botonTiendaTextConstraint.MinTextSize = 14
botonTiendaTextConstraint.MaxTextSize = 20
botonTiendaTextConstraint.Parent = botonTienda

-- Ventana de la tienda (oculta al inicio).
local ventana = Instance.new("Frame")
ventana.Name = "VentanaTienda"
ventana.AnchorPoint = Vector2.new(0.5, 0.5)
ventana.Position = UDim2.fromScale(0.5, 0.5)
ventana.Size = UDim2.new(0.86, 0, 0.7, 0)
ventana.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
ventana.BackgroundTransparency = 0.05
ventana.BorderSizePixel = 0
ventana.Visible = false
ventana.Parent = screenGui

local ventanaConstraint = Instance.new("UISizeConstraint")
ventanaConstraint.MinSize = Vector2.new(270, 280)
ventanaConstraint.MaxSize = Vector2.new(380, 390)
ventanaConstraint.Parent = ventana

local ventanaCorner = Instance.new("UICorner")
ventanaCorner.CornerRadius = UDim.new(0, 14)
ventanaCorner.Parent = ventana

local ventanaStroke = Instance.new("UIStroke")
ventanaStroke.Color = Color3.fromRGB(95, 165, 255)
ventanaStroke.Thickness = 2
ventanaStroke.Parent = ventana

local titulo = Instance.new("TextLabel")
titulo.Name = "Titulo"
titulo.Position = UDim2.new(0, 16, 0, 12)
titulo.Size = UDim2.new(1, -64, 0, 32)
titulo.BackgroundTransparency = 1
titulo.Font = Enum.Font.GothamBold
titulo.Text = "Tienda"
titulo.TextColor3 = Color3.fromRGB(245, 248, 255)
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.TextScaled = true
titulo.Parent = ventana

local tituloConstraint = Instance.new("UITextSizeConstraint")
tituloConstraint.MinTextSize = 16
tituloConstraint.MaxTextSize = 24
tituloConstraint.Parent = titulo

local botonCerrar = Instance.new("TextButton")
botonCerrar.Name = "BotonCerrar"
botonCerrar.AnchorPoint = Vector2.new(1, 0)
botonCerrar.Position = UDim2.new(1, -12, 0, 10)
botonCerrar.Size = UDim2.new(0, 36, 0, 36)
botonCerrar.BackgroundColor3 = Color3.fromRGB(200, 60, 65)
botonCerrar.BorderSizePixel = 0
botonCerrar.Font = Enum.Font.GothamBold
botonCerrar.Text = "X"
botonCerrar.TextColor3 = Color3.fromRGB(255, 255, 255)
botonCerrar.TextSize = 18
botonCerrar.Parent = ventana

local cerrarCorner = Instance.new("UICorner")
cerrarCorner.CornerRadius = UDim.new(0, 8)
cerrarCorner.Parent = botonCerrar

-- Mensaje de respuesta del servidor o error.
local mensajeLabel = Instance.new("TextLabel")
mensajeLabel.Name = "Mensaje"
mensajeLabel.Position = UDim2.new(0, 16, 0, 48)
mensajeLabel.Size = UDim2.new(1, -32, 0, 24)
mensajeLabel.BackgroundTransparency = 1
mensajeLabel.Font = Enum.Font.GothamMedium
mensajeLabel.Text = ""
mensajeLabel.TextColor3 = Color3.fromRGB(220, 230, 245)
mensajeLabel.TextScaled = true
mensajeLabel.Parent = ventana

local mensajeConstraint = Instance.new("UITextSizeConstraint")
mensajeConstraint.MinTextSize = 12
mensajeConstraint.MaxTextSize = 15
mensajeConstraint.Parent = mensajeLabel

-- Lista desplazable de artículos (cómoda en PC y celular).
local lista = Instance.new("ScrollingFrame")
lista.Name = "ListaArticulos"
lista.Position = UDim2.new(0, 14, 0, 76)
lista.Size = UDim2.new(1, -28, 1, -90)
lista.BackgroundTransparency = 1
lista.BorderSizePixel = 0
lista.ScrollBarThickness = 6
lista.CanvasSize = UDim2.new(0, 0, 0, 0)
lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
lista.Parent = ventana

local listaLayout = Instance.new("UIListLayout")
listaLayout.FillDirection = Enum.FillDirection.Vertical
listaLayout.Padding = UDim.new(0, 10)
listaLayout.SortOrder = Enum.SortOrder.LayoutOrder
listaLayout.Parent = lista

local listaPadding = Instance.new("UIPadding")
listaPadding.PaddingRight = UDim.new(0, 8)
listaPadding.PaddingBottom = UDim.new(0, 4)
listaPadding.Parent = lista

local function crearTarjetaArticulo(
	orden: number,
	nombreClave: string,
	tituloTexto: string,
	subtituloTexto: string,
	colorSubtitulo: Color3,
	textoBoton: string,
	activo: boolean
): TextButton
	local tarjeta = Instance.new("Frame")
	tarjeta.Name = nombreClave
	tarjeta.LayoutOrder = orden
	tarjeta.Size = UDim2.new(1, 0, 0, 68)
	tarjeta.BackgroundColor3 = Color3.fromRGB(32, 38, 54)
	tarjeta.BorderSizePixel = 0
	tarjeta.Parent = lista

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = tarjeta

	local nombre = Instance.new("TextLabel")
	nombre.Name = "Nombre"
	nombre.Position = UDim2.new(0, 12, 0, 8)
	nombre.Size = UDim2.new(1, -138, 0, 26)
	nombre.BackgroundTransparency = 1
	nombre.Font = Enum.Font.GothamBold
	nombre.Text = tituloTexto
	nombre.TextColor3 = Color3.fromRGB(255, 255, 255)
	nombre.TextXAlignment = Enum.TextXAlignment.Left
	nombre.TextScaled = true
	nombre.Parent = tarjeta

	local nombreConstraint = Instance.new("UITextSizeConstraint")
	nombreConstraint.MinTextSize = 13
	nombreConstraint.MaxTextSize = 19
	nombreConstraint.Parent = nombre

	local subtitulo = Instance.new("TextLabel")
	subtitulo.Name = "Subtitulo"
	subtitulo.Position = UDim2.new(0, 12, 0, 36)
	subtitulo.Size = UDim2.new(1, -138, 0, 22)
	subtitulo.BackgroundTransparency = 1
	subtitulo.Font = Enum.Font.GothamMedium
	subtitulo.Text = subtituloTexto
	subtitulo.TextColor3 = colorSubtitulo
	subtitulo.TextXAlignment = Enum.TextXAlignment.Left
	subtitulo.TextScaled = true
	subtitulo.Parent = tarjeta

	local subtituloConstraint = Instance.new("UITextSizeConstraint")
	subtituloConstraint.MinTextSize = 11
	subtituloConstraint.MaxTextSize = 15
	subtituloConstraint.Parent = subtitulo

	local boton = Instance.new("TextButton")
	boton.Name = "BotonComprar"
	boton.AnchorPoint = Vector2.new(1, 0.5)
	boton.Position = UDim2.new(1, -10, 0.5, 0)
	boton.Size = UDim2.new(0, 114, 0, 42)
	boton.BackgroundColor3 = if activo then Color3.fromRGB(46, 175, 95) else Color3.fromRGB(70, 76, 92)
	boton.BorderSizePixel = 0
	boton.Font = Enum.Font.GothamBold
	boton.Text = textoBoton
	boton.TextColor3 = if activo then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(185, 192, 208)
	boton.TextScaled = true
	boton.Active = activo
	boton.AutoButtonColor = activo
	boton.Parent = tarjeta

	local botonCorner = Instance.new("UICorner")
	botonCorner.CornerRadius = UDim.new(0, 8)
	botonCorner.Parent = boton

	local botonPadding = Instance.new("UIPadding")
	botonPadding.PaddingLeft = UDim.new(0, 6)
	botonPadding.PaddingRight = UDim.new(0, 6)
	botonPadding.PaddingTop = UDim.new(0, 4)
	botonPadding.PaddingBottom = UDim.new(0, 4)
	botonPadding.Parent = boton

	local botonConstraint = Instance.new("UITextSizeConstraint")
	botonConstraint.MinTextSize = 11
	botonConstraint.MaxTextSize = 16
	botonConstraint.Parent = boton

	return boton
end

-- Artículo 1: Velocidad (activo, conectado al servidor).
local botonComprarVelocidad = crearTarjetaArticulo(
	1,
	"ArticuloVelocidad",
	"Velocidad",
	string.format("Precio: %d monedas", Config.PrecioVelocidad),
	Color3.fromRGB(255, 225, 115),
	"Comprar",
	true
)

-- Artículos próximos (issues #5, #6 y #7).
crearTarjetaArticulo(
	2,
	"ArticuloSalto",
	"Salto",
	"Sube la altura del salto",
	Color3.fromRGB(175, 188, 210),
	"Próximamente",
	false
)
crearTarjetaArticulo(
	3,
	"ArticuloGravityCoil",
	"Gravity Coil",
	"Baja gravedad al equipar",
	Color3.fromRGB(175, 188, 210),
	"Próximamente",
	false
)
crearTarjetaArticulo(
	4,
	"ArticuloDash",
	"Dash",
	"Impulso rápido hacia adelante",
	Color3.fromRGB(175, 188, 210),
	"Próximamente",
	false
)

local comprando = false

local function actualizarEstadoBoton()
	if player:GetAttribute("TieneVelocidad") == true then
		botonComprarVelocidad.Text = "Comprado"
		botonComprarVelocidad.BackgroundColor3 = Color3.fromRGB(70, 115, 90)
		botonComprarVelocidad.Active = false
		botonComprarVelocidad.AutoButtonColor = false
	elseif comprando then
		botonComprarVelocidad.Text = "Comprando..."
		botonComprarVelocidad.BackgroundColor3 = Color3.fromRGB(100, 110, 125)
		botonComprarVelocidad.Active = false
		botonComprarVelocidad.AutoButtonColor = false
	else
		botonComprarVelocidad.Text = "Comprar"
		botonComprarVelocidad.BackgroundColor3 = Color3.fromRGB(46, 175, 95)
		botonComprarVelocidad.Active = true
		botonComprarVelocidad.AutoButtonColor = true
	end
end

local function mostrarMensaje(texto: string, color: Color3)
	mensajeLabel.Text = texto
	mensajeLabel.TextColor3 = color
end

local function efectoSinMonedas()
	local sonido = Instance.new("Sound")
	sonido.Name = "SonidoSinMonedas"
	sonido.SoundId = "rbxasset://sounds/electronicpingshort.wav"
	sonido.PlaybackSpeed = 0.55
	sonido.Volume = 0.55
	sonido.Parent = SoundService
	sonido:Play()
	Debris:AddItem(sonido, 2)

	-- Pequeña sacudida visual en la ventana para reforzar el aviso.
	local posBase = UDim2.fromScale(0.5, 0.5)
	task.spawn(function()
		for _, dx in ipairs({ -8, 8, -5, 5, 0 }) do
			ventana.Position = UDim2.new(0.5, dx, 0.5, 0)
			task.wait(0.035)
		end
		ventana.Position = posBase
	end)
end

botonTienda.Activated:Connect(function()
	ventana.Visible = not ventana.Visible
end)

botonCerrar.Activated:Connect(function()
	ventana.Visible = false
end)

botonComprarVelocidad.Activated:Connect(function()
	if comprando or player:GetAttribute("TieneVelocidad") == true then
		return
	end

	comprando = true
	mostrarMensaje("Procesando compra...", Color3.fromRGB(200, 215, 235))
	actualizarEstadoBoton()

	local exito, respuesta = pcall(function()
		return comprarVelocidad:InvokeServer()
	end)

	comprando = false

	if not exito then
		mostrarMensaje("No se pudo conectar con la tienda. Intenta de nuevo.", Color3.fromRGB(255, 120, 120))
		actualizarEstadoBoton()
		return
	end

	local motivo = if type(respuesta) == "table" then respuesta.motivo else nil
	local info = if type(motivo) == "string" then MENSAJES_MOTIVO[motivo] else nil

	if info then
		mostrarMensaje(info.texto, info.color)
		if motivo == "sin_monedas" then
			efectoSinMonedas()
		end
	else
		mostrarMensaje("Respuesta inesperada del servidor.", Color3.fromRGB(255, 120, 120))
	end

	actualizarEstadoBoton()
end)

player:GetAttributeChangedSignal("TieneVelocidad"):Connect(actualizarEstadoBoton)
actualizarEstadoBoton()
