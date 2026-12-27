-- T5: Tienda de Velocidad (solo UI y llamada al RemoteFunction sin argumentos).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
ventana.Size = UDim2.new(0.82, 0, 0, 230)
ventana.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
ventana.BackgroundTransparency = 0.05
ventana.BorderSizePixel = 0
ventana.Visible = false
ventana.Parent = screenGui

local ventanaConstraint = Instance.new("UISizeConstraint")
ventanaConstraint.MinSize = Vector2.new(260, 210)
ventanaConstraint.MaxSize = Vector2.new(340, 250)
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

-- Tarjeta del artículo Velocidad.
local articulo = Instance.new("Frame")
articulo.Name = "ArticuloVelocidad"
articulo.Position = UDim2.new(0, 16, 0, 54)
articulo.Size = UDim2.new(1, -32, 0, 72)
articulo.BackgroundColor3 = Color3.fromRGB(32, 38, 54)
articulo.BorderSizePixel = 0
articulo.Parent = ventana

local articuloCorner = Instance.new("UICorner")
articuloCorner.CornerRadius = UDim.new(0, 10)
articuloCorner.Parent = articulo

local nombreArticulo = Instance.new("TextLabel")
nombreArticulo.Name = "Nombre"
nombreArticulo.Position = UDim2.new(0, 14, 0, 8)
nombreArticulo.Size = UDim2.new(1, -28, 0, 28)
nombreArticulo.BackgroundTransparency = 1
nombreArticulo.Font = Enum.Font.GothamBold
nombreArticulo.Text = "Velocidad"
nombreArticulo.TextColor3 = Color3.fromRGB(255, 255, 255)
nombreArticulo.TextXAlignment = Enum.TextXAlignment.Left
nombreArticulo.TextScaled = true
nombreArticulo.Parent = articulo

local nombreConstraint = Instance.new("UITextSizeConstraint")
nombreConstraint.MinTextSize = 14
nombreConstraint.MaxTextSize = 22
nombreConstraint.Parent = nombreArticulo

local precioArticulo = Instance.new("TextLabel")
precioArticulo.Name = "Precio"
precioArticulo.Position = UDim2.new(0, 14, 0, 38)
precioArticulo.Size = UDim2.new(1, -28, 0, 24)
precioArticulo.BackgroundTransparency = 1
precioArticulo.Font = Enum.Font.GothamMedium
precioArticulo.Text = string.format("Precio: %d monedas", Config.PrecioVelocidad)
precioArticulo.TextColor3 = Color3.fromRGB(255, 225, 115)
precioArticulo.TextXAlignment = Enum.TextXAlignment.Left
precioArticulo.TextScaled = true
precioArticulo.Parent = articulo

local precioConstraint = Instance.new("UITextSizeConstraint")
precioConstraint.MinTextSize = 12
precioConstraint.MaxTextSize = 18
precioConstraint.Parent = precioArticulo

-- Mensaje de respuesta del servidor o error.
local mensajeLabel = Instance.new("TextLabel")
mensajeLabel.Name = "Mensaje"
mensajeLabel.Position = UDim2.new(0, 16, 0, 132)
mensajeLabel.Size = UDim2.new(1, -32, 0, 28)
mensajeLabel.BackgroundTransparency = 1
mensajeLabel.Font = Enum.Font.GothamMedium
mensajeLabel.Text = ""
mensajeLabel.TextColor3 = Color3.fromRGB(220, 230, 245)
mensajeLabel.TextScaled = true
mensajeLabel.Parent = ventana

local mensajeConstraint = Instance.new("UITextSizeConstraint")
mensajeConstraint.MinTextSize = 12
mensajeConstraint.MaxTextSize = 16
mensajeConstraint.Parent = mensajeLabel

-- Botón Comprar.
local botonComprar = Instance.new("TextButton")
botonComprar.Name = "BotonComprar"
botonComprar.AnchorPoint = Vector2.new(0.5, 1)
botonComprar.Position = UDim2.new(0.5, 0, 1, -14)
botonComprar.Size = UDim2.new(1, -32, 0, 48)
botonComprar.BackgroundColor3 = Color3.fromRGB(46, 175, 95)
botonComprar.BorderSizePixel = 0
botonComprar.Font = Enum.Font.GothamBold
botonComprar.Text = "Comprar"
botonComprar.TextColor3 = Color3.fromRGB(255, 255, 255)
botonComprar.TextSize = 20
botonComprar.Parent = ventana

local comprarCorner = Instance.new("UICorner")
comprarCorner.CornerRadius = UDim.new(0, 10)
comprarCorner.Parent = botonComprar

local comprando = false

local function actualizarEstadoBoton()
	if player:GetAttribute("TieneVelocidad") == true then
		botonComprar.Text = "Comprado"
		botonComprar.BackgroundColor3 = Color3.fromRGB(70, 115, 90)
		botonComprar.Active = false
		botonComprar.AutoButtonColor = false
	elseif comprando then
		botonComprar.Text = "Comprando..."
		botonComprar.BackgroundColor3 = Color3.fromRGB(100, 110, 125)
		botonComprar.Active = false
		botonComprar.AutoButtonColor = false
	else
		botonComprar.Text = "Comprar"
		botonComprar.BackgroundColor3 = Color3.fromRGB(46, 175, 95)
		botonComprar.Active = true
		botonComprar.AutoButtonColor = true
	end
end

local function mostrarMensaje(texto: string, color: Color3)
	mensajeLabel.Text = texto
	mensajeLabel.TextColor3 = color
end

botonTienda.Activated:Connect(function()
	ventana.Visible = not ventana.Visible
end)

botonCerrar.Activated:Connect(function()
	ventana.Visible = false
end)

botonComprar.Activated:Connect(function()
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
	else
		mostrarMensaje("Respuesta inesperada del servidor.", Color3.fromRGB(255, 120, 120))
	end

	actualizarEstadoBoton()
end)

player:GetAttributeChangedSignal("TieneVelocidad"):Connect(actualizarEstadoBoton)
actualizarEstadoBoton()
