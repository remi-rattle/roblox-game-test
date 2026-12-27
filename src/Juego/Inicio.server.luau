-- Arranca el juego en orden.
local Juego = script.Parent

require(Juego.Remotos)
require(Juego.Peligros).iniciar()
require(Juego.Progreso).iniciar()
require(Juego.Monedas).iniciar()
require(Juego.Compra).iniciar()
require(Juego.Escalones).iniciar()
require(Juego.Cilindro).iniciar()
