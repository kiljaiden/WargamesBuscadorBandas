--[[ Wargames Buscador de Bandas - núcleo
     Lee los anuncios de banda del chat (como RaidBrowser, con lector propio en español e inglés), dice si encajas,
     avisa, sigue tus solicitudes y publica tu banda en la Red Wargames.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local ADDON, ns = ...
local B = { version = GetAddOnMetadata(ADDON, "Version") or "1.0.0" }
ns.B = B
WargamesBuscador = B

B.DEFAULTS = {
	compacta = false,        -- lista de bandas en una línea por banda
	caduca = 180,            -- segundos sin repetir el anuncio hasta quitarlo
	verJugadores = true,     -- apuntar también a los que buscan banda (LFG)
	ocultarChat = false,     -- quitar del chat los anuncios que ya recoge el buscador
	red = true,              -- Red Wargames (canal oculto)
	alertas = { activo = true, sonido = true, soloEncajo = true, reglas = {} },
	plantilla = "¡Hola! {rol} {spec} con {gs} GS para {banda}. {logro}",
	filtros = { bandas = {}, tam = 0, dif = "", soloEncajo = false, ocultarID = false, texto = "", orden = "encaje" },
	ignorados = {}, favoritos = {},
	historial = {},          -- [hora absoluta] = { [banda] = n }
	minimapa = { angulo = 205, oculto = false },
	ventana = {},
	letra = { font = "", letra = 1, escala = 1 },
}
B.PJ_DEFAULTS = {
	rol = "",                -- "" = según la especialización
	perfiles = {},           -- [1|2] = { spec, rol, gs }
	perfil = 0,              -- 0 = el actual
	mia = { banda = "ICC", tam = 25, dif = "N", tipo = "", faltan = { tank = 0, heal = 0, dps = 0 }, gs = 0, botin = "", nota = "",
	        canal = "", publicada = false, botinL = {}, hora = "" },
}

local function Merge(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" then
			if type(dst[k]) ~= "table" then dst[k] = {} end
			Merge(dst[k], v)
		elseif dst[k] == nil then dst[k] = v end
	end
	return dst
end

-------------------------------------------------------------------------------
-- Eventos y temporizadores
-------------------------------------------------------------------------------
local frame = CreateFrame("Frame")
local handlers = {}
function B:On(ev, fn)
	if not handlers[ev] then handlers[ev] = {}; frame:RegisterEvent(ev) end
	table.insert(handlers[ev], fn)
end
frame:SetScript("OnEvent", function(_, ev, ...)
	for _, fn in ipairs(handlers[ev]) do
		local ok, err = pcall(fn, ...)
		if not ok then geterrorhandler()(err) end
	end
end)

local timers = {}
function B:After(sec, fn)
	local t = { at = GetTime() + sec, fn = fn }
	timers[#timers + 1] = t
	function t:Cancel() self.dead = true end
	return t
end
function B:Every(sec, fn)
	local t = { at = GetTime() + sec, every = sec, fn = fn }
	timers[#timers + 1] = t
	function t:Cancel() self.dead = true end
	return t
end
frame:SetScript("OnUpdate", function()
	local now = GetTime()
	for i = #timers, 1, -1 do
		local t = timers[i]
		if t.dead then table.remove(timers, i)
		elseif now >= t.at then
			if t.every then t.at = now + t.every else table.remove(timers, i) end
			local ok, err = pcall(t.fn)
			if not ok then geterrorhandler()(err) end
		end
	end
end)

-- Avisos internos entre módulos (la ventana escucha "cambios")
local oyentes = {}
function B:Escuchar(nombre, fn) oyentes[nombre] = oyentes[nombre] or {}; table.insert(oyentes[nombre], fn) end
function B:Avisar(nombre, ...)
	for _, fn in ipairs(oyentes[nombre] or {}) do
		local ok, err = pcall(fn, ...)
		if not ok then geterrorhandler()(err) end
	end
end

-------------------------------------------------------------------------------
-- Utilidades
-------------------------------------------------------------------------------
B.ACENTO = "|cfff2b33d"
function B:Print(msg) DEFAULT_CHAT_FRAME:AddMessage(B.ACENTO .. "Buscador de Bandas:|r " .. tostring(msg)) end

function B.Hace(ts)
	local s = time() - (ts or time())
	if s < 60 then return s .. " s" end
	if s < 3600 then return math.floor(s / 60) .. " min" end
	return math.floor(s / 3600) .. " h"
end

-- "5.8k" a partir de 5800
function B.GS(n)
	if not n or n <= 0 then return "" end
	if n >= 1000 then return (("%.1fk"):format(n / 1000)):gsub("%.0k", "k") end
	return tostring(n)
end

local CLASS_ES = {}
function B.ColorClase(cls)
	local c = cls and RAID_CLASS_COLORS[cls]
	if not c then return "|cffd9d9d9" end
	return ("|cff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255)
end
function B.NombreClase(cls)
	if not cls then return "" end
	if not next(CLASS_ES) then
		for k, v in pairs(LOCALIZED_CLASS_NAMES_MALE or {}) do CLASS_ES[k] = v end
	end
	return CLASS_ES[cls] or cls
end

-- Sin tildes ni mayúsculas (para comparar nombres de instancias y textos)
local TILDES = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n",
                 ["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ü"] = "u", ["Ñ"] = "n" }
function B.Plano(s)
	s = (s or ""):gsub("[\195][\128-\191]", function(c) return TILDES[c] or c end)
	return s:lower()
end

-------------------------------------------------------------------------------
-- Carga
-------------------------------------------------------------------------------
local alCargar, alEntrar = {}, {}
function B:AlCargar(fn) alCargar[#alCargar + 1] = fn end
function B:AlEntrar(fn) alEntrar[#alEntrar + 1] = fn end

B:On("ADDON_LOADED", function(name)
	if name ~= ADDON then return end
	WargamesBuscadorDB = Merge(WargamesBuscadorDB or {}, B.DEFAULTS)
	WargamesBuscadorPJ = Merge(WargamesBuscadorPJ or {}, B.PJ_DEFAULTS)
	B.db, B.pj = WargamesBuscadorDB, WargamesBuscadorPJ
	if ns.Letra then ns.Letra.hayBarras = true; ns.Letra:Init(function() return B.db.letra end) end
	for _, fn in ipairs(alCargar) do fn() end
end)
B:On("PLAYER_LOGIN", function()
	B.player = UnitName("player")
	for _, fn in ipairs(alEntrar) do fn() end
	B:Print("cargado. Escribe |cffffffff/bb|r" .. (IsAddOnLoaded("RaidBrowser") and "" or " o |cffffffff/rb|r") .. " para abrirlo. Creado por Don Arequipa - Líder de la Comunidad Wargames.")
end)

SLASH_WARGAMESBUSCADOR1, SLASH_WARGAMESBUSCADOR2, SLASH_WARGAMESBUSCADOR3, SLASH_WARGAMESBUSCADOR4 = "/bb", "/buscador", "/bandas", "/wbb"
-- /rb también abre el buscador, salvo que RaidBrowser esté activo (es su orden y no se la quitamos)
local function TomarRB()
	if IsAddOnLoaded("RaidBrowser") then return end
	SLASH_WARGAMESBUSCADOR5 = "/rb"
end
B:AlCargar(TomarRB)
SlashCmdList.WARGAMESBUSCADOR = function(msg)
	msg = B.Plano(msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if msg == "" then B.UI:Toggle()
	elseif msg == "jugadores" then B.UI:Abrir("jugadores")
	elseif msg == "mia" or msg == "mi banda" then B.UI:Abrir("mia")
	elseif msg == "alertas" then B.UI:Abrir("alertas")
	elseif msg == "stats" or msg == "estadisticas" then B.UI:Abrir("estadisticas")
	elseif msg == "ajustes" or msg == "opciones" then B.UI:Abrir("ajustes")
	elseif msg:match("^prueba") then
		local texto = msg:match("^prueba%s+(.+)$") or "LFM ICC 25 HC need 2 heal 1 tank 5.8k gs w/ me"
		local r = B.Lector:Leer(texto)
		if not r then B:Print("no es un anuncio: " .. texto) return end
		B:Print(("%s %s · %s · tanques %s, sanadores %s, dps %s · GS %s · %s"):format(r.banda, r.tam or "?", r.dif or "?",
			tostring(r.roles.tank), tostring(r.roles.heal), tostring(r.roles.dps), B.GS(r.gs), r.lfg and "busca banda" or "busca gente"))
	else
		B:Print("órdenes: /bb (abrir), /bb jugadores, /bb mia, /bb alertas, /bb estadisticas, /bb ajustes, /bb prueba <texto>")
	end
end
