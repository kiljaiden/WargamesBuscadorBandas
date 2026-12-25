--[[ Páginas: Jugadores, Mi banda, Alertas, Estadísticas y Ajustes. ]]
local _, ns = ...
local B = ns.B
local K = B.K
local C = K.C
local UI = B.UI

local function Caja(p, titulo, x, y, w, h)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, y); f:SetSize(w, h)
	K.Fondo(f, C.panel, 1, C.borde)
	f.t = K.Texto(f, 11, C.oro, K.FT); f.t:SetPoint("TOPLEFT", 12, -10); f.t:SetText(titulo)
	return f
end

-------------------------------------------------------------------------------
-- Jugadores que buscan banda (nuevo)
-------------------------------------------------------------------------------
UI:Pagina({
	key = "jugadores", titulo = "Jugadores", icono = "Interface\\Icons\\Achievement_GuildPerk_EverybodysFriend", orden = 2,
	cuenta = function() local n = 0; for _ in pairs(B.Anuncios.jugadores) do n = n + 1 end; return n end,
	subtitulo = function() return "Quienes dicen en el chat que buscan banda. Útil si eres tú quien la monta." end,
	crear = function(p)
		p.lista = K.Lista(p, 46, function(lista)
			local f = CreateFrame("Frame", nil, lista)
			K.Fondo(f, C.panel, 1, C.borde)
			f.rol = K.Rol(f, 24); f.rol:SetPoint("LEFT", 12, 0)
			f.nombre = K.Texto(f, 13, C.texto, K.FT); f.nombre:SetPoint("TOPLEFT", f.rol, "TOPRIGHT", 10, 2)
			f.info = K.Texto(f, 11, C.tenue); f.info:SetPoint("TOPLEFT", f.nombre, "BOTTOMLEFT", 0, -3); f.info:SetPoint("RIGHT", -230, 0)
			f.gs = K.Texto(f, 15, C.oro, K.FT, "RIGHT"); f.gs:SetPoint("RIGHT", -200, 0)
			f.inv = K.Boton(f, "Invitar", 80, 24, "primario", function(self) InviteUnit(self:GetParent().dato.nombre) end); f.inv:SetPoint("RIGHT", -100, 0)
			f.tell = K.Boton(f, "Susurrar", 80, 24, "suave", function(self) ChatFrame_SendTell(self:GetParent().dato.nombre) end); f.tell:SetPoint("RIGHT", -12, 0)
			f:EnableMouse(true)
			K.Ayuda(f, function(self) return self.dato and { self.dato.nombre, self.dato.texto } end)
			return f
		end, function(f, j)
			local rol
			for _, r in ipairs({ "tank", "heal", "dps" }) do if j.roles and j.roles[r] then rol = r break end end
			if rol then f.rol:Rol(rol); f.rol:Show() else f.rol:Hide() end
			f.nombre:SetText(B.ColorClase(j.clase) .. j.nombre .. "|r")
			f.info:SetText(("Busca %s  ·  hace %s  ·  %s"):format(B.Titulo(j), B.Hace(j.ultimo), j.canal or ""))
			f.gs:SetText(j.gs and B.GS(j.gs) or "")
		end)
		p.lista:SetPoint("TOPLEFT"); p.lista:SetPoint("BOTTOMRIGHT")
		p.vacia = K.Texto(p, 13, C.tenue, K.FB, "CENTER"); p.vacia:SetPoint("CENTER"); p.vacia:SetWidth(460)
	end,
	mostrar = function(p)
		local l = B.Anuncios:Jugadores()
		p.lista:Datos(l)
		p.vacia:SetText(#l == 0 and (B.db.verJugadores and "Nadie ha dicho todavía que busca banda.\nAparecen solos: «LFG ICC 25 hpala 5.9k», «busco banda icc soy heal»..."
			or "Está apagado en Ajustes.") or "")
	end,
})

-------------------------------------------------------------------------------
-- Mi banda: publicarla en la Red Wargames y anunciarla en el chat (nuevo)
-------------------------------------------------------------------------------
local BOTINES = { "MS>OS", "GDKP", "DKP", "Reserva", "Libre", "Tiradas" }
local function TextoChat()
	local m = B.pj.mia
	local f = m.faltan
	local partes = {}
	if f.tank > 0 then partes[#partes + 1] = f.tank .. " tanque" .. (f.tank > 1 and "s" or "") end
	if f.heal > 0 then partes[#partes + 1] = f.heal .. " heal" .. (f.heal > 1 and "s" or "") end
	if f.dps > 0 then partes[#partes + 1] = f.dps .. " dps" end
	local s = "LFM " .. B.Titulo(m)
	if #partes > 0 then s = s .. " · faltan " .. table.concat(partes, ", ") else s = s .. " · de todo" end
	if (m.gs or 0) > 0 then s = s .. " · " .. B.GS(m.gs) .. "+ GS" end
	if m.botinL and #m.botinL > 0 then s = s .. " · " .. table.concat(m.botinL, " ") end
	if (m.hora or "") ~= "" then s = s .. " · " .. m.hora end
	if (m.nota or "") ~= "" then s = s .. " · " .. m.nota end
	return s .. " · /w " .. (B.player or UnitName("player"))
end
B.TextoMiBanda = TextoChat

UI:Pagina({
	key = "mia", titulo = "Mi banda", icono = "Interface\\Icons\\INV_Letter_15", orden = 3,
	cuenta = function() return B.pj.mia.publicada and 1 or 0 end,
	subtitulo = function()
		local m = B.pj.mia
		return m.publicada and ("Publicada en la Red Wargames · " .. B.Red:Miembros() .. "/" .. m.tam .. " en el grupo") or "Monta tu banda: publícala en la Red Wargames y anúnciala en el chat."
	end,
	crear = function(p)
		local m = B.pj.mia
		m.botinL = m.botinL or {}
		local c1 = Caja(p, "LA BANDA", 0, 0, 380, 214)
		local bandas = {}
		for _, b in ipairs(B.BANDAS) do bandas[#bandas + 1] = { valor = b.key, texto = b.nombre } end
		p.banda = K.Selector(c1, 356, bandas, function() return m.banda end, function(v)
			m.banda = v
			local bd = B.POR_CLAVE[v]
			local ok = false
			for _, t in ipairs(bd.tams) do if t == m.tam then ok = true end end
			if not ok then m.tam = bd.tams[#bd.tams] end
			if not bd.heroico then m.dif = "N" end
			UI:Refrescar()
		end)
		p.banda:SetPoint("TOPLEFT", 12, -30)
		p.chips = {}
		local function fila(y, lista, get, set)
			local x = 12
			for _, it in ipairs(lista) do
				local ch = K.Chip(c1, it[2], it[3] or 60, function() set(it[1]); UI:Refrescar() end)
				ch:SetPoint("TOPLEFT", x, y); x = x + (it[3] or 60) + 4
				ch.marcado = function() return get() == it[1] end
				ch.activo = it.activo
				p.chips[#p.chips + 1] = ch
			end
		end
		fila(-64, { { 10, "10" , 40 }, { 25, "25", 40 }, { 20, "20", 40 }, { 40, "40", 40 } }, function() return m.tam end, function(v) m.tam = v end)
		fila(-90, { { "N", "Normal" }, { "H", "Heroico" } }, function() return m.dif end, function(v) m.dif = v end)
		fila(-116, { { "", "Normal", 70 }, { "semanal", "Semanal", 70 }, { "farm", "Reputación", 80 }, { "logros", "Logros", 70 } }, function() return m.tipo end, function(v) m.tipo = v end)
		local lg = K.Texto(c1, 11, C.tenue); lg:SetPoint("TOPLEFT", 12, -150); lg:SetText("GS mínimo")
		p.gs = K.Edit(c1, 80, 24, "5800"); p.gs:SetPoint("TOPLEFT", 12, -164); p.gs:SetNumeric(true)
		p.gs.alCambiar = function(self) m.gs = tonumber(self:GetText()) or 0 end
		local lh = K.Texto(c1, 11, C.tenue); lh:SetPoint("TOPLEFT", 104, -150); lh:SetText("Hora (opcional)")
		p.hora = K.Edit(c1, 80, 24, "21:30"); p.hora:SetPoint("TOPLEFT", 104, -164)
		p.hora.alCambiar = function(self) m.hora = self:GetText() end
		local ln = K.Texto(c1, 11, C.tenue); ln:SetPoint("TOPLEFT", 196, -150); ln:SetText("Nota")
		p.nota = K.Edit(c1, 172, 24, "ID 10/12, LK en su sitio..."); p.nota:SetPoint("TOPLEFT", 196, -164)
		p.nota.alCambiar = function(self) m.nota = self:GetText() end

		local c2 = Caja(p, "FALTAN", 390, 0, 370, 120)
		p.cont = {}
		for i, r in ipairs({ "tank", "heal", "dps" }) do
			local x = 12 + (i - 1) * 118
			local ic = K.Rol(c2, 28); ic:SetPoint("TOPLEFT", x, -34); ic:Rol(r)
			local n = K.Texto(c2, 22, C.texto, K.FT, "CENTER"); n:SetPoint("LEFT", ic, "RIGHT", 6, 0); n:SetWidth(34)
			local menos = K.Boton(c2, "-", 24, 22, "suave", function() m.faltan[r] = math.max(0, m.faltan[r] - 1); UI:Refrescar() end)
			menos:SetPoint("TOPLEFT", x, -72)
			local mas = K.Boton(c2, "+", 24, 22, "suave", function() m.faltan[r] = math.min(25, m.faltan[r] + 1); UI:Refrescar() end)
			mas:SetPoint("LEFT", menos, "RIGHT", 4, 0)
			local nom = K.Texto(c2, 10, C.tenue); nom:SetPoint("LEFT", mas, "RIGHT", 6, 0); nom:SetText(B.ROLES[r])
			p.cont[r] = n
		end
		local c3 = Caja(p, "BOTÍN", 390, -128, 370, 86)
		p.bot = {}
		for i, nombre in ipairs(BOTINES) do
			local ch = K.Chip(c3, nombre, 78, function()
				local quitado = false
				for j, x in ipairs(m.botinL) do if x == nombre then table.remove(m.botinL, j); quitado = true break end end
				if not quitado then m.botinL[#m.botinL + 1] = nombre end
				UI:Refrescar()
			end)
			ch:SetPoint("TOPLEFT", 12 + ((i - 1) % 4) * 84, -30 - math.floor((i - 1) / 4) * 26)
			ch.nombre = nombre
			p.bot[i] = ch
		end

		local c4 = Caja(p, "PUBLICAR", 0, -224, 760, 150)
		p.vista = K.Texto(c4, 12, C.texto); p.vista:SetPoint("TOPLEFT", 12, -32); p.vista:SetPoint("RIGHT", -12, 0)
		p.red = K.Boton(c4, "Publicar en la Red Wargames", 220, 30, "primario", function() B.Red:Publicar(not B.pj.mia.publicada) end)
		p.red:SetPoint("TOPLEFT", 12, -70)
		K.Ayuda(p.red, { "Red Wargames", "Tu banda sale «verificada» en el buscador de todos los que lo tienen, con los datos exactos y cuánta gente llevas.",
			"Se repite sola cada 90 s y se retira al llenarse." })
		local canales = function()
			local l = { { valor = "SAY", texto = "Decir" }, { valor = "YELL", texto = "Gritar" }, { valor = "GUILD", texto = "Hermandad" } }
			local lista = { GetChannelList() }
			for i = 1, #lista, 2 do
				if not B.Red:EsSuCanal(lista[i + 1]) then l[#l + 1] = { valor = tostring(lista[i]), texto = lista[i] .. ". " .. lista[i + 1] } end
			end
			return l
		end
		p.canal = K.Selector(c4, 180, canales, function() return B.pj.mia.canal ~= "" and B.pj.mia.canal or "SAY" end, function(v) B.pj.mia.canal = v end)
		p.canal:SetPoint("LEFT", p.red, "RIGHT", 14, 0)
		p.chat = K.Boton(c4, "Anunciar en el chat", 160, 30, "suave", function()
			local cn = B.pj.mia.canal ~= "" and B.pj.mia.canal or "SAY"
			local num = tonumber(cn)
			if num then SendChatMessage(TextoChat(), "CHANNEL", nil, num) else SendChatMessage(TextoChat(), cn) end
		end)
		p.chat:SetPoint("LEFT", p.canal, "RIGHT", 8, 0)
		p.prt = K.Boton(c4, "Repetir con Raid Tools", 170, 30, "suave", function()
			local P = PathwatchRaidTools
			if P and P.Hub then P.Hub:Open("lfm") end
		end)
		p.prt:SetPoint("TOPLEFT", 12, -108)
		K.Ayuda(p.prt, { "Pathwatch Raid Tools", "Su «Anuncio de banda» repite el anuncio en los canales que elijas y se para solo al llenar la banda." })
		p.nota2 = K.Texto(c4, 11, C.tenue); p.nota2:SetPoint("LEFT", p.prt, "RIGHT", 12, 0); p.nota2:SetPoint("RIGHT", -12, 0)
	end,
	mostrar = function(p)
		local m = B.pj.mia
		p.banda:Pintar()
		local bd = B.POR_CLAVE[m.banda]
		for _, ch in ipairs(p.chips) do
			ch:Marcar(ch.marcado() and true or false)
		end
		for r, n in pairs(p.cont) do n:SetText(m.faltan[r]) end
		for _, ch in ipairs(p.bot) do
			local on = false
			for _, x in ipairs(m.botinL) do if x == ch.nombre then on = true end end
			ch:Marcar(on)
		end
		if not p.gs:HasFocus() then p.gs:SetText((m.gs or 0) > 0 and tostring(m.gs) or "") end
		if not p.hora:HasFocus() then p.hora:SetText(m.hora or "") end
		if not p.nota:HasFocus() then p.nota:SetText(m.nota or "") end
		p.vista:SetText("|cff8c96a6Así se verá en el chat:|r  " .. TextoChat())
		p.red.t:SetText(m.publicada and "Retirar de la Red Wargames" or "Publicar en la Red Wargames")
		p.red:Estilo(m.publicada and "peligro" or "primario")
		local P = PathwatchRaidTools
		if P and P.Hub and P.byKey and P.byKey.lfm then p.prt:Show(); p.nota2:SetText("Para repetirlo solo en el chat cada minuto.")
		else p.prt:Hide(); p.nota2:SetText("") end
		if bd and not bd.heroico then for _, ch in ipairs(p.chips) do if ch.t:GetText() == "Heroico" then ch:SetAlpha(0.3) end end
		else for _, ch in ipairs(p.chips) do ch:SetAlpha(1) end end
	end,
})

-------------------------------------------------------------------------------
-- Alertas
-------------------------------------------------------------------------------
UI:Pagina({
	key = "alertas", titulo = "Alertas", icono = "Interface\\Icons\\INV_Misc_Bell_01", orden = 4,
	cuenta = function() return #B.db.alertas.reglas end,
	sub = "Te avisa con un cartel y un sonido. Sin reglas: cualquier banda en la que encajes.",
	crear = function(p)
		local cfg = B.db.alertas
		local c1 = Caja(p, "GENERAL", 0, 0, 760, 92)
		K.Interruptor(c1, "Alertas encendidas", function() return cfg.activo end, function(v) cfg.activo = v end, 200):SetPoint("TOPLEFT", 12, -32)
		K.Interruptor(c1, "Con sonido", function() return cfg.sonido end, function(v) cfg.sonido = v end, 160):SetPoint("TOPLEFT", 230, -32)
		K.Interruptor(c1, "Solo si encajo (o casi)", function() return cfg.soloEncajo end, function(v) cfg.soloEncajo = v end, 220):SetPoint("TOPLEFT", 410, -32)
		K.Boton(c1, "Probar el cartel", 140, 24, "suave", function()
			B.Cartel:Mostrar({ icono = B.IconoBanda("ICC"), titulo = "ICC 25 HC · encajas", texto = "Ejemplo: Arthasito busca 2 sanadores, 5.8k GS." })
		end):SetPoint("TOPLEFT", 12, -60)

		local c2 = Caja(p, "NUEVA REGLA", 0, -100, 760, 124)
		p.nueva = { bandas = {}, tam = 0, dif = "" }
		p.chips = {}
		local x = 12
		for _, b in ipairs(B.BANDAS) do
			if b.exp == "WotLK" then
				local ch = K.Chip(c2, b.corto:sub(1, 9), 66, function() p.nueva.bandas[b.key] = not p.nueva.bandas[b.key] or nil; UI:Refrescar() end)
				ch:SetPoint("TOPLEFT", x, -30); x = x + 70
				ch.marcado = function() return p.nueva.bandas[b.key] end
				p.chips[#p.chips + 1] = ch
			end
		end
		x = 12
		for _, it in ipairs({ { 0, "Cualquier tamaño", 110 }, { 10, "10", 40 }, { 25, "25", 40 } }) do
			local ch = K.Chip(c2, it[2], it[3], function() p.nueva.tam = it[1]; UI:Refrescar() end)
			ch:SetPoint("TOPLEFT", x, -58); x = x + it[3] + 4
			ch.marcado = function() return p.nueva.tam == it[1] end
			p.chips[#p.chips + 1] = ch
		end
		x = x + 10
		for _, it in ipairs({ { "", "Cualquier dificultad", 120 }, { "N", "Normal", 60 }, { "H", "Heroico", 60 } }) do
			local ch = K.Chip(c2, it[2], it[3], function() p.nueva.dif = it[1]; UI:Refrescar() end)
			ch:SetPoint("TOPLEFT", x, -58); x = x + it[3] + 4
			ch.marcado = function() return p.nueva.dif == it[1] end
			p.chips[#p.chips + 1] = ch
		end
		K.Boton(c2, "Añadir regla", 130, 26, "primario", function()
			table.insert(cfg.reglas, { bandas = p.nueva.bandas, tam = p.nueva.tam, dif = p.nueva.dif })
			p.nueva = { bandas = {}, tam = 0, dif = "" }
			UI:Refrescar()
		end):SetPoint("TOPLEFT", 12, -88)

		local c3 = Caja(p, "TUS REGLAS", 0, -232, 760, 220)
		p.lista = K.Lista(c3, 30, function(lista)
			local f = CreateFrame("Frame", nil, lista)
			K.Fondo(f, C.panel2, 1, C.borde)
			f.t = K.Texto(f, 12); f.t:SetPoint("LEFT", 10, 0)
			f.x = K.Boton(f, "Quitar", 60, 20, "peligro", function(self) table.remove(cfg.reglas, self:GetParent().indice); UI:Refrescar() end)
			f.x:SetPoint("RIGHT", -6, 0)
			return f
		end, function(f, r)
			local b = {}
			for k in pairs(r.bandas or {}) do b[#b + 1] = B.POR_CLAVE[k] and B.POR_CLAVE[k].corto or k end
			table.sort(b)
			f.t:SetText((#b > 0 and table.concat(b, ", ") or "Todas las bandas") .. "  ·  " .. (r.tam == 0 and "cualquier tamaño" or (r.tam .. " jugadores"))
				.. "  ·  " .. (r.dif == "" and "cualquier dificultad" or r.dif == "H" and "heroico" or "normal"))
		end)
		p.lista:SetPoint("TOPLEFT", 10, -30); p.lista:SetPoint("BOTTOMRIGHT", -6, 8)
		p.vacia = K.Texto(c3, 12, C.tenue, K.FB, "CENTER"); p.vacia:SetPoint("CENTER", 0, -10)
	end,
	mostrar = function(p)
		for _, ch in ipairs(p.chips) do ch:Marcar(ch.marcado() and true or false) end
		p.lista:Datos(B.db.alertas.reglas)
		p.vacia:SetText(#B.db.alertas.reglas == 0 and "Sin reglas: te avisa de cualquier banda en la que encajes." or "")
	end,
})

-------------------------------------------------------------------------------
-- Estadísticas (nuevo)
-------------------------------------------------------------------------------
local function Barras(p, n, w, h)
	local f = CreateFrame("Frame", nil, p); f:SetSize(w, h)
	f.b, f.l = {}, {}
	local ancho = w / n
	for i = 1, n do
		local t = K.Tex(f, "ARTWORK", C.oro); t:SetWidth(math.max(2, ancho - 3)); t:SetPoint("BOTTOMLEFT", (i - 1) * ancho, 14)
		local l = K.Texto(f, 9, C.tenue, K.FB, "CENTER"); l:SetPoint("TOP", t, "BOTTOM", 0, -2); l:SetWidth(ancho + 6)
		f.b[i], f.l[i] = t, l
	end
	function f:Poner(vals, etiquetas, resalta)
		local max = 1
		for _, v in ipairs(vals) do if v > max then max = v end end
		for i, t in ipairs(self.b) do
			local v = vals[i] or 0
			t:SetHeight(math.max(1, (h - 30) * v / max))
			local c = (resalta == i) and C.verde or (v > 0 and C.oro or C.panel2)
			t:SetVertexColor(c[1], c[2], c[3], v > 0 and 0.9 or 1)
			self.l[i]:SetText(etiquetas and etiquetas[i] or "")
		end
	end
	return f
end

UI:Pagina({
	key = "estadisticas", titulo = "Estadísticas", icono = "Interface\\Icons\\INV_Misc_Note_05", orden = 5,
	sub = "Qué bandas se montan y a qué hora (lo que ha visto tu buscador en los últimos 14 días).",
	crear = function(p)
		local c1 = Caja(p, "AHORA MISMO", 0, 0, 370, 230)
		p.ahora = Barras(c1, #B.ATAJOS + 1, 340, 180); p.ahora:SetPoint("TOPLEFT", 14, -36)
		local c2 = Caja(p, "ÚLTIMAS 24 HORAS", 380, 0, 380, 230)
		p.dia = Barras(c2, 24, 350, 180); p.dia:SetPoint("TOPLEFT", 14, -36)
		local c3 = Caja(p, "MEJOR HORA PARA CADA BANDA (14 DÍAS)", 0, -240, 470, 212)
		p.mejor = K.Texto(c3, 12, C.texto); p.mejor:SetPoint("TOPLEFT", 12, -32); p.mejor:SetPoint("RIGHT", -12, 0); p.mejor:SetJustifyV("TOP"); p.mejor:SetSpacing(4)
		local c4 = Caja(p, "LÍDERES MÁS ACTIVOS (ESTA SESIÓN)", 480, -240, 280, 212)
		p.lideres = K.Texto(c4, 12, C.texto); p.lideres:SetPoint("TOPLEFT", 12, -32); p.lideres:SetPoint("RIGHT", -12, 0); p.lideres:SetJustifyV("TOP"); p.lideres:SetSpacing(4)
	end,
	mostrar = function(p)
		-- ahora
		local cuenta, et = {}, {}
		for i, k in ipairs(B.ATAJOS) do cuenta[i] = 0; et[i] = B.POR_CLAVE[k].corto:sub(1, 6) end
		cuenta[#B.ATAJOS + 1] = 0; et[#B.ATAJOS + 1] = "Otras"
		for _, a in pairs(B.Anuncios.anuncios) do
			local idx = #B.ATAJOS + 1
			for i, k in ipairs(B.ATAJOS) do if k == a.banda then idx = i end end
			cuenta[idx] = cuenta[idx] + 1
		end
		p.ahora:Poner(cuenta, et)
		-- 24 horas
		local hist = B.db.historial
		local h0 = math.floor(time() / 3600)
		local dia, etd = {}, {}
		for i = 1, 24 do
			local k = h0 - 24 + i
			local s = 0
			for _, n in pairs(hist[k] or {}) do s = s + n end
			dia[i] = s
			etd[i] = (i % 3 == 0) and date("%H", k * 3600) or ""
		end
		p.dia:Poner(dia, etd, 24)
		-- mejor hora por banda
		local porBanda = {}
		for k, t in pairs(hist) do
			local hora = tonumber(date("%H", k * 3600))
			for banda, n in pairs(t) do
				porBanda[banda] = porBanda[banda] or {}
				porBanda[banda][hora] = (porBanda[banda][hora] or 0) + n
			end
		end
		local filas = {}
		for banda, horas in pairs(porBanda) do
			local mh, mv, tot = 0, -1, 0
			for hh, v in pairs(horas) do tot = tot + v; if v > mv then mh, mv = hh, v end end
			filas[#filas + 1] = { banda = banda, h = mh, tot = tot }
		end
		table.sort(filas, function(x, y) return x.tot > y.tot end)
		local l = {}
		for i = 1, math.min(9, #filas) do
			local f = filas[i]
			l[#l + 1] = ("%s  |cff8c96a6sobre las|r %02d:00  |cff8c96a6(%d anuncios)|r"):format(B.POR_CLAVE[f.banda] and B.POR_CLAVE[f.banda].corto or f.banda, f.h, f.tot)
		end
		p.mejor:SetText(#l > 0 and table.concat(l, "\n") or "|cff5c6675Aún no hay datos: se van guardando solos.|r")
		-- líderes
		local lid = {}
		for n, v in pairs(B.Anuncios.lideres) do lid[#lid + 1] = { n = n, v = v } end
		table.sort(lid, function(x, y) return x.v > y.v end)
		local ll = {}
		for i = 1, math.min(9, #lid) do
			local a = B.Anuncios.anuncios[lid[i].n]
			ll[#ll + 1] = ("%s%s|r  |cff8c96a6%d avisos%s|r"):format(B.ColorClase(a and a.clase), lid[i].n, lid[i].v, a and (" · " .. B.Titulo(a)) or "")
		end
		p.lideres:SetText(#ll > 0 and table.concat(ll, "\n") or "|cff5c6675Nadie todavía.|r")
	end,
})

-------------------------------------------------------------------------------
-- Ajustes
-------------------------------------------------------------------------------
UI:Pagina({
	key = "ajustes", titulo = "Ajustes", icono = "Interface\\Icons\\Trade_Engineering", orden = 6,
	sub = "Creado por Don Arequipa - Líder de la Comunidad Wargames.",
	crear = function(p)
		local db = B.db
		local c1 = Caja(p, "LECTURA DEL CHAT", 0, 0, 375, 172)
		local lc = K.Texto(c1, 12); lc:SetPoint("TOPLEFT", 12, -34); lc:SetText("Quitar el anuncio si no se repite en")
		K.Deslizador(c1, 150, 60, 600, 30, function() return db.caduca end, function(v) db.caduca = v end, function(v) return math.floor(v / 60) .. " min " .. (v % 60 > 0 and (v % 60 .. " s") or "") end)
			:SetPoint("TOPLEFT", 12, -56)
		K.Interruptor(c1, "Apuntar a los que buscan banda", function() return db.verJugadores end, function(v) db.verJugadores = v end, 340):SetPoint("TOPLEFT", 12, -84)
		K.Interruptor(c1, "Quitar del chat los anuncios ya recogidos", function() return db.ocultarChat end, function(v) db.ocultarChat = v end, 340):SetPoint("TOPLEFT", 12, -110)
		K.Interruptor(c1, "Red Wargames (bandas verificadas)", function() return db.red end, function(v) db.red = v; if v then B.Red:Unirse() else B.Red:Salir() end end, 340)
			:SetPoint("TOPLEFT", 12, -136)

		local c2 = Caja(p, "TU SOLICITUD", 385, 0, 375, 172)
		local e = K.Edit(c2, 350, 26, B.DEFAULTS.plantilla); e:SetPoint("TOPLEFT", 12, -32)
		e:SetText(db.plantilla or "")
		e.alCambiar = function(self) db.plantilla = self:GetText() ~= "" and self:GetText() or B.DEFAULTS.plantilla end
		local ay = K.Texto(c2, 11, C.tenue); ay:SetPoint("TOPLEFT", 12, -66); ay:SetPoint("RIGHT", -12, 0)
		ay:SetText("Palabras que se cambian solas:\n{rol}  {spec}  {clase}  {gs}  {banda}  {logro}  {nivel}\n\n{logro} enlaza tu mejor logro de esa banda, si lo tienes.")
		K.Boton(c2, "Volver al de serie", 140, 22, "suave", function() db.plantilla = B.DEFAULTS.plantilla; e:SetText(db.plantilla) end):SetPoint("BOTTOMLEFT", 12, 10)

		local c3 = Caja(p, "LISTAS", 0, -182, 375, 130)
		p.listas = K.Texto(c3, 12); p.listas:SetPoint("TOPLEFT", 12, -34); p.listas:SetPoint("RIGHT", -12, 0)
		K.Boton(c3, "Vaciar ignorados", 150, 24, "suave", function() wipe(db.ignorados); UI:Refrescar() end):SetPoint("BOTTOMLEFT", 12, 12)
		K.Boton(c3, "Vaciar favoritos", 150, 24, "suave", function() wipe(db.favoritos); UI:Refrescar() end):SetPoint("LEFT", c3, "BOTTOMLEFT", 170, 24)
		local c4 = Caja(p, "VARIOS", 385, -182, 375, 130)
		K.Interruptor(c4, "Botón en el minimapa", function() return not db.minimapa.oculto end, function(v) db.minimapa.oculto = not v; if B.Minimapa then B.Minimapa:Pintar() end end, 300)
			:SetPoint("TOPLEFT", 12, -34)
		K.Boton(c4, "Borrar estadísticas", 160, 24, "peligro", function() wipe(db.historial); UI:Refrescar() end):SetPoint("TOPLEFT", 12, -64)
		if ns.Letra then
			local lt = K.Texto(c4, 11, C.tenue); lt:SetPoint("TOPLEFT", 190, -68); lt:SetText("Letra: botón «Aa» de arriba")
		end
		local c5 = Caja(p, "ÓRDENES", 0, -322, 760, 130)
		local o = K.Texto(c5, 12, C.texto); o:SetPoint("TOPLEFT", 12, -34); o:SetPoint("RIGHT", -12, 0); o:SetSpacing(3)
		o:SetText("|cfff2b33d/bb|r  abre o cierra el buscador      |cfff2b33d/bb jugadores|r  quién busca banda      |cfff2b33d/bb mia|r  tu banda\n"
			.. "|cfff2b33d/bb alertas|r      |cfff2b33d/bb estadisticas|r      |cfff2b33d/bb ajustes|r\n"
			.. "|cfff2b33d/bb prueba <texto>|r  enseña cómo lee el buscador un mensaje (útil para afinar)\n\n"
			.. "|cff8c96a6Ideas de RaidBrowser (Act/Horsebreed); código, lector e interfaz propios.|r")
	end,
	mostrar = function(p)
		local ni, nf = 0, 0
		for _ in pairs(B.db.ignorados) do ni = ni + 1 end
		for _ in pairs(B.db.favoritos) do nf = nf + 1 end
		p.listas:SetText(("Ignorados: %d\nFavoritos: %d  (salen los primeros con una estrella)"):format(ni, nf))
	end,
})
