--[[ Página «Bandas»: filtros, tarjetas y detalle con la solicitud. ]]
local _, ns = ...
local B = ns.B
local K = B.K
local C = K.C
local UI = B.UI

local DET = 318      -- ancho del detalle
local ALTO_FILA = 62
local ALTO_COMPACTA = 26
local sel            -- nombre del líder elegido

local function Pill(p, w)
	local f = CreateFrame("Frame", nil, p); f:SetSize(w or 70, 18)
	K.Fondo(f, C.panel2, 1, C.borde)
	f.t = K.Texto(f, 11, C.texto, K.FT, "CENTER"); f.t:SetPoint("CENTER", 0, 0)
	function f:Poner(texto, col)
		self.t:SetText(texto)
		col = col or C.tenue
		self:SetBackdropColor(col[1] * 0.18, col[2] * 0.18, col[3] * 0.18, 1)
		self:SetBackdropBorderColor(col[1], col[2], col[3], 0.9)
		self.t:SetTextColor(col[1], col[2], col[3])
	end
	return f
end

-- Papeles que faltan: iconos con cantidad
local function Roles(p)
	local f = CreateFrame("Frame", nil, p); f:SetSize(96, 20)
	f.r = {}
	for i, r in ipairs({ "tank", "heal", "dps" }) do
		local ic = K.Rol(f, 16); ic:SetPoint("LEFT", (i - 1) * 32, 0); ic:Rol(r)
		local n = K.Texto(f, 11, C.texto, K.FT); n:SetPoint("LEFT", ic, "RIGHT", 1, 0)
		f.r[r] = { ic = ic, n = n }
	end
	function f:Poner(a)
		for r, x in pairs(self.r) do
			local v = a.todos and true or a.roles[r]
			x.ic:SetDesaturated(not v); x.ic:SetAlpha(v and 1 or 0.25)
			x.n:SetText(type(v) == "number" and v or "")
		end
	end
	return f
end

local function GSColor(req)
	local _, _, gs = B.Perfil:Datos()
	if not req then return C.tenue end
	if not gs then return C.ambar end
	if gs >= req then return C.verde elseif gs >= req - 300 then return C.ambar end
	return C.rojo
end

-------------------------------------------------------------------------------
-- Tarjeta
-------------------------------------------------------------------------------
local ClicFila
local function CrearFila(lista)
	local f = CreateFrame("Button", nil, lista)
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	K.Fondo(f, C.panel, 1, C.borde)
	f.marco = CreateFrame("Frame", nil, f); f.marco:SetSize(44, 44); f.marco:SetPoint("LEFT", 9, 0)
	K.Fondo(f.marco, C.panel2, 1, C.borde2)
	f.ico = f.marco:CreateTexture(nil, "ARTWORK"); f.ico:SetPoint("TOPLEFT", 2, -2); f.ico:SetPoint("BOTTOMRIGHT", -2, 2); f.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	f.fav = f.marco:CreateTexture(nil, "OVERLAY"); f.fav:SetSize(16, 16); f.fav:SetPoint("TOPLEFT", -5, 5)
	f.fav:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
	f.titulo = K.Texto(f, 14, C.texto, K.FT); f.titulo:SetPoint("TOPLEFT", f.marco, "TOPRIGHT", 10, -3)
	f.ver = f:CreateTexture(nil, "OVERLAY"); f.ver:SetSize(14, 14); f.ver:SetPoint("LEFT", f.titulo, "RIGHT", 5, 0)
	f.ver:SetTexture("Interface\\RAIDFRAME\\ReadyCheck-Ready")
	f.extra = K.Texto(f, 11, C.tenue); f.extra:SetPoint("LEFT", f.ver, "RIGHT", 4, 0); f.extra:SetPoint("RIGHT", f, "RIGHT", -190, 0)
	f.lider = K.Texto(f, 12, C.texto); f.lider:SetPoint("TOPLEFT", f.titulo, "BOTTOMLEFT", 0, -5); f.lider:SetPoint("RIGHT", f, "RIGHT", -110, 0)
	f.estado = K.Texto(f, 11, C.verde, K.FT); f.estado:SetPoint("TOPLEFT", f.lider, "BOTTOMLEFT", 0, -3)
	f.encaje = Pill(f, 84); f.encaje:SetPoint("TOPRIGHT", -10, -8)
	f.gs = Pill(f, 52); f.gs:SetPoint("RIGHT", f.encaje, "LEFT", -6, 0)
	f.roles = Roles(f); f.roles:SetPoint("BOTTOMRIGHT", -2, 9)
	f.fresco = K.Barra(f, 2, C.oro); f.fresco:SetPoint("BOTTOMLEFT", 1, 1); f.fresco:SetPoint("BOTTOMRIGHT", -1, 1)
	f.hl = K.Tex(f, "BACKGROUND", C.hover); f.hl:SetPoint("TOPLEFT", 1, -1); f.hl:SetPoint("BOTTOMRIGHT", -1, 1); f.hl:Hide()
	f:SetScript("OnEnter", function(self) self.hl:Show() end)
	f:SetScript("OnLeave", function(self) self.hl:Hide() end)
	f:SetScript("OnClick", ClicFila)
	return f
end

ClicFila = function(self, btn)
	local a = self.dato
	if not a then return end
	if btn == "RightButton" then
		K.Menu(self.lider, {
			{ texto = "Enviar mi solicitud", f = function() B.Anuncios:Solicitar(a, B.Perfil:Solicitud(a)) end },
			{ texto = "Susurrar", f = function() ChatFrame_SendTell(a.nombre) end },
			{ texto = B.db.favoritos[a.nombre] and "Quitar de favoritos" or "Marcar como favorito", f = function() B.db.favoritos[a.nombre] = not B.db.favoritos[a.nombre] or nil end },
			{ texto = "Ignorar a " .. a.nombre, f = function() B.db.ignorados[a.nombre] = true; B.Anuncios:Quitar(a.nombre) end },
		}, function(it) it.f(); B:Avisar("cambios") end)
		return
	end
	sel = a.nombre
	PlaySound("igMainMenuOptionCheckBoxOn")
	UI:Refrescar()
end

local function PintarFila(f, a)
	local e = a.encaje or B.Perfil:Encaje(a)
	local niv = K.NIVEL[e.nivel]
	f.ico:SetTexture(B.IconoBanda(a.banda))
	f.marco:SetBackdropBorderColor(niv[1][1], niv[1][2], niv[1][3], 1)
	f.titulo:SetText(B.Titulo(a))
	if a.verificado then f.ver:Show(); f.ver:SetWidth(14) else f.ver:Hide(); f.ver:SetWidth(1) end
	local ex = {}
	if a.id then ex[#ex + 1] = a.id end
	if a.hora then ex[#ex + 1] = a.hora end
	if a.red and a.red.miembros then ex[#ex + 1] = a.red.miembros .. "/" .. (a.red.max or "?") end
	if #a.botin > 0 then ex[#ex + 1] = table.concat(a.botin, " ") end
	f.extra:SetText(#ex > 0 and table.concat(ex, "  ·  ") or "")
	local veces = a.veces > 1 and ("  ·  " .. a.veces .. " avisos") or ""
	f.lider:SetText(B.ColorClase(a.clase) .. a.nombre .. "|r  |cff8c96a6·  hace " .. B.Hace(a.ultimo) .. veces .. "  ·  " .. (a.canal or "") .. "|r")
	if a.invitado then f.estado:SetText("¡Te ha invitado!"); f.estado:SetTextColor(C.oro[1], C.oro[2], C.oro[3])
	elseif a.solicitado then
		local resp = 0
		for _, h in ipairs(a.hilo) do if not h.yo then resp = resp + 1 end end
		f.estado:SetText("Solicitado hace " .. B.Hace(a.solicitado) .. (resp > 0 and ("  ·  " .. resp .. " respuesta" .. (resp > 1 and "s" or "")) or ""))
		f.estado:SetTextColor(C.verde[1], C.verde[2], C.verde[3])
	else f.estado:SetText("") end
	f.encaje:Poner(niv[2], niv[1])
	if a.gs then f.gs:Show(); f.gs:Poner(B.GS(a.gs), GSColor(a.gs)) else f.gs:Hide() end
	f.roles:Poner(a)
	if B.db.favoritos[a.nombre] then f.fav:Show() else f.fav:Hide() end
	local edad = (time() - a.ultimo) / math.max(30, B.db.caduca or 180)
	f.fresco:Valor(1 - edad, edad < 0.5 and C.oro or C.tenue)
	if a.nombre == sel then f:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1) else f:SetBackdropBorderColor(C.borde[1], C.borde[2], C.borde[3], 1) end
end

-------------------------------------------------------------------------------
-- Fila compacta (una línea: icono, banda, líder, edad, GS y papeles)
-------------------------------------------------------------------------------
local function CrearFilaC(lista)
	local f = CreateFrame("Button", nil, lista)
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	K.Fondo(f, C.panel, 1, C.borde)
	f.marca = K.Tex(f, "OVERLAY", C.verde); f.marca:SetWidth(3); f.marca:SetPoint("TOPLEFT", 1, -1); f.marca:SetPoint("BOTTOMLEFT", 1, 1)
	f.ico = f:CreateTexture(nil, "ARTWORK"); f.ico:SetSize(20, 20); f.ico:SetPoint("LEFT", 7, 0); f.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	f.fav = f:CreateTexture(nil, "OVERLAY"); f.fav:SetSize(11, 11); f.fav:SetPoint("TOPLEFT", f.ico, -4, 4)
	f.fav:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
	f.titulo = K.Texto(f, 12, C.texto, K.FT); f.titulo:SetPoint("LEFT", f.ico, "RIGHT", 7, 0); f.titulo:SetWidth(112); f.titulo:SetHeight(14)
	f.lider = K.Texto(f, 11, C.texto); f.lider:SetPoint("LEFT", f.titulo, "RIGHT", 4, 0); f.lider:SetPoint("RIGHT", f, "RIGHT", -156, 0); f.lider:SetHeight(14)
	f.gs = K.Texto(f, 11, C.tenue, K.FT, "RIGHT"); f.gs:SetPoint("RIGHT", -110, 0); f.gs:SetWidth(42)
	f.roles = Roles(f); f.roles:SetPoint("RIGHT", -6, 0)
	f.hl = K.Tex(f, "BACKGROUND", C.hover); f.hl:SetPoint("TOPLEFT", 1, -1); f.hl:SetPoint("BOTTOMRIGHT", -1, 1); f.hl:Hide()
	f:SetScript("OnEnter", function(self)
		self.hl:Show()
		local a = self.dato
		if not a then return end
		local e = a.encaje or B.Perfil:Encaje(a)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(B.Titulo(a), 1, 1, 1)
		GameTooltip:AddLine(K.NIVEL[e.nivel][2], K.NIVEL[e.nivel][1][1], K.NIVEL[e.nivel][1][2], K.NIVEL[e.nivel][1][3])
		for _, m in ipairs(e.motivos or {}) do GameTooltip:AddLine(m, 0.8, 0.8, 0.8, true) end
		if a.texto then GameTooltip:AddLine(" "); GameTooltip:AddLine(a.texto, 0.55, 0.59, 0.65, true) end
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function(self) self.hl:Hide(); GameTooltip:Hide() end)
	f:SetScript("OnClick", ClicFila)
	return f
end

local function PintarFilaC(f, a)
	local e = a.encaje or B.Perfil:Encaje(a)
	local niv = K.NIVEL[e.nivel]
	f.ico:SetTexture(B.IconoBanda(a.banda))
	f.marca:SetVertexColor(niv[1][1], niv[1][2], niv[1][3])
	f.titulo:SetText(B.Titulo(a) .. (a.verificado and " |TInterface\\RAIDFRAME\\ReadyCheck-Ready:11|t" or ""))
	local estado = a.invitado and "  |cfff2bd52¡invitado!|r" or (a.solicitado and "  |cff47d69esolicitado|r" or "")
	f.lider:SetText(B.ColorClase(a.clase) .. a.nombre .. "|r |cff8c96a6" .. B.Hace(a.ultimo) .. "|r" .. estado)
	if a.gs then
		local c = GSColor(a.gs)
		f.gs:SetText(B.GS(a.gs)); f.gs:SetTextColor(c[1], c[2], c[3])
	else f.gs:SetText("") end
	f.roles:Poner(a)
	if B.db.favoritos[a.nombre] then f.fav:Show() else f.fav:Hide() end
	if a.nombre == sel then f:SetBackdropBorderColor(C.oro[1], C.oro[2], C.oro[3], 1) else f:SetBackdropBorderColor(C.borde[1], C.borde[2], C.borde[3], 1) end
end

-------------------------------------------------------------------------------
-- Detalle
-------------------------------------------------------------------------------
local function Seccion(p, texto, y)
	local t = K.Texto(p, 10, C.tenue, K.FT); t:SetPoint("TOPLEFT", 12, y); t:SetText(texto)
	return t
end

local function CrearDetalle(p)
	local d = CreateFrame("Frame", nil, p)
	d:SetPoint("TOPRIGHT", 0, -66); d:SetPoint("BOTTOMRIGHT"); d:SetWidth(DET)
	K.Fondo(d, C.panel, 1, C.borde)
	d.vacio = K.Texto(d, 13, C.tenue, K.FB, "CENTER"); d.vacio:SetPoint("CENTER"); d.vacio:SetWidth(DET - 40)
	d.c = CreateFrame("Frame", nil, d); d.c:SetAllPoints()
	local c = d.c
	c.marco = CreateFrame("Frame", nil, c); c.marco:SetSize(48, 48); c.marco:SetPoint("TOPLEFT", 12, -12)
	K.Fondo(c.marco, C.panel2, 1, C.borde2)
	c.ico = c.marco:CreateTexture(nil, "ARTWORK"); c.ico:SetPoint("TOPLEFT", 2, -2); c.ico:SetPoint("BOTTOMRIGHT", -2, 2); c.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	c.titulo = K.Texto(c, 16, C.texto, K.FT); c.titulo:SetPoint("TOPLEFT", c.marco, "TOPRIGHT", 10, -4); c.titulo:SetPoint("RIGHT", -12, 0)
	c.lider = K.Texto(c, 12, C.texto); c.lider:SetPoint("TOPLEFT", c.titulo, "BOTTOMLEFT", 0, -4); c.lider:SetPoint("RIGHT", -12, 0)
	c.nombreBanda = K.Texto(c, 11, C.tenue); c.nombreBanda:SetPoint("TOPLEFT", c.lider, "BOTTOMLEFT", 0, -2); c.nombreBanda:SetPoint("RIGHT", -12, 0)

	Seccion(c, "¿ENCAJO?", -68)
	c.encaje = Pill(c, 90); c.encaje:SetPoint("TOPLEFT", 12, -82)
	c.motivos = K.Texto(c, 11, C.texto); c.motivos:SetPoint("TOPLEFT", c.encaje, "TOPRIGHT", 8, 2); c.motivos:SetPoint("RIGHT", -12, 0)
	c.motivos:SetJustifyV("TOP")

	Seccion(c, "FALTAN", -120)
	c.roles = Roles(c); c.roles:SetPoint("TOPLEFT", 12, -134)
	c.todos = K.Texto(c, 11, C.tenue); c.todos:SetPoint("LEFT", c.roles, "RIGHT", 4, 0)

	c.datos = K.Texto(c, 12, C.texto); c.datos:SetPoint("TOPLEFT", 12, -162); c.datos:SetPoint("RIGHT", -12, 0); c.datos:SetJustifyV("TOP")
	c.datos:SetSpacing(3)

	-- objetos reservados o nombrados
	c.obj = {}
	for i = 1, 7 do
		local b = CreateFrame("Button", nil, c); b:SetSize(28, 28)
		K.Fondo(b, C.panel2, 1, C.borde2)
		b.i = b:CreateTexture(nil, "ARTWORK"); b.i:SetPoint("TOPLEFT", 2, -2); b.i:SetPoint("BOTTOMRIGHT", -2, 2)
		b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:SetHyperlink(self.link); GameTooltip:Show() end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:SetScript("OnClick", function(self) if IsModifiedClick() then HandleModifiedItemClick(self.link) end end)
		c.obj[i] = b
	end

	c.msgCab = Seccion(c, "MENSAJE", -284)
	c.msg = K.Texto(c, 12, C.tenue); c.msg:SetPoint("TOPLEFT", c.msgCab, "BOTTOMLEFT", 0, -4); c.msg:SetPoint("RIGHT", -12, 0)
	c.msg:SetJustifyV("TOP"); c.msg:SetHeight(42); c.msg:SetNonSpaceWrap(true)

	c.hiloCab = Seccion(c, "CONVERSACIÓN", -344)
	c.hilo = K.Texto(c, 11, C.texto); c.hilo:SetPoint("TOPLEFT", c.hiloCab, "BOTTOMLEFT", 0, -4); c.hilo:SetPoint("RIGHT", -12, 0)
	c.hilo:SetJustifyV("TOP"); c.hilo:SetHeight(46)

	-- solicitud
	c.solCab = Seccion(c, "TU SOLICITUD (puedes cambiarla)", -408)
	c.sol = K.Edit(c, DET - 24, 26, "")
	c.sol:SetPoint("TOPLEFT", 12, -422)
	c.enviar = K.Boton(c, "Enviar solicitud", 140, 28, "primario", function()
		local a = sel and B.Anuncios.anuncios[sel]
		if a then B.Anuncios:Solicitar(a, c.sol:GetText()); c.sol:ClearFocus() end
	end)
	c.enviar:SetPoint("BOTTOMLEFT", 12, 10)
	c.tell = K.Boton(c, "Susurrar", 76, 28, "suave", function() if sel then ChatFrame_SendTell(sel) end end)
	c.tell:SetPoint("LEFT", c.enviar, "RIGHT", 6, 0)
	c.mas = K.Boton(c, "...", 30, 28, "suave", function(self)
		local a = sel and B.Anuncios.anuncios[sel]
		if not a then return end
		K.Menu(self, {
			{ texto = B.db.favoritos[a.nombre] and "Quitar de favoritos" or "Favorito", f = function() B.db.favoritos[a.nombre] = not B.db.favoritos[a.nombre] or nil end },
			{ texto = "Ignorar a " .. a.nombre, f = function() B.db.ignorados[a.nombre] = true; B.Anuncios:Quitar(a.nombre); sel = nil end },
			{ texto = "Quitar de la lista", f = function() B.Anuncios:Quitar(a.nombre); sel = nil end },
			{ texto = "Restablecer el texto", f = function() c.sol:SetText(B.Perfil:Solicitud(a)); c.solDe = a.nombre end },
		}, function(it) it.f(); B:Avisar("cambios") end)
	end)
	c.mas:SetPoint("LEFT", c.tell, "RIGHT", 6, 0)
	c.aceptar = K.Boton(c, "Aceptar", 64, 28, "primario", function() AcceptGroup(); StaticPopup_Hide("PARTY_INVITE") end)
	c.aceptar:SetPoint("LEFT", c.mas, "RIGHT", 6, 0)
	return d
end

local function PintarDetalle(d, a)
	local c = d.c
	if not a then
		c:Hide(); d.vacio:Show()
		d.vacio:SetText(next(B.Anuncios.anuncios) and "Elige una banda para ver sus detalles y apuntarte."
			or "Todavía no hay anuncios.\n\nLas bandas aparecen solas cuando alguien las anuncia en cualquier canal del chat (también Comercio, Buscar grupo, gritos y los canales del servidor).\n\nDeja el juego abierto un rato.")
		return
	end
	d.vacio:Hide(); c:Show()
	local e = a.encaje or B.Perfil:Encaje(a)
	local niv = K.NIVEL[e.nivel]
	local bd = B.POR_CLAVE[a.banda]
	c.ico:SetTexture(B.IconoBanda(a.banda))
	c.marco:SetBackdropBorderColor(niv[1][1], niv[1][2], niv[1][3], 1)
	c.titulo:SetText(B.Titulo(a) .. (a.verificado and "  |TInterface\\RAIDFRAME\\ReadyCheck-Ready:14|t" or ""))
	c.lider:SetText(B.ColorClase(a.clase) .. a.nombre .. "|r" .. (a.clase and ("  |cff8c96a6" .. B.NombreClase(a.clase) .. "|r") or ""))
	c.nombreBanda:SetText((bd and bd.nombre or a.banda) .. (a.verificado and "  ·  |cff47d69eRed Wargames|r" or ""))
	c.encaje:Poner(niv[2], niv[1])
	c.motivos:SetText(table.concat(e.motivos, "\n"))
	c.roles:Poner(a)
	c.todos:SetText(a.todos and "De todo" or "")
	local _, _, migs = B.Perfil:Datos()
	local l = {}
	if a.gs then l[#l + 1] = ("|cff8c96a6GS mínimo:|r %s   |cff8c96a6tuyo:|r %s"):format(B.GS(a.gs), migs and B.GS(migs) or "?") end
	local id = B.Perfil:ID(a)
	l[#l + 1] = "|cff8c96a6Progreso:|r " .. (a.id or "no lo dice") .. (id and ("   |cfff9a838(tienes ID " .. id.id .. ")|r") or "")
	if #a.botin > 0 then l[#l + 1] = "|cff8c96a6Botín:|r " .. table.concat(a.botin, ", ") end
	if a.hora then l[#l + 1] = "|cff8c96a6Hora:|r " .. a.hora end
	if a.red and a.red.miembros then l[#l + 1] = ("|cff8c96a6En el grupo:|r %d de %d"):format(a.red.miembros, a.red.max or 0) end
	l[#l + 1] = ("|cff8c96a6Visto:|r hace %s · %d aviso%s · desde hace %s"):format(B.Hace(a.ultimo), a.veces, a.veces == 1 and "" or "s", B.Hace(a.primero))
	c.datos:SetText(table.concat(l, "\n"))
	-- objetos
	local links = #a.reservas > 0 and a.reservas or a.objetos
	for i, b in ipairs(c.obj) do
		local link = links[i]
		if link then
			b.link = link
			b.i:SetTexture(select(10, GetItemInfo(link)) or "Interface\\Icons\\INV_Misc_QuestionMark")
			b:ClearAllPoints(); b:SetPoint("TOPLEFT", 12 + (i - 1) * 32, -250); b:Show()
		else b:Hide() end
	end
	c.msg:SetText(a.texto or "")
	local h = {}
	for i = math.max(1, #a.hilo - 3), #a.hilo do
		local x = a.hilo[i]
		h[#h + 1] = (x.yo and "|cff8c96a6Tú:|r " or (B.ColorClase(a.clase) .. a.nombre .. ":|r ")) .. x.texto
	end
	c.hilo:SetText(#h > 0 and table.concat(h, "\n") or "|cff5c6675Aún no has hablado con " .. a.nombre .. ".|r")
	if c.solDe ~= a.nombre and not c.sol:HasFocus() then
		c.sol:SetText(B.Perfil:Solicitud(a)); c.sol:SetCursorPosition(0); c.solDe = a.nombre
	end
	c.enviar.t:SetText(a.solicitado and "Volver a enviar" or "Enviar solicitud")
	if a.invitado and time() - a.invitado < 60 then c.aceptar:Show() else c.aceptar:Hide() end
end

-------------------------------------------------------------------------------
-- Página
-------------------------------------------------------------------------------
local ORDENES = { { valor = "encaje", texto = "Orden: encaje" }, { valor = "reciente", texto = "Orden: lo último" },
	{ valor = "gs", texto = "Orden: GS pedido" }, { valor = "banda", texto = "Orden: banda" } }

UI:Pagina({
	key = "bandas", titulo = "Bandas", icono = "Interface\\Icons\\Achievement_Dungeon_Icecrown_Frostmourne", orden = 1,
	cuenta = function() local _, si = B.Anuncios:Cuenta(); return si end,
	subtitulo = function()
		local n, si = B.Anuncios:Cuenta()
		return ("%d banda%s anunciada%s ahora  ·  encajas en %d"):format(n, n == 1 and "" or "s", n == 1 and "" or "s", si)
	end,
	crear = function(p)
		local f = B.db.filtros
		p.buscar = K.Edit(p, 196, 26, "Buscar líder, banda o texto...")
		p.buscar:SetPoint("TOPLEFT", 0, 0)
		p.buscar:SetText(f.texto or "")
		p.buscar.alCambiar = function(self) f.texto = self:GetText(); UI:Refrescar() end
		p.orden = K.Selector(p, 140, ORDENES, function() return f.orden end, function(v) f.orden = v; UI:Refrescar() end)
		p.orden:SetPoint("LEFT", p.buscar, "RIGHT", 8, 0)
		p.enc = K.Interruptor(p, "Solo donde encajo", function() return f.soloEncajo end, function(v) f.soloEncajo = v; UI:Refrescar() end, 150)
		p.enc:SetPoint("LEFT", p.orden, "RIGHT", 14, 0)
		p.oid = K.Interruptor(p, "Ocultar si tengo ID", function() return f.ocultarID end, function(v) f.ocultarID = v; UI:Refrescar() end, 150)
		p.oid:SetPoint("LEFT", p.enc, "RIGHT", 6, 0)
		-- fichas de banda, tamaño y dificultad
		p.chips = {}
		local x = 0
		local function chip(txt, w, fn, marcado)
			local c = K.Chip(p, txt, w, function() fn(); UI:Refrescar() end)
			c:SetPoint("TOPLEFT", x, -34); x = x + w + 4
			c.marcado = marcado
			p.chips[#p.chips + 1] = c
			return c
		end
		chip("Todas", 50, function() wipe(f.bandas) end, function() return not next(f.bandas) end)
		for _, k in ipairs(B.ATAJOS) do
			chip(B.POR_CLAVE[k].corto:sub(1, 8), k == "VOA" and 62 or 46, function() f.bandas[k] = not f.bandas[k] or nil end, function() return f.bandas[k] end)
		end
		chip("Otras", 46, function() f.bandas.OTRAS = not f.bandas.OTRAS or nil end, function() return f.bandas.OTRAS end)
		x = x + 10
		for _, t in ipairs({ 10, 25 }) do chip(tostring(t), 32, function() f.tam = (f.tam == t) and 0 or t end, function() return f.tam == t end) end
		x = x + 6
		chip("Normal", 52, function() f.dif = (f.dif == "N") and "" or "N" end, function() return f.dif == "N" end)
		chip("Heroico", 56, function() f.dif = (f.dif == "H") and "" or "H" end, function() return f.dif == "H" end)

		p.listaN = K.Lista(p, ALTO_FILA, CrearFila, PintarFila)
		p.listaC = K.Lista(p, ALTO_COMPACTA, CrearFilaC, PintarFilaC)
		for _, l in ipairs({ p.listaN, p.listaC }) do l:SetPoint("TOPLEFT", 0, -66); l:SetPoint("BOTTOMRIGHT", -(DET + 10), 0) end
		-- vista amplia o compacta
		p.vista = K.Boton(p, "", 92, 24, "suave", function() B.db.compacta = not B.db.compacta; UI:Refrescar() end)
		p.vista:SetPoint("TOPRIGHT", 0, -1)
			K.Ayuda(p.vista, { "Vista de la lista", "Amplia: tarjetas con todos los datos.", "Compacta: una línea por banda; pasa el ratón para ver el mensaje." })
		p.vacia = K.Texto(p, 13, C.tenue, K.FB, "CENTER"); p.vacia:SetPoint("CENTER", p.listaN, "CENTER")
		p.det = CrearDetalle(p)
	end,
	mostrar = function(p)
		for _, c in ipairs(p.chips) do c:Marcar(c.marcado() and true or false) end
		local lista = B.Anuncios:Lista()
		p.lista = B.db.compacta and p.listaC or p.listaN
		local otra = B.db.compacta and p.listaN or p.listaC
		otra:Hide(); p.lista:Show()
		p.vista.t:SetText(B.db.compacta and "Vista amplia" or "Vista compacta")
		p.lista:Datos(lista)
		local total = B.Anuncios:Cuenta()
		p.vacia:SetText((#lista == 0 and total > 0) and "Nada coincide con los filtros." or "")
		if sel and not B.Anuncios.anuncios[sel] then sel = nil end
		if not sel and lista[1] then sel = lista[1].nombre; p.lista:Pintar() end
		PintarDetalle(p.det, sel and B.Anuncios.anuncios[sel])
	end,
})

-- Desde fuera (cartel, minimapa): abrir con una banda elegida
function UI:Elegir(nombre)
	sel = nombre
	self:Abrir("bandas")
end
