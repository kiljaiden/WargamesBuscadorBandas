--[[ Botón del minimapa: catalejo con el número de bandas en las que encajas. Se arrastra alrededor del minimapa. ]]
local _, ns = ...
local B = ns.B
local K = B.K
local C = K.C
local M = {}
B.Minimapa = M

local b
local function Colocar()
	local ang = math.rad(B.db.minimapa.angulo or 205)
	b:ClearAllPoints()
	b:SetPoint("CENTER", Minimap, "CENTER", math.cos(ang) * 80, math.sin(ang) * 80)
end

function M:Crear()
	b = CreateFrame("Button", "WargamesBuscadorMinimapa", Minimap)
	b:SetSize(32, 32)
	b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(8)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:RegisterForDrag("LeftButton")
	local ico = b:CreateTexture(nil, "BACKGROUND"); ico:SetSize(20, 20); ico:SetPoint("CENTER", 0, 1)
	ico:SetTexture("Interface\\AddOns\\WargamesBuscadorBandas\\Media\\Emblema"); ico:SetTexCoord(0, 1, 0, 1)
	local borde = b:CreateTexture(nil, "OVERLAY"); borde:SetSize(54, 54); borde:SetPoint("TOPLEFT")
	borde:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	b.n = K.Texto(b, 11, C.verde, K.FT, "CENTER"); b.n:SetPoint("BOTTOMRIGHT", 2, 0)
	b:SetScript("OnClick", function(_, btn)
		if btn == "RightButton" then B.UI:Abrir("mia") else B.UI:Toggle() end
	end)
	b:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local cx, cy = GetCursorPosition()
			local s = Minimap:GetEffectiveScale()
			B.db.minimapa.angulo = math.deg(math.atan2(cy / s - my, cx / s - mx))
			Colocar()
		end)
	end)
	b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	b:SetScript("OnEnter", function(self)
		local n, si = B.Anuncios:Cuenta()
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("Wargames Buscador de Bandas", C.oro[1], C.oro[2], C.oro[3])
		GameTooltip:AddLine(("%d bandas anunciadas · encajas en %d"):format(n, si), 1, 1, 1)
		if B.pj.mia.publicada then GameTooltip:AddLine("Tu banda está publicada en la Red Wargames", C.verde[1], C.verde[2], C.verde[3]) end
		GameTooltip:AddLine("Clic: abrir · Clic derecho: mi banda · Arrastrar: mover", 0.6, 0.65, 0.72)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	Colocar()
	self:Pintar()
end

function M:Pintar()
	if not b then return end
	if B.db.minimapa.oculto then b:Hide() return end
	b:Show()
	local _, si = B.Anuncios:Cuenta()
	b.n:SetText(si > 0 and tostring(si) or "")
end

B:AlEntrar(function() M:Crear() end)
B:Escuchar("cambios", function() M:Pintar() end)
