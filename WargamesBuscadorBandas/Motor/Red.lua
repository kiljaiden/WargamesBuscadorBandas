--[[ Red Wargames (nuevo): los que tienen el buscador publican su banda por el canal oculto común «Wargames» (Canal.lua), con datos exactos
     (no hace falta adivinar el texto) y la gente que lleva ya en el grupo. Salen como «verificadas».
     Mensaje: WGB1;banda;tam;dif;tipo;faltaT;faltaH;faltaD;gs;miembros;max;botin;hora;nota   (o WGB1;X para retirarla)
     Se envía cada 90 s mientras está publicada y se para sola al llenarse la banda. ]]
local _, ns = ...
local B = ns.B
local R = { canal = WargamesCanal.nombre }
B.Red = R

local C, QUIEN = WargamesCanal, "WargamesBuscadorBandas"
function R:EsSuCanal(nombre) return C:EsSuCanal(nombre) end
function R:Indice() return C:Indice() end
function R:Unirse() if B.db.red then C:Usar(QUIEN) else C:Soltar(QUIEN) end end
function R:Salir() C:Soltar(QUIEN) end

local function Limpio(s) return (s or ""):gsub("[;|]", " "):sub(1, 80) end

-- Miembros del grupo del que publica
function R:Miembros()
	local n = GetNumRaidMembers()
	if n > 0 then return n end
	return GetNumPartyMembers() + 1
end

function R:Mensaje()
	local m = B.pj.mia
	local f = m.faltan
	return table.concat({ "WGB1", m.banda, m.tam, m.dif, m.tipo or "", f.tank, f.heal, f.dps, m.gs or 0, self:Miembros(), m.tam,
		table.concat(m.botinL or {}, ","), Limpio(m.hora), Limpio(m.nota) }, ";")
end

function R:Enviar()
	if not self:Indice() then self:Unirse() return end
	C:Enviar(self:Mensaje())
	B.pj.mia.enviado = time()
end

function R:Publicar(on)
	local m = B.pj.mia
	m.publicada = on and true or false
	if on then
		if not B.db.red then B.db.red = true; self:Unirse() end
		self:Enviar()
		B:Print("tu banda está publicada en la Red Wargames. Se repite sola cada 90 s y se retira al llenarse.")
	else
		if self:Indice() then C:Enviar("WGB1;X") end
	end
	B:Avisar("cambios")
end

function R:Recibir(msg, quien, guid)
	if not msg or msg:sub(1, 5) ~= "WGB1;" then return end
	quien = quien and quien:gsub("%-.*$", "")
	if not quien or quien == B.player then return end
	local c = {}
	for campo in (msg .. ";"):gmatch("([^;]*);") do c[#c + 1] = campo end
	if c[2] == "X" then B.Anuncios:Quitar(quien) return end
	local banda = c[2]
	if not B.POR_CLAVE[banda] then return end
	local ft, fh, fd = tonumber(c[6]) or 0, tonumber(c[7]) or 0, tonumber(c[8]) or 0
	local roles = {}
	if ft > 0 then roles.tank = ft end
	if fh > 0 then roles.heal = fh end
	if fd > 0 then roles.dps = fd end
	local botin = {}
	for x in (c[12] or ""):gmatch("[^,]+") do botin[#botin + 1] = x end
	local r = {
		banda = banda, tam = tonumber(c[3]), dif = (c[4] ~= "" and c[4]) or nil, tipo = c[5] or "", roles = roles, todos = not next(roles),
		clases = {}, gs = (tonumber(c[9]) or 0) > 0 and tonumber(c[9]) or nil, botin = botin, reservas = {}, objetos = {}, logros = {},
		hora = (c[13] ~= "" and c[13]) or nil, otras = {}, red = { miembros = tonumber(c[10]), max = tonumber(c[11]) },
	}
	local texto = ("%s · faltan %d tanque%s, %d sanador%s y %d dps%s"):format(B.Titulo(r), ft, ft == 1 and "" or "s", fh, fh == 1 and "" or "es", fd,
		(c[14] or "") ~= "" and (". " .. c[14]) or "")
	local clase = guid and guid ~= "" and GetPlayerInfoByGUID and select(2, GetPlayerInfoByGUID(guid)) or nil
	B.Anuncios:Guardar(quien, r, texto, "Red Wargames", clase, true)
end

B:AlEntrar(function()
	B:After(8, function() R:Unirse() end)
	B:Every(90, function()
		local m = B.pj.mia
		if not m.publicada then return end
		if R:Miembros() >= (m.tam or 25) then
			R:Publicar(false)
			B:Print("tu banda está llena: se ha retirado de la Red Wargames.")
			return
		end
		R:Enviar()
	end)
end)
