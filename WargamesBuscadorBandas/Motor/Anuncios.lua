--[[ Anuncios: escucha el chat, guarda una banda por líder y un jugador por cada quien busca banda.
     Ideas de RaidBrowser: todos los canales (también los del servidor que llegan como mensaje de sistema), un anuncio por
     líder que caduca si deja de repetirlo, refresco de las ID.
     Nuevo: clase del líder (GUID), cuántas veces lo ha repetido, primera y última vez, hilo de susurros con él,
     invitaciones, historial por horas para las estadísticas y, si se pide, quitar del chat los anuncios ya recogidos. ]]
local _, ns = ...
local B = ns.B
local A = { anuncios = {}, jugadores = {}, lideres = {} }
B.Anuncios = A

local CANALES = { "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER", "CHAT_MSG_PARTY",
	"CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING", "CHAT_MSG_WHISPER", "CHAT_MSG_SYSTEM" }
local NOMBRE_CANAL = { CHAT_MSG_SAY = "Decir", CHAT_MSG_YELL = "Gritar", CHAT_MSG_GUILD = "Hermandad", CHAT_MSG_OFFICER = "Oficiales",
	CHAT_MSG_PARTY = "Grupo", CHAT_MSG_PARTY_LEADER = "Grupo", CHAT_MSG_RAID = "Banda", CHAT_MSG_RAID_LEADER = "Banda",
	CHAT_MSG_RAID_WARNING = "Aviso de banda", CHAT_MSG_WHISPER = "Susurro" }

-- «[Posada] [Nombre]: texto», «[Mundial] |Hplayer:Nombre|h[Nombre]|h: texto», «Nombre (Posada): texto»
local function DeSistema(msg)
	local quien = msg:match("|Hplayer:([^:|]+)")
	local texto, canal
	if quien then
		canal = msg:match("^%s*%[([^%]]+)%]")
		texto = msg:match("|h.-|h[^:]*:%s*(.+)$")
	else
		local c, w, rest = msg:match("^%s*%[([^%]]+)%]%s*%[?([^%]:%s]+)%]?%s*:%s*(.+)$")
		if c then canal, quien, texto = c, w, rest
		else
			w, c, rest = msg:match("^%s*([^%s:%(]+)%s*%(([^%)]+)%)%s*:%s*(.+)$")
			if w then quien, canal, texto = w, c, rest end
		end
	end
	if quien and texto then
		quien = quien:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%-.*$", "")
		return texto, quien, canal
	end
end

local function Hora() return math.floor(time() / 3600) end
local function Historial(banda)
	local h = B.db.historial
	local k = Hora()
	h[k] = h[k] or {}
	h[k][banda] = (h[k][banda] or 0) + 1
end
local function Podar()
	local lim = Hora() - 24 * 14
	for k in pairs(B.db.historial) do if k < lim then B.db.historial[k] = nil end end
end

-- Guarda un anuncio leído (o uno de la Red, con verificado = true)
function A:Guardar(quien, r, texto, canal, clase, verificado)
	if not quien or quien == B.player or B.db.ignorados[quien] then return end
	if r.lfg then
		if not B.db.verJugadores then return end
		local j = self.jugadores[quien]
		local nuevo = not j
		j = j or { nombre = quien, primero = time(), veces = 0 }
		j.clase = clase or j.clase
		j.banda, j.tam, j.dif, j.gs, j.roles, j.clases, j.texto, j.canal, j.ultimo = r.banda, r.tam, r.dif, r.gs, r.roles, r.clases, texto, canal, time()
		j.veces = j.veces + 1
		self.jugadores[quien] = j
		if nuevo then B:Avisar("jugador", j) end
		B:Avisar("cambios")
		return
	end
	local a = self.anuncios[quien]
	local nuevo = not a or a.banda ~= r.banda or a.tam ~= r.tam or a.dif ~= r.dif
	if not a then a = { nombre = quien, primero = time(), veces = 0, hilo = {} } end
	if a.verificado and not verificado and time() - (a.ultimo or 0) < 300 then
		-- la Red manda: del chat solo se toma el texto
		a.texto = texto; a.canal = canal
	else
		for _, k in ipairs({ "banda", "tam", "dif", "tipo", "roles", "todos", "clases", "gs", "id", "botin", "reservas", "objetos", "logros", "hora", "otras" }) do a[k] = r[k] end
		a.texto, a.canal, a.verificado, a.red = texto, canal, verificado and true or nil, r.red
	end
	a.clase = clase or a.clase
	a.ultimo = time()
	a.veces = a.veces + 1
	self.anuncios[quien] = a
	self.lideres[quien] = (self.lideres[quien] or 0) + 1
	if nuevo then
		Historial(a.banda)
		B:Avisar("nuevo", a)
	end
	B:Avisar("cambios")
end

function A:Quitar(quien) self.anuncios[quien] = nil; self.jugadores[quien] = nil; B:Avisar("cambios") end

-- Lo que se lee del chat
local cache = {}   -- texto -> resultado (o false), para el filtro del chat
local function Leer(texto)
	local r = cache[texto]
	if r == nil then
		r = B.Lector:Leer(texto) or false
		cache[texto] = r
		cache.n = (cache.n or 0) + 1
		if cache.n > 400 then wipe(cache) end
	end
	return r or nil
end
A.Leer = Leer

local function AlLeer(ev, msg, quien, _, _, _, _, _, _, nombreCanal, _, _, guid)
	if not msg or not B.db then return end
	local canal = NOMBRE_CANAL[ev]
	if ev == "CHAT_MSG_SYSTEM" then
		msg, quien, canal = DeSistema(msg)
		if not msg then return end
	elseif ev == "CHAT_MSG_CHANNEL" then
		if B.Red and B.Red:EsSuCanal(nombreCanal) then B.Red:Recibir(msg, quien, guid) return end
		canal = nombreCanal or "Canal"
	end
	if not quien or quien == "" then return end
	quien = quien:gsub("%-.*$", "")
	local r = Leer(msg)
	if not r then return end
	local clase
	if guid and guid ~= "" and GetPlayerInfoByGUID then clase = select(2, GetPlayerInfoByGUID(guid)) end
	A:Guardar(quien, r, msg, canal, clase)
end
for _, ev in ipairs(CANALES) do B:On(ev, function(...) AlLeer(ev, ...) end) end

-- Hilo de susurros con los líderes a los que has escrito, e invitaciones
local function Hilo(nombre, texto, yo)
	local a = A.anuncios[nombre]
	if not a or not a.solicitado then return end
	table.insert(a.hilo, { yo = yo, texto = texto, t = time() })
	while #a.hilo > 12 do table.remove(a.hilo, 1) end
	a.ultimo = math.max(a.ultimo, time() - 30)   -- seguir hablando con él lo mantiene en la lista
	if not yo then B:Avisar("respuesta", a, texto) end
	B:Avisar("cambios")
end
B:On("CHAT_MSG_WHISPER", function(msg, quien) if quien then Hilo(quien:gsub("%-.*$", ""), msg, false) end end)
B:On("CHAT_MSG_WHISPER_INFORM", function(msg, quien) if quien then Hilo(quien:gsub("%-.*$", ""), msg, true) end end)
B:On("PARTY_INVITE_REQUEST", function(quien)
	quien = quien and quien:gsub("%-.*$", "")
	local a = quien and A.anuncios[quien]
	if a then
		a.invitado = time()
		B:Avisar("invitacion", a)
		B:Avisar("cambios")
	end
end)

-- Enviar la solicitud
function A:Solicitar(a, texto)
	if not a or not texto or texto == "" then return end
	SendChatMessage(texto, "WHISPER", nil, a.nombre)
	a.solicitado = time()
	B:Avisar("cambios")
end

-- Caducidad y refresco de las ID
local function Caducar()
	local lim = time() - (B.db.caduca or 180)
	local cambio = false
	for k, a in pairs(A.anuncios) do
		local vivo = a.ultimo >= lim
		-- si le has escrito o te ha invitado, se queda 10 minutos más
		if not vivo and ((a.solicitado and time() - a.solicitado < 600) or (a.invitado and time() - a.invitado < 600)) then vivo = true end
		if not vivo then A.anuncios[k] = nil; cambio = true end
	end
	for k, j in pairs(A.jugadores) do if j.ultimo < lim then A.jugadores[k] = nil; cambio = true end end
	if cambio then B:Avisar("cambios") end
end
B:AlEntrar(function()
	Podar()
	B:Every(10, Caducar)
	B:Every(60, function() RequestRaidInfo() end)
	RequestRaidInfo()
end)
B:On("UPDATE_INSTANCE_INFO", function() if B.Perfil then B.Perfil:LeerIDs() end; B:Avisar("cambios") end)

-- Quitar del chat los anuncios que ya están en el buscador (opcional)
local function Filtro(_, ev, msg, ...)
	if not B.db or not B.db.ocultarChat then return false end
	if ev == "CHAT_MSG_CHANNEL" or ev == "CHAT_MSG_SAY" or ev == "CHAT_MSG_YELL" then
		local r = Leer(msg)
		if r then return true end
	end
	return false
end
for _, ev in ipairs({ "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL" }) do ChatFrame_AddMessageEventFilter(ev, Filtro) end

-- Lista ordenada para la ventana
function A:Lista(filtro)
	local f = filtro or B.db.filtros
	local out = {}
	local txt = B.Plano(f.texto or "")
	for _, a in pairs(self.anuncios) do
		local ok = true
		if next(f.bandas) then
			ok = f.bandas[a.banda] or (f.bandas.OTRAS and not B.ATAJOS_SET[a.banda])
		end
		if ok and f.tam ~= 0 and a.tam and a.tam ~= f.tam then ok = false end
		if ok and f.dif ~= "" and (a.dif or "N") ~= f.dif then ok = false end
		local e = B.Perfil:Encaje(a)
		a.encaje = e
		if ok and f.soloEncajo and e.nivel == "no" then ok = false end
		if ok and f.ocultarID and e.conID then ok = false end
		if ok and txt ~= "" then
			ok = B.Plano(a.nombre):find(txt, 1, true) or B.Plano(a.texto or ""):find(txt, 1, true) or B.Plano(B.Titulo(a)):find(txt, 1, true)
		end
		if ok then out[#out + 1] = a end
	end
	local orden = f.orden or "encaje"
	table.sort(out, function(x, y)
		local fx, fy = B.db.favoritos[x.nombre] and 1 or 0, B.db.favoritos[y.nombre] and 1 or 0
		if fx ~= fy then return fx > fy end
		if orden == "encaje" and x.encaje.puntos ~= y.encaje.puntos then return x.encaje.puntos > y.encaje.puntos end
		if orden == "gs" and (x.gs or 0) ~= (y.gs or 0) then return (x.gs or 0) < (y.gs or 0) end
		if orden == "banda" and x.banda ~= y.banda then return (B.POR_CLAVE[x.banda].orden or 99) < (B.POR_CLAVE[y.banda].orden or 99) end
		return x.ultimo > y.ultimo
	end)
	return out
end

function A:Jugadores()
	local out = {}
	for _, j in pairs(self.jugadores) do out[#out + 1] = j end
	table.sort(out, function(x, y) return x.ultimo > y.ultimo end)
	return out
end

function A:Cuenta()
	local n, si = 0, 0
	for _, a in pairs(self.anuncios) do
		n = n + 1
		if B.Perfil:Encaje(a).nivel == "si" then si = si + 1 end
	end
	return n, si
end

-- Bandas con botón propio en los filtros; el resto va a «Otras»
B.ATAJOS = { "ICC", "SR", "TOC", "ULD", "VOA", "NAXX", "OS", "ONY" }
B.ATAJOS_SET = {}
for _, k in ipairs(B.ATAJOS) do B.ATAJOS_SET[k] = true end
