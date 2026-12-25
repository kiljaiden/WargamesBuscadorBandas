--[[ Perfil: quién eres para el buscador (clase, especialización, papel, GearScore, ID de banda) y si encajas en un anuncio.
     Ideas de RaidBrowser: perfiles principal y secundario (especialización + GS) para la solicitud, ID usada por banda,
     enlazar el mejor logro de la banda.
     Nuevo: papel elegible a mano, GearScore de Wargames Suite (o GearScoreLite), «¿Encajo?» con sus motivos y
     plantilla de solicitud con {rol} {spec} {gs} {banda} {logro} {clase}. ]]
local _, ns = ...
local B = ns.B
local P = { ids = {} }
B.Perfil = P

function P:Clase() return select(2, UnitClass("player")) end

-- Pestaña de talentos con más puntos del grupo activo
function P:SpecActual()
	local cls = self:Clase()
	local grupo = GetActiveTalentGroup and GetActiveTalentGroup() or 1
	local best, pts = 1, -1
	for i = 1, (GetNumTalentTabs and GetNumTalentTabs() or 3) do
		local _, _, p = GetTalentTabInfo(i, false, false, grupo)
		if (p or 0) > pts then best, pts = i, p or 0 end
	end
	local s = B.SPECS[cls] and B.SPECS[cls][best]
	if pts <= 0 or not s then return nil, nil end
	return s[1], s[2]
end

function P:GSActual()
	local W = WGS
	if W and W.GearScore then
		if W.GearScore.mio and W.GearScore.mio.gs then return math.floor(W.GearScore.mio.gs) end
		local g = W.GearScore.Get and W.GearScore.Get(UnitName("player"))
		if g and g.gs then return math.floor(g.gs) end
	end
	if GearScore_GetScore then
		local ok, gs = pcall(GearScore_GetScore, UnitName("player"), "player")
		if ok and tonumber(gs) then return math.floor(gs) end
	end
	if GS_Data and GS_Data[GetRealmName()] and GS_Data[GetRealmName()].Players then
		local p = GS_Data[GetRealmName()].Players[UnitName("player")]
		if p and p.GearScore then return p.GearScore end
	end
	return nil
end

-- Lo que se usa para encajar y para la solicitud: el perfil elegido o el actual
function P:Datos()
	local pj = B.pj
	local per = pj.perfil ~= 0 and pj.perfiles[pj.perfil]
	if per then return per.spec, per.rol, per.gs end
	local spec, rol = self:SpecActual()
	if pj.rol ~= "" then rol = pj.rol end
	return spec, rol or "dps", self:GSActual()
end

function P:GuardarPerfil(n)
	local spec, rol = self:SpecActual()
	if B.pj.rol ~= "" then rol = B.pj.rol end
	B.pj.perfiles[n] = { spec = spec or "?", rol = rol or "dps", gs = self:GSActual() }
	B:Print(("perfil %d guardado: %s, %s, %s GS."):format(n, spec or "?", B.ROLES[rol or "dps"], B.GS(B.pj.perfiles[n].gs) ~= "" and B.GS(B.pj.perfiles[n].gs) or "sin"))
	B:Avisar("cambios")
end

-------------------------------------------------------------------------------
-- ID de banda
-------------------------------------------------------------------------------
function P:LeerIDs()
	wipe(self.ids)
	for i = 1, (GetNumSavedInstances() or 0) do
		local nombre, id, reset, dif, bloqueada, _, _, esBanda, maxJ = GetSavedInstanceInfo(i)
		if nombre and bloqueada and (esBanda == nil or esBanda) and (reset or 0) > 0 then
			local tam = maxJ
			if not tam or tam == 0 then tam = (dif == 2 or dif == 4) and 25 or 10 end
			self.ids[#self.ids + 1] = { plano = B.Plano(nombre), nombre = nombre, id = id, tam = tam, heroico = (dif == 3 or dif == 4), reset = reset, visto = time() }
		end
	end
end

-- ¿Tienes ID de la banda de un anuncio? Devuelve la entrada o nil
function P:ID(a)
	local bd = B.POR_CLAVE[a.banda]
	if not bd then return nil end
	for _, x in ipairs(self.ids) do
		for _, n in ipairs(bd.inst) do
			local n2 = B.Plano(n)
			if x.plano == n2 or x.plano:find(n2, 1, true) or n2:find(x.plano, 1, true) then
				if not a.tam or x.tam == a.tam then return x end
			end
		end
	end
end

-------------------------------------------------------------------------------
-- ¿Encajo?
-------------------------------------------------------------------------------
-- nivel: "si" | "casi" | "no"; motivos: textos; puntos: para ordenar
function P:Encaje(a)
	local _, rol, gs = self:Datos()
	local cls = self:Clase()
	local motivos, nivel = {}, "si"
	local function baja(n, txt)
		motivos[#motivos + 1] = txt
		if n == "no" or (n == "casi" and nivel == "si") then nivel = n end
	end
	local bd = B.POR_CLAVE[a.banda]
	if bd and bd.exp == "WotLK" and UnitLevel("player") < 80 then baja("no", "Necesitas nivel 80") end
	if not a.todos and not a.roles[rol] then
		baja("no", "No piden " .. (B.ROLES[rol] or rol):lower())
	elseif next(a.clases or {}) and not a.clases[cls] and not a.todos then
		baja("casi", "Nombran otras clases")
	end
	if a.gs then
		if not gs then baja("casi", "No se sabe tu GS")
		elseif gs < a.gs - 300 then baja("no", ("Te faltan %d de GS"):format(a.gs - gs))
		elseif gs < a.gs then baja("casi", ("Te faltan %d de GS"):format(a.gs - gs)) end
	end
	local id = self:ID(a)
	if id then baja("casi", "Tienes ID de esta banda (solo vale si es la misma)") end
	if a.red and a.red.max and a.red.miembros and a.red.miembros >= a.red.max then baja("no", "La banda está llena") end
	if #motivos == 0 then motivos[1] = "Piden tu papel" .. (a.gs and gs and " y tu GS llega" or "") end
	local puntos = (nivel == "si" and 300 or nivel == "casi" and 200 or 100) - math.min(99, math.floor((time() - (a.ultimo or time())) / 10))
	return { nivel = nivel, motivos = motivos, puntos = puntos, conID = id ~= nil, rol = rol }
end

-------------------------------------------------------------------------------
-- Solicitud
-------------------------------------------------------------------------------
function P:Logro(banda)
	local bd = B.POR_CLAVE[banda]
	if not bd then return nil end
	for _, id in ipairs(bd.logros or {}) do
		local ok, _, _, _, hecho = pcall(GetAchievementInfo, id)
		if ok and hecho then return GetAchievementLink(id) end
	end
end

function P:Solicitud(a)
	local spec, rol, gs = self:Datos()
	local cls = self:Clase()
	local logro = self:Logro(a.banda)
	local t = B.db.plantilla or B.DEFAULTS.plantilla
	local rep = {
		rol = B.ROLES[rol] or rol, spec = spec or "", gs = gs and B.GS(gs) or "?", banda = B.Titulo(a),
		logro = logro and ("Logro: " .. logro) or "", clase = B.NombreClase(cls), nivel = tostring(UnitLevel("player")),
	}
	t = t:gsub("{(%a+)}", function(k) return rep[k] or "" end)
	t = t:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+([%.,!])", "%1")
	return t
end
