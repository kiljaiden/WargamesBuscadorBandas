--[[ Ventana principal: barra lateral con las secciones, tarjeta de tu perfil y cabecera. ]]
local _, ns = ...
local B = ns.B
local K = B.K
local C = K.C
local UI = { paginas = {}, orden = {} }
B.UI = UI

local ANCHO, ALTO, LADO = 980, 640, 186

function UI:Pagina(def)
	self.paginas[def.key] = def
	table.insert(self.orden, def)
	table.sort(self.orden, function(a, b) return (a.orden or 99) < (b.orden or 99) end)
end

local F
local function Crear()
	F = CreateFrame("Frame", "WargamesBuscadorVentana", UIParent)
	F:SetSize(ANCHO, ALTO)
	F:SetFrameStrata("HIGH")
	F:SetToplevel(true)
	F:SetClampedToScreen(true)
	K.Fondo(F, C.fondo, 0.97, C.borde2)
	F:EnableMouse(true); F:SetMovable(true)
	F:RegisterForDrag("LeftButton")
	F:SetScript("OnDragStart", function(self) self:StartMoving() end)
	F:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, rp, x, y = self:GetPoint()
		B.db.ventana = { p, rp, x, y }
	end)
	local v = B.db.ventana
	if v and v[1] then F:SetPoint(v[1], UIParent, v[2], v[3], v[4]) else F:SetPoint("CENTER") end
	tinsert(UISpecialFrames, "WargamesBuscadorVentana")

	-- barra lateral
	local lado = CreateFrame("Frame", nil, F)
	lado:SetPoint("TOPLEFT", 1, -1); lado:SetPoint("BOTTOMLEFT", 1, 1); lado:SetWidth(LADO)
	K.Fondo(lado, C.panel, 1, C.borde)
	local linea = K.Tex(lado, "OVERLAY", C.oro, 0.9); linea:SetHeight(2); linea:SetPoint("TOPLEFT"); linea:SetPoint("TOPRIGHT")
	-- logo: catalejo en un anillo dorado
	local anillo = CreateFrame("Frame", nil, lado); anillo:SetSize(46, 46); anillo:SetPoint("TOPLEFT", 14, -14)
	K.Fondo(anillo, C.panel2, 1, C.oro)
	local logo = anillo:CreateTexture(nil, "ARTWORK"); logo:SetPoint("TOPLEFT", 3, -3); logo:SetPoint("BOTTOMRIGHT", -3, 3)
	logo:SetTexture("Interface\\AddOns\\WargamesBuscadorBandas\\Media\\Emblema"); logo:SetTexCoord(0, 1, 0, 1)
	local t1 = K.Texto(lado, 11, C.oro, K.FT); t1:SetPoint("TOPLEFT", anillo, "TOPRIGHT", 10, -4); t1:SetText("WARGAMES")
	local t2 = K.Texto(lado, 15, C.texto, K.FT); t2:SetPoint("TOPLEFT", t1, "BOTTOMLEFT", 0, -3); t2:SetText("Buscador")
	local t3 = K.Texto(lado, 11, C.tenue, K.FB); t3:SetPoint("TOPLEFT", t2, "BOTTOMLEFT", 0, -1); t3:SetText("de Bandas  " .. B.version)

	-- secciones
	F.nav = {}
	for i, def in ipairs(UI.orden) do
		local b = CreateFrame("Button", nil, lado)
		b:SetSize(LADO - 16, 32); b:SetPoint("TOPLEFT", 8, -78 - (i - 1) * 35)
		b.fondo = K.Tex(b, "BACKGROUND", C.hover); b.fondo:SetAllPoints(); b.fondo:Hide()
		b.marca = K.Tex(b, "OVERLAY", C.oro); b.marca:SetWidth(3); b.marca:SetPoint("TOPLEFT"); b.marca:SetPoint("BOTTOMLEFT"); b.marca:Hide()
		b.ico = b:CreateTexture(nil, "ARTWORK"); b.ico:SetSize(20, 20); b.ico:SetPoint("LEFT", 12, 0)
		b.ico:SetTexture(def.icono); b.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		b.t = K.Texto(b, 13, C.texto, K.FT); b.t:SetPoint("LEFT", b.ico, "RIGHT", 10, 0); b.t:SetText(def.titulo)
		b.n = K.Texto(b, 11, C.oro, K.FB, "RIGHT"); b.n:SetPoint("RIGHT", -10, 0)
		b:SetScript("OnEnter", function(self) if UI.actual ~= def.key then self.fondo:Show() end end)
		b:SetScript("OnLeave", function(self) if UI.actual ~= def.key then self.fondo:Hide() end end)
		b:SetScript("OnClick", function() PlaySound("igMainMenuOptionCheckBoxOn"); UI:Abrir(def.key) end)
		b.def = def
		F.nav[def.key] = b
	end

	-- tarjeta del perfil
	local pf = CreateFrame("Frame", nil, lado)
	pf:SetPoint("BOTTOMLEFT", 8, 8); pf:SetPoint("BOTTOMRIGHT", -8, 8); pf:SetHeight(128)
	K.Fondo(pf, C.panel2, 1, C.borde)
	pf.cab = K.Texto(pf, 10, C.tenue, K.FT); pf.cab:SetPoint("TOPLEFT", 10, -8); pf.cab:SetText("ME APUNTO COMO")
	pf.nombre = K.Texto(pf, 13, C.texto, K.FT); pf.nombre:SetPoint("TOPLEFT", 10, -24)
	pf.spec = K.Texto(pf, 12, C.tenue); pf.spec:SetPoint("TOPLEFT", pf.nombre, "BOTTOMLEFT", 0, -3)
	pf.roles = {}
	for i, r in ipairs({ "tank", "heal", "dps" }) do
		local b = CreateFrame("Button", nil, pf); b:SetSize(28, 28); b:SetPoint("TOPLEFT", 10 + (i - 1) * 32, -62)
		K.Fondo(b, C.panel, 1, C.borde)
		b.i = K.Rol(b, 22); b.i:SetPoint("CENTER"); b.i:Rol(r)
		b:SetScript("OnClick", function()
			B.pj.rol = (B.pj.rol == r) and "" or r
			B.pj.perfil = 0
			B:Avisar("cambios")
		end)
		K.Ayuda(b, { B.ROLES[r], "Clic: apuntarte como " .. B.ROLES[r]:lower() .. ". Otro clic: volver al de tu especialización." })
		b.rol = r
		pf.roles[i] = b
	end
	pf.gs = K.Texto(pf, 16, C.oro, K.FT, "RIGHT"); pf.gs:SetPoint("TOPRIGHT", -10, -66)
	pf.gsl = K.Texto(pf, 9, C.tenue, K.FT, "RIGHT"); pf.gsl:SetPoint("TOPRIGHT", pf.gs, "BOTTOMRIGHT", 0, -1); pf.gsl:SetText("GEARSCORE")
	pf.per = {}
	for i, d in ipairs({ { 0, "Actual" }, { 1, "Perfil 1" }, { 2, "Perfil 2" } }) do
		local c = K.Chip(pf, d[2], 50, function(_, btn)
			if d[1] > 0 and (btn == "RightButton" or not B.pj.perfiles[d[1]]) then B.Perfil:GuardarPerfil(d[1]) end
			B.pj.perfil = (d[1] > 0 and B.pj.perfiles[d[1]]) and d[1] or 0
			B:Avisar("cambios")
		end)
		c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		c:SetPoint("BOTTOMLEFT", 8 + (i - 1) * 54, 8)
		if d[1] > 0 then K.Ayuda(c, { d[2], "Clic: usar este perfil (especialización, papel y GS guardados).", "Clic derecho: guardar aquí tu especialización y GS de ahora." }) end
		c.n = d[1]
		pf.per[i] = c
	end
	F.perfil = pf

	-- cabecera de la página
	local cab = CreateFrame("Frame", nil, F)
	cab:SetPoint("TOPLEFT", lado, "TOPRIGHT", 0, 0); cab:SetPoint("TOPRIGHT", -1, -1); cab:SetHeight(52)
	F.titulo = K.Texto(cab, 18, C.texto, K.FT); F.titulo:SetPoint("TOPLEFT", 18, -10)
	F.sub = K.Texto(cab, 12, C.tenue); F.sub:SetPoint("TOPLEFT", F.titulo, "BOTTOMLEFT", 0, -3)
	local cerrar = K.Boton(cab, "X", 26, 24, "suave", function() F:Hide() end); cerrar:SetPoint("TOPRIGHT", -10, -12)
	if ns.Letra then
		local aa = ns.Letra:Button(cab, { fondo = C.panel2, acento = C.oro }, true, "Letra del buscador"); aa:SetPoint("RIGHT", cerrar, "LEFT", -6, 0)
	end
	local sep = K.Tex(cab, "OVERLAY", C.borde); sep:SetHeight(1); sep:SetPoint("BOTTOMLEFT", 0, 0); sep:SetPoint("BOTTOMRIGHT", 0, 0)

	-- zona de las páginas
	F.zona = CreateFrame("Frame", nil, F)
	F.zona:SetPoint("TOPLEFT", cab, "BOTTOMLEFT", 14, -10); F.zona:SetPoint("BOTTOMRIGHT", -12, 12)
	F.marcos = {}

	if ns.Letra then ns.Letra:Add("WargamesBuscadorVentana", { escala = true }) end
	F:SetScript("OnShow", function() UI:Refrescar() end)
	F:Hide()
end

function UI:PintarPerfil()
	if not F then return end
	local pf = F.perfil
	local spec, rol, gs = B.Perfil:Datos()
	local cls = B.Perfil:Clase()
	pf.nombre:SetText(B.ColorClase(cls) .. (B.player or UnitName("player")) .. "|r")
	pf.spec:SetText((spec or "Sin talentos") .. " · " .. B.NombreClase(cls))
	for _, b in ipairs(pf.roles) do
		local on = b.rol == rol
		b.i:SetDesaturated(not on); b.i:SetAlpha(on and 1 or 0.45)
		local c = on and C.oro or C.borde
		b:SetBackdropBorderColor(c[1], c[2], c[3], 1)
	end
	pf.gs:SetText(gs and B.GS(gs) or "?")
	for _, c in ipairs(pf.per) do
		c:Marcar(B.pj.perfil == c.n)
		if c.n > 0 then c:SetAlpha(B.pj.perfiles[c.n] and 1 or 0.55) end
	end
end

function UI:Abrir(key)
	if not F then Crear() end
	key = key or self.actual or "bandas"
	local def = self.paginas[key]
	if not def then return end
	self.actual = key
	for k, m in pairs(F.marcos) do if k ~= key then m:Hide() end end
	local m = F.marcos[key]
	if not m then
		m = CreateFrame("Frame", nil, F.zona); m:SetAllPoints()
		F.marcos[key] = m
		def.crear(m)
	end
	m:Show()
	for k, b in pairs(F.nav) do
		local on = k == key
		if on then b.fondo:Show(); b.marca:Show(); b.t:SetTextColor(C.oro[1], C.oro[2], C.oro[3])
		else b.fondo:Hide(); b.marca:Hide(); b.t:SetTextColor(C.texto[1], C.texto[2], C.texto[3]) end
	end
	F.titulo:SetText(def.titulo)
	F.sub:SetText(def.sub or "")
	F:Show(); F:Raise()
	self:Refrescar()
end

function UI:Toggle()
	if F and F:IsShown() then F:Hide() else self:Abrir() end
end

function UI:Visible() return F and F:IsShown() end

function UI:Refrescar()
	if not F or not F:IsShown() then return end
	self:PintarPerfil()
	for k, b in pairs(F.nav) do
		local n = b.def.cuenta and b.def.cuenta()
		b.n:SetText(n and n > 0 and tostring(n) or "")
	end
	local def = self.paginas[self.actual]
	if def and def.mostrar and F.marcos[self.actual] then def.mostrar(F.marcos[self.actual]) end
	if def and def.subtitulo then F.sub:SetText(def.subtitulo()) end
end

-- Repintar sin agobiar: como mucho dos veces por segundo
local pendiente
B:Escuchar("cambios", function()
	if pendiente or not UI:Visible() then return end
	pendiente = true
	B:After(0.5, function() pendiente = nil; UI:Refrescar() end)
end)
-- Las edades («hace 2 min») y la barra de frescura avanzan solas
B:AlEntrar(function() B:Every(5, function() if UI:Visible() then UI:Refrescar() end end) end)
