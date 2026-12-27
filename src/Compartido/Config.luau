-- Valores del juego. Los leen el servidor y el cliente.
return table.freeze({
	PrecioVelocidad = 10,
	VelocidadNormal = 16,
	VelocidadComprada = 24,
	ReaparicionMoneda = 10, -- segundos
	EscalonDesaparece = 0.5, -- segundos después de tocarlo
	EscalonReaparece = 3, -- segundos después de desaparecer
	CilindroVuelta = 4, -- segundos por vuelta
	CilindroRagdoll = 2, -- segundos en ragdoll tras el golpe
	PrecioSalto = 10,
	SaltoNormal = 7.2, -- studs de altura
	SaltoComprado = 12,
	PrecioGravityCoil = 15,
	GravedadCoil = 0.35, -- fracción de la gravedad normal al equiparlo
	PrecioDash = 20,
	FuerzaDash = 70, -- studs por segundo
	CooldownDash = 2, -- segundos
})
