--[[ Cartel de aviso (arriba en el centro): banda nueva, respuesta de un líder o invitación con «Aceptar». Hasta 3 a la vez. ]]
local _, ns = ...
local B = ns.B
local K = B.K
local C = K.C
local CT = { lista = {} }
B.Cartel = CT

local function Nuevo()
	local f = CreateFrame("Button", nil, UIParent)
	f:SetSize(340, 64)
	f:SetFrameStrata("DIALOG")
	K.Fondo(f, C.panel, 0.97, C.oro)
	f.marco = CreateFrame("Frame", nil, f); f.marco:SetSize(44, 44); f.marco:SetPoint("LEFT", 10, 0)
	K.Fondo(f.marco, C.panel2, 1, C.borde2)
	f.ico = f.marco:CreateTexture(nil, "ARTWORK"); f.ico:SetPoint("TOPLEFT", 2, -2); f.ico:SetPoint("BOTTOMRIGHT", -2, 2); f.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	f.tit = K.Texto(f, 13, C.oro, K.FT); f.tit:SetPoint("TOPLEFT", f.marco, "TOPRIGHT", 10, -2); f.tit:SetPoint("RIGHT", -10, 0)
	f.txt = K.Texto(f, 12, C.texto); f.txt:SetPoint("TOPLEFT", f.tit, "BOTTOMLEFT", 0, -4); f.txt:SetPoint("RIGHT", -10, 0); f.txt:SetHeight(28); f.txt:SetJustifyV("TOP")
	f.ok = K.Boton(f, "Aceptar", 70, 22, "primario", function(self)
		AcceptGroup(); StaticPopup_Hide("PARTY_INVITE"); self:GetParent():Hide()
	end)
	f.ok:SetPoint("BOTTOMRIGHT", -8, 8)
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	f:SetScript("OnClick", function(self, btn)
		self:Hide()
		if btn == "LeftButton" and self.a then B.UI:Elegir(self.a.nombre) end
	end)
	f:SetScript("OnUpdate", function(self)
		local resto = self.hasta - GetTime()
		if resto <= 0 then self:Hide() return end
		if resto < 1 then self:SetAlpha(resto) else self:SetAlpha(1) end
	end)
	f:SetScript("OnHide", function() CT:Colocar() end)
	K.Ayuda(f, { "Buscador de Bandas", "Clic: abrir la banda.", "Clic derecho: cerrar." })
	return f
end

function CT:Colocar()
	local y = -120
	for _, f in ipairs(self.lista) do
		if f:IsShown() then f:ClearAllPoints(); f:SetPoint("TOP", UIParent, "TOP", 0, y); y = y - 70 end
	end
end

function CT:Mostrar(d)
	local f
	for _, x in ipairs(self.lista) do if not x:IsShown() then f = x break end end
	if not f then
		if #self.lista >= 3 then f = self.lista[1]; table.insert(self.lista, table.remove(self.lista, 1))
		else f = Nuevo(); self.lista[#self.lista + 1] = f end
	end
	f.ico:SetTexture(d.icono or "Interface\\Icons\\INV_Misc_Spyglass_03")
	f.tit:SetText(d.titulo or "")
	f.txt:SetText(d.texto or "")
	f.a = d.a
	if d.aceptar then f.ok:Show() else f.ok:Hide() end
	f.hasta = GetTime() + (d.dura or 9)
	f:SetAlpha(1); f:Show()
	self:Colocar()
end

function CT:Banda(a)
	local e = B.Perfil:Encaje(a)
	local partes = {}
	for _, r in ipairs({ "tank", "heal", "dps" }) do
		local v = a.roles[r]
		if v then partes[#partes + 1] = (type(v) == "number" and (v .. " ") or "") .. B.ROLES[r]:lower() end
	end
	local pide = a.todos and "de todo" or table.concat(partes, ", ")
	self:Mostrar({
		icono = B.IconoBanda(a.banda),
		titulo = B.Titulo(a) .. "  ·  " .. K.NIVEL[e.nivel][2]:lower(),
		texto = B.ColorClase(a.clase) .. a.nombre .. "|r busca " .. pide .. (a.gs and (", " .. B.GS(a.gs) .. " GS") or "") .. ".",
		a = a,
	})
end
