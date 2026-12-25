--[[ Alertas (nuevo): te avisa con un cartel y un sonido cuando
       - aparece una banda que coincide con tus reglas (o, sin reglas, cualquiera en la que encajes),
       - un líder al que escribiste te responde,
       - te invita a su grupo (con botón para aceptar).
     Regla: { bandas = { ICC = true, ... } (vacía = todas), tam = 0|10|25, dif = ""|"N"|"H" } ]]
local _, ns = ...
local B = ns.B
local AL = { avisados = {} }
B.Alertas = AL

function AL:Coincide(a)
	local cfg = B.db.alertas
	local e = B.Perfil:Encaje(a)
	if cfg.soloEncajo and e.nivel == "no" then return false end
	if #cfg.reglas == 0 then return e.nivel == "si" or not cfg.soloEncajo end
	for _, r in ipairs(cfg.reglas) do
		local ok = (not next(r.bandas or {}) or r.bandas[a.banda])
			and (r.tam == 0 or not a.tam or r.tam == a.tam)
			and (r.dif == "" or (a.dif or "N") == r.dif)
		if ok then return true end
	end
	return false
end

local function Sonar(cual)
	if not B.db.alertas.sonido then return end
	if cual == "invitacion" then PlaySound("ReadyCheck") else PlaySound("TellMessage") end
end

B:Escuchar("nuevo", function(a)
	local cfg = B.db.alertas
	if not cfg.activo or B.db.ignorados[a.nombre] then return end
	local k = a.nombre .. (a.banda or "") .. (a.tam or "") .. (a.dif or "")
	if AL.avisados[k] and time() - AL.avisados[k] < 600 then return end
	if not AL:Coincide(a) then return end
	AL.avisados[k] = time()
	Sonar("banda")
	if B.Cartel then B.Cartel:Banda(a) end
end)

B:Escuchar("respuesta", function(a, texto)
	if not B.db.alertas.activo then return end
	Sonar("respuesta")
	if B.Cartel then B.Cartel:Mostrar({ icono = B.IconoBanda(a.banda), titulo = a.nombre .. " te ha respondido", texto = texto, a = a }) end
end)

B:Escuchar("invitacion", function(a)
	Sonar("invitacion")
	if B.Cartel then
		B.Cartel:Mostrar({ icono = B.IconoBanda(a.banda), titulo = "¡" .. a.nombre .. " te invita!", texto = B.Titulo(a), a = a, aceptar = true, dura = 30 })
	end
end)
