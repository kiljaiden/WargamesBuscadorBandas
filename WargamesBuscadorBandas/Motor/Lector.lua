--[[ Lector: convierte un mensaje del chat en un anuncio (idea de RaidBrowser; lector propio en español e inglés)
     B.Lector:Leer(texto) -> nil o {
        banda, tam, dif ("N"|"H"|nil), tipo (""|"semanal"|"farm"|"logros"), otras = { claves de otras bandas nombradas },
        roles = { tank = n|true, heal = n|true, dps = n|true }, todos (pide de todo), clases = { CLASE = true },
        gs (mínimo pedido o, si busca banda, el suyo), id ("10/12", "solo LK", "ID nueva"), botin = { "GDKP", ... },
        reservas = { enlaces }, objetos = { enlaces }, logros = { ids }, hora ("21:30", "ahora"), lfg (busca banda, no gente) }
     Mejoras sobre RaidBrowser: cuenta cuántos de cada papel faltan, entiende «2t 3h», GS en todas sus formas (5.8k, 5k8,
     5800+), ID y progreso, normas de botín y reservas, logros enlazados, hora, y distingue a quien busca banda. ]]
local _, ns = ...
local B = ns.B
local L = {}
B.Lector = L

local function Esc(s) return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")) end
local function Palabra(t, w, init) return t:find("%f[%w]" .. Esc(w) .. "%f[^%w]", init) end

-- Alias débiles: palabras corrientes que solo cuentan junto a un tamaño (10/25/40) o a «hc».
local DEBILES = { os = true, mag = true, rag = true, xt = true, ["1 d"] = true, ["2 d"] = true, ["3 d"] = true, mc = true, kt = true, sr = true, rs = true, tk = true }

local TRADE = { "wts", "wtb", "wtt", "vendo", "compro", "vendemos", "compramos", "selling", "buying", "cambio por", "pago por" }
local RECLUTA = { "recluta", "reclutamos", "reclutando", "recruit", "recruiting", "hermandad busca", "guild busca", "guild recruit",
	"dias de raid", "raid days", "raideamos", "unete a", "join our", "hermandad .- busca miembros", "busca miembros" }
local LFM = { "lfm", "lf%dm", "lf", "need", "nee+d", "busco", "buscamos", "buscando", "faltan", "falta", "necesito", "necesitamos",
	"se busca", "w/ me", "w me", "/w", "whisp", "whisper", "susurr", "invito", "inv", "seek", "seeking", "pug", "spots?", "huecos?", "plazas?" }
local LFG = { "lfg", "busco banda", "busco raid", "busco grupo", "busca banda", "busca raid", "me apunto", "looking for raid", "lf raid",
	"need raid", "busco una", "alguna banda", "alguna raid", "algun grupo", "me invitan", "invitenme", "inviteme" }
local YO = { "mi gs", "my gs", "soy", "i'm", "im", "tengo", "con %d", "gs mio" }

-- Papeles. Las palabras van en orden: las más largas primero.
local ROLES = {
	tank = { "tanques", "tankes", "tanque", "tanks", "tank", "protecciones", "proteccion", "protec", "prot", "mt", "ot", "oso", "bear", "osos", "dk tank", "blood dk" },
	heal = { "sanadores", "sanadoras", "sanador", "sanadora", "curadores", "curador", "healers", "healer", "heals", "heal", "heler", "curas", "cura",
		"hpala", "holy", "sagrado", "disciplina", "disci", "disc", "rdruida", "rdruid", "rdudu", "resto", "restor", "arbol", "tree",
		"rshaman", "rsham", "rchamy", "rchami", "healz" },
	dps = { "rdps", "mdps", "dps", "rangos", "rango", "melees", "melee", "casters", "caster", "cac", "hunters", "hunter", "cazador", "cazadores",
		"magos", "mago", "mage", "brujos", "brujo", "warlock", "lock", "rogues", "rogue", "picaro", "picaros", "fury", "furia", "retri", "ret",
		"sombra", "shadow", "sp", "elemental", "ele", "mejora", "enha", "enh", "boomy", "boomkin", "moonkin", "equilibrio", "gato", "feral cat" },
}
local CLASES = {
	WARRIOR = { "warrior", "guerrero", "warri", "fury", "furia" }, PALADIN = { "paladin", "pala", "hpala", "retri", "ret" },
	HUNTER = { "hunter", "cazador", "hunt" }, ROGUE = { "rogue", "picaro" }, PRIEST = { "priest", "sacerdote", "sacer", "disc", "disci", "sp", "sombra" },
	DEATHKNIGHT = { "dk", "death knight", "caballero de la muerte" }, SHAMAN = { "shaman", "chaman", "chamy", "sham", "rsham", "ele", "enha", "mejora" },
	MAGE = { "mage", "mago" }, WARLOCK = { "warlock", "brujo", "lock" }, DRUID = { "druid", "druida", "dudu", "rdruid", "boomy", "moonkin", "oso", "arbol", "tree", "feral" },
}

local function Alguna(t, lista)
	for _, w in ipairs(lista) do
		if w:find("[^%w%s']") then   -- con símbolos: se usa como patrón
			if t:find("%f[%w/]" .. w .. "%f[^%w]") then return true end
		elseif Palabra(t, w) then return true end
	end
end

local function EsMazmorra(t)
	for _, w in ipairs(B.MAZMORRAS) do
		local s, e = Palabra(t, w)
		while s do
			-- «icc 5.8k» o «4.5 toc» es gearscore, no una mazmorra de 5
			local gs = (w:find("%d$") and t:sub(e + 1, e + 3):find("^%s*[%.,]?%s*%d")) or (w:find("^%d") and t:sub(math.max(1, s - 2), s - 1):find("[%.,]%s*$"))
				or (w:find("%d$") and t:sub(e + 1, e + 3):find("^%s*k"))
			if not gs then return true end
			s, e = Palabra(t, w, e + 1)
		end
	end
end

-- GS: «5.8k», «5,8k», «5k8», «5800», «5800+», «gs 5.8», «+5.6k»
local function LeerGS(t)
	local best
	local function cand(n) if n and n >= 3000 and n <= 7500 and (not best or n < best) then best = n end end
	for a, b in t:gmatch("(%d)[%.,](%d)%s*k") do cand(a * 1000 + b * 100) end
	for a, b in t:gmatch("%f[%d](%d)k(%d)") do cand(a * 1000 + b * 100) end
	for a in t:gmatch("%f[%d](%d)%s*k%f[^%w]") do cand(a * 1000) end
	for n in t:gmatch("%f[%d](%d%d%d%d)%f[%D]") do cand(tonumber(n)) end
	for a, b in t:gmatch("gs%s*[:=]?%s*%+?(%d)[%.,](%d)") do cand(a * 1000 + b * 100) end
	for a, b in t:gmatch("%f[%d](%d)[%.,](%d)%s*%+?%s*gs") do cand(a * 1000 + b * 100) end
	return best
end

-- Cuántos de un papel: número justo antes («2 heal», «2x heal») o «heal x2»
local function Cantidad(t, s, e)
	local antes = t:sub(math.max(1, s - 6), s - 1)
	local n = antes:match("(%d+)%s*x?%s*$")
	if not n then n = t:sub(e + 1, e + 5):match("^%s*x%s*(%d+)") end
	n = tonumber(n)
	-- 10, 20, 25 y 40 son tamaños de banda, no cantidades
	if n and n > 0 and n <= 24 and n ~= 10 and n ~= 20 then return n end
	return true
end

function L:Leer(raw)
	if type(raw) ~= "string" or #raw < 4 then return nil end
	-- enlaces de objetos y logros (se guardan y se quitan del texto)
	local objetos, logros = {}, {}
	for link in raw:gmatch("|c%x+|Hitem:[^|]+|h%[[^%]]+%]|h|r") do objetos[#objetos + 1] = link end
	for id in raw:gmatch("|Hachievement:(%d+)") do logros[#logros + 1] = tonumber(id) end
	local t = raw:gsub("|c%x+|Hitem:[^|]+|h%[[^%]]+%]|h|r", " objeto "):gsub("|c%x+|Hachievement:[^|]+|h%[[^%]]+%]|h|r", " logro ")
	t = t:gsub("|H[^|]+|h", ""):gsub("|h", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
	t = B.Plano(t):gsub("https?://%S+", " "):gsub("www%.%S+", " ")
	t = " " .. t:gsub("[\"!¡¿%?;%(%)%[%]{}<>=_~|*#@]", " ") .. " "

	if Alguna(t, TRADE) then return nil end
	if Alguna(t, RECLUTA) and not Palabra(t, "lfm") then return nil end

	local gs = LeerGS(t)
	-- normas de botín antes de separar letras y números (ms/os no es el Sagrario Obsidiana)
	local botin = {}
	if t:find("ms%s*[>/]%s*os") or Palabra(t, "ms os") or Palabra(t, "msos") then botin[#botin + 1] = "MS>OS"; t = t:gsub("ms%s*[>/]?%s*os", " ") end
	if Palabra(t, "gdkp") then botin[#botin + 1] = "GDKP" end
	if Palabra(t, "dkp") then botin[#botin + 1] = "DKP" end
	if Palabra(t, "loot libre") or Palabra(t, "free loot") or Palabra(t, "botin libre") then botin[#botin + 1] = "Libre" end
	if Palabra(t, "roll") or Palabra(t, "tiradas") then botin[#botin + 1] = "Tiradas" end
	-- separar «icc25hc», «2t3h», «25m»
	t = t:gsub("(%a)(%d)", "%1 %2"):gsub("(%d)(%a)", function(d, l) return d .. " " .. l end)
	-- ID y progreso
	local id
	local a, b2 = t:match("%f[%d](%d%d?)%s*/%s*(%d%d?)%f[%D]")
	if a and tonumber(b2) and tonumber(a) <= tonumber(b2) and tonumber(b2) >= 4 then id = a .. "/" .. b2 end
	if Palabra(t, "lk only") or Palabra(t, "solo lk") or Palabra(t, "lk solo") or Palabra(t, "lk sola") then id = "solo LK" end
	if Palabra(t, "id nueva") or Palabra(t, "fresh") or Palabra(t, "id limpia") or Palabra(t, "desde cero") or Palabra(t, "full run") then id = id or "ID nueva" end

	-- bandas nombradas (la primera que sale en el texto manda)
	local hallados = {}
	for _, bd in ipairs(B.BANDAS) do
		for _, al in ipairs(bd.alias) do
			local s, e = Palabra(t, al)
			if s then
				local vale = true
				if DEBILES[al] then
					local cerca = t:sub(math.max(1, s - 8), e + 8)
					vale = cerca:find("%f[%d]10%f[%D]") or cerca:find("%f[%d]25%f[%D]") or cerca:find("%f[%d]40%f[%D]") or cerca:find("%f[%w]hc%f[^%w]")
						or Palabra(t, "lfm") or Palabra(t, "need")
				end
				if vale then
					if not hallados[bd.key] or s < hallados[bd.key].s then hallados[bd.key] = { s = s, e = e, al = al } end
					break
				end
			end
		end
	end
	local lista = {}
	for k, v in pairs(hallados) do lista[#lista + 1] = { key = k, s = v.s, e = v.e, al = v.al } end
	if #lista == 0 then return nil end
	table.sort(lista, function(x, y) return x.s < y.s end)
	-- «sr» con otra banda es una reserva (soft reserve), no el Sagrario Rubí
	if #lista > 1 then
		for i = #lista, 1, -1 do
			if lista[i].key == "SR" and lista[i].al == "sr" then table.remove(lista, i); botin[#botin + 1] = "Reserva" end
		end
	end
	if #lista >= 3 then return nil end   -- varias bandas a la vez: suele ser una hermandad o un resumen
	local pri = lista[1]
	local bd = B.POR_CLAVE[pri.key]
	local r = { banda = pri.key, otras = {}, roles = {}, clases = {}, botin = botin, reservas = {}, objetos = objetos, logros = logros, gs = gs, id = id, tipo = "" }
	for i = 2, #lista do r.otras[#r.otras + 1] = lista[i].key end

	-- tamaño: el número 10/20/25/40 más cerca de la banda (que no sea GS, progreso ni hora)
	local mejor, dist, explicito
	for s, n in t:gmatch("()%f[%d](%d%d)%f[%D]") do
		n = tonumber(n)
		local sig = t:sub(s + 2, s + 3)
		if (n == 10 or n == 25 or n == 40 or n == 20) and not sig:find("^%s*[/:%.,k]") and not t:sub(s - 2, s - 1):find("[/:]%s*$") then
			local d = math.abs(s - pri.s)
			for _, tm in ipairs(bd.tams) do
				if tm == n and (not dist or d < dist) then mejor, dist = n, d; explicito = true end
			end
		end
	end
	if not mejor and (Palabra(t, "diez")) then mejor = 10; explicito = true end
	if not mejor and (Palabra(t, "veinticinco")) then mejor = 25; explicito = true end
	if not mejor and #bd.tams == 1 then mejor = bd.tams[1] end
	r.tam = mejor

	-- mazmorras de 5: si se nombran y no hay tamaño de banda, no es una banda
	-- («toc» a secas sin 10/25 es la Prueba del Campeón: la banda se escribe «togc» o lleva tamaño)
	if not explicito then
		if EsMazmorra(t) then return nil end
		if pri.key == "TOC" and (pri.al == "toc" or pri.al == "totc") then return nil end
	end

	-- dificultad
	if bd.heroico then
		if pri.al == "togc" or pri.al == "totgc" or pri.al:find("gran cruzado") then r.dif = "H"
		elseif Palabra(t, "hc") or Palabra(t, "heroic") or Palabra(t, "heroico") or Palabra(t, "heroica") or Palabra(t, "hero") or Palabra(t, "hm")
			or t:find("%f[%d]%d%d%s+h%f[^%w]") or t:find(Esc(pri.al) .. "%s+h%f[^%w]") then r.dif = "H"
		elseif Palabra(t, "nm") or Palabra(t, "normal") or t:find("%f[%d]%d%d%s+n%f[^%w]") then r.dif = "N" end
	end

	-- tipo de salida
	if Palabra(t, "semanal") or Palabra(t, "weekly") or Palabra(t, "wq") or Palabra(t, "quest") or Palabra(t, "mision") then r.tipo = "semanal"
	elseif Palabra(t, "farm") or Palabra(t, "rep") or Palabra(t, "reputacion") or Palabra(t, "reputation") then r.tipo = "farm"
	elseif Palabra(t, "logros") or Palabra(t, "achiev") or Palabra(t, "achievs") or Palabra(t, "achi") or Palabra(t, "meta") then r.tipo = "logros" end

	-- reservas
	if Palabra(t, "res") or Palabra(t, "reserva") or Palabra(t, "reservado") or Palabra(t, "reservados") or Palabra(t, "reserved") or Palabra(t, "reservo") then
		local ya = false
		for _, x in ipairs(botin) do if x == "Reserva" then ya = true end end
		if not ya then botin[#botin + 1] = "Reserva" end
		for _, o in ipairs(objetos) do r.reservas[#r.reservas + 1] = o end
	end

	-- hora
	local hh, mm = t:match("%f[%d](%d%d?)%s*[:h%.]%s*(%d%d)%f[%D]")
	if hh and tonumber(hh) <= 23 and tonumber(mm) <= 59 and not (r.id and r.id:find("/")) then r.hora = ("%02d:%02d"):format(hh, mm) end
	if Palabra(t, "ahora") or Palabra(t, "now") or Palabra(t, "ya") or Palabra(t, "saliendo") or Palabra(t, "going now") or Palabra(t, "starting") then r.hora = r.hora or "ahora" end

	-- ¿busca banda o busca gente?
	local esLFG = Alguna(t, LFG)
	local esLFM = Palabra(t, "lfm") or t:find("%f[%w]lf%d+m") or Palabra(t, "need") or Palabra(t, "faltan") or Palabra(t, "buscamos")
		or Palabra(t, "necesitamos") or Palabra(t, "w me") or t:find("/w") or Palabra(t, "invito")
	if esLFG and not esLFM then r.lfg = true end
	if not esLFG and not esLFM and Alguna(t, YO) and not Alguna(t, LFM) then r.lfg = true end

	-- papeles (con cantidad) y clases nombradas
	local algun = false
	for rol, palabras in pairs(ROLES) do
		for _, w in ipairs(palabras) do
			local s, e = Palabra(t, w)
			if s then
				r.roles[rol] = Cantidad(t, s, e); algun = true
				break
			end
		end
	end
	-- «2 t 3 h 6 d» (ya separado)
	for n, l in t:gmatch("%f[%d](%d+)%s+([thd])%f[^%w]") do
		local rol = (l == "t" and "tank") or (l == "h" and "heal") or "dps"
		local num = tonumber(n)
		local sarth = rol == "dps" and r.banda == "OS" and num <= 3
		if not sarth and num ~= 10 and num ~= 20 and num ~= 25 and num ~= 40 then r.roles[rol] = num; algun = true end
	end
	for cls, palabras in pairs(CLASES) do
		for _, w in ipairs(palabras) do if Palabra(t, w) then r.clases[cls] = true break end end
	end
	if Palabra(t, "all") or Palabra(t, "todos") or Palabra(t, "de todo") or Palabra(t, "all roles") or Palabra(t, "todo") then r.todos = true end
	if not algun and not r.lfg then r.todos = true end

	-- un anuncio necesita algo más que el nombre de la banda
	if not (esLFM or esLFG or algun or gs or r.tam and Alguna(t, LFM)) then return nil end
	return r
end
