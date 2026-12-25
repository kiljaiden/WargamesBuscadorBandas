--[[ Bandas que reconoce el buscador (3.3.5a)
     alias: palabras o frases (texto sin tildes ni mayúsculas) que nombran la banda; también sus jefes.
     inst: nombre de la instancia en inglés y en español (para saber si tienes ID; se compara sin tildes).
     logros: del mejor al más sencillo; se enlaza en la solicitud el primero que tengas. Su icono es el de la banda.
     heroico: la banda tiene modo heroico. ]]
local _, ns = ...
local B = ns.B

B.BANDAS = {
	{ key = "ICC", nombre = "Ciudadela de la Corona de Hielo", corto = "ICC", exp = "WotLK", tams = { 10, 25 }, heroico = true,
	  alias = { "icc", "ciudadela", "corona de hielo", "icecrown", "lk", "lich king", "rey exanime", "arthas", "lich",
	            "tuetano", "marrowgar", "sindragosa", "putricidio", "putricide", "lana'thel", "lanathel", "saurfang", "panzachancro", "festergut" },
	  inst = { "icecrown citadel", "ciudadela de la corona de hielo" },
	  logros = { 4584, 4583, 4597, 4530, 4608, 4532 }, icono = "Achievement_Boss_LichKing" },
	{ key = "SR", nombre = "El Sagrario Rubí", corto = "SR", exp = "WotLK", tams = { 10, 25 }, heroico = true,
	  alias = { "sr", "rs", "rubi", "ruby", "sagrario rubi", "ruby sanctum", "halion", "baltharus", "zarithrian", "saviana" },
	  inst = { "the ruby sanctum", "el sagrario rubi" },
	  logros = { 4816, 4818, 4815, 4817 }, icono = "Spell_Shadow_Twilight" },
	{ key = "TOC", nombre = "Prueba del Cruzado", corto = "TOC", exp = "WotLK", tams = { 10, 25 }, heroico = true,
	  alias = { "togc", "totgc", "toc", "totc", "prueba del cruzado", "prueba del gran cruzado", "coliseo", "crusader", "anub'arak", "anubarak",
	            "gormok", "jaraxxus", "gemelas", "valkyr gemelas", "twin val" },
	  inst = { "trial of the crusader", "prueba del cruzado" },
	  logros = { 3812, 3918, 3916, 3917 }, icono = "Achievement_Reputation_ArgentCrusader" },
	{ key = "ULD", nombre = "Ulduar", corto = "Ulduar", exp = "WotLK", tams = { 10, 25 },
	  alias = { "ulduar", "uld", "yogg", "yogg-saron", "yoggsaron", "algalon", "mimiron", "flame leviathan", "leviatan", "xt", "freya", "hodir", "thorim", "kologarn", "auriaya", "ignis", "razorscale", "tajoescama" },
	  inst = { "ulduar" },
	  logros = { 3164, 3159, 2895, 2894 }, icono = "Achievement_Boss_YoggSaron_01" },
	{ key = "NAXX", nombre = "Naxxramas", corto = "Naxx", exp = "WotLK", tams = { 10, 25 },
	  alias = { "naxx", "naxxramas", "kt", "kel'thuzad", "kelthuzad", "sapphiron", "safiron" },
	  inst = { "naxxramas" },
	  logros = { 577, 576 }, icono = "Achievement_Boss_KelThuzad_01" },
	{ key = "VOA", nombre = "La Cámara de Archavon", corto = "Archavon", exp = "WotLK", tams = { 10, 25 },
	  alias = { "voa", "archa", "archavon", "camara de archavon", "vault", "toravon", "koralon", "emalon" },
	  inst = { "vault of archavon", "la camara de archavon" },
	  logros = { 4017, 4016 }, icono = "INV_Misc_Head_Dragon_Bronze" },
	{ key = "OS", nombre = "El Sagrario Obsidiana", corto = "OS", exp = "WotLK", tams = { 10, 25 },
	  alias = { "os", "sagrario obsidiana", "obsidiana", "obsidian", "sarth", "sartharion", "3 d", "2 d", "1 d" },
	  inst = { "the obsidian sanctum", "el sagrario obsidiana" },
	  logros = { 2054, 2051, 625, 1876 }, icono = "Achievement_Dungeon_CoABlackDragonflight" },
	{ key = "EOE", nombre = "El Ojo de la Eternidad", corto = "Malygos", exp = "WotLK", tams = { 10, 25 },
	  alias = { "eoe", "maly", "malygos", "ojo de la eternidad", "eye of eternity" },
	  inst = { "the eye of eternity", "el ojo de la eternidad" },
	  logros = { 623, 622 }, icono = "Achievement_Dungeon_NexusRaid" },
	{ key = "ONY", nombre = "Guarida de Onyxia", corto = "Onyxia", exp = "WotLK", tams = { 10, 25 },
	  alias = { "ony", "onyxia", "onix", "guarida de onyxia" },
	  inst = { "onyxia's lair", "guarida de onyxia" },
	  logros = { 4397, 4396 }, icono = "Achievement_Boss_Onyxia" },
	-- The Burning Crusade
	{ key = "SWP", nombre = "Meseta de La Fuente del Sol", corto = "Sunwell", exp = "TBC", tams = { 25 },
	  alias = { "swp", "sunwell", "fuente del sol", "kil'jaeden", "kiljaeden", "kj" }, inst = { "sunwell plateau", "meseta de la fuente del sol" },
	  logros = { 698 }, icono = "Achievement_Boss_Kiljaedan" },
	{ key = "BT", nombre = "El Templo Oscuro", corto = "BT", exp = "TBC", tams = { 25 },
	  alias = { "bt", "templo oscuro", "black temple", "illidan" }, inst = { "black temple", "el templo oscuro" },
	  logros = { 697 }, icono = "Achievement_Boss_Illidan" },
	{ key = "HYJAL", nombre = "La Cima Hyjal", corto = "Hyjal", exp = "TBC", tams = { 25 },
	  alias = { "hyjal", "monte hyjal", "archimonde" }, inst = { "hyjal summit", "la cima hyjal" },
	  logros = { 695 }, icono = "Achievement_Boss_Archimonde" },
	{ key = "TK", nombre = "El Ojo (Castillo de la Tempestad)", corto = "TK", exp = "TBC", tams = { 25 },
	  alias = { "tk", "tempest keep", "castillo de la tempestad", "kael", "kael'thas", "al'ar", "alar" }, inst = { "tempest keep", "the eye", "el ojo" },
	  logros = { 696 }, icono = "Achievement_Character_Bloodelf_Male" },
	{ key = "SSC", nombre = "Caverna Santuario Serpiente", corto = "SSC", exp = "TBC", tams = { 25 },
	  alias = { "ssc", "santuario serpiente", "serpentshrine", "vashj", "lady vashj" }, inst = { "serpentshrine cavern", "caverna santuario serpiente" },
	  logros = { 694 }, icono = "Achievement_Boss_LadyVashj" },
	{ key = "ZA", nombre = "Zul'Aman", corto = "ZA", exp = "TBC", tams = { 10 },
	  alias = { "za", "zul'aman", "zulaman", "zul aman", "zul'jin", "zuljin" }, inst = { "zul'aman" },
	  logros = { 691 }, icono = "Achievement_Boss_ZulJin" },
	{ key = "KARA", nombre = "Karazhan", corto = "Kara", exp = "TBC", tams = { 10 },
	  alias = { "kara", "karazhan", "principe", "malchezaar" }, inst = { "karazhan" },
	  logros = { 690 }, icono = "Achievement_Boss_PrinceMalchezaar_02" },
	{ key = "GRUUL", nombre = "Guarida de Gruul", corto = "Gruul", exp = "TBC", tams = { 25 },
	  alias = { "gruul" }, inst = { "gruul's lair", "guarida de gruul" }, logros = { 692 }, icono = "Achievement_Boss_Gruul" },
	{ key = "MAG", nombre = "Guarida de Magtheridon", corto = "Magtheridon", exp = "TBC", tams = { 25 },
	  alias = { "magtheridon", "mag" }, inst = { "magtheridon's lair", "guarida de magtheridon" }, logros = { 693 }, icono = "Achievement_Boss_Magtheridon" },
	-- Clásico
	{ key = "AQ40", nombre = "Templo de Ahn'Qiraj", corto = "AQ40", exp = "Classic", tams = { 40 },
	  alias = { "aq40", "aq 40", "templo de ahn'qiraj", "c'thun", "cthun" }, inst = { "temple of ahn'qiraj", "templo de ahn'qiraj" },
	  logros = { 687 }, icono = "Achievement_Boss_CThun" },
	{ key = "AQ20", nombre = "Ruinas de Ahn'Qiraj", corto = "AQ20", exp = "Classic", tams = { 20 },
	  alias = { "aq20", "aq 20", "ruinas de ahn'qiraj", "ossirian" }, inst = { "ruins of ahn'qiraj", "ruinas de ahn'qiraj" },
	  logros = { 689 }, icono = "Achievement_Boss_Ossirian" },
	{ key = "BWL", nombre = "Guarida Alanegra", corto = "BWL", exp = "Classic", tams = { 40 },
	  alias = { "bwl", "alanegra", "blackwing", "nefarian" }, inst = { "blackwing lair", "guarida alanegra" },
	  logros = { 685 }, icono = "Achievement_Boss_Nefarion" },
	{ key = "MC", nombre = "Núcleo de Magma", corto = "MC", exp = "Classic", tams = { 40 },
	  alias = { "mc", "nucleo de magma", "molten core", "ragnaros", "rag" }, inst = { "molten core", "nucleo de magma" },
	  logros = { 686 }, icono = "Achievement_Boss_Ragnaros" },
	{ key = "ZG", nombre = "Zul'Gurub", corto = "ZG", exp = "Classic", tams = { 20 },
	  alias = { "zg", "zul'gurub", "zulgurub", "hakkar" }, inst = { "zul'gurub" }, logros = { 688 }, icono = "Achievement_Boss_Hakkar" },
}

-- Mazmorras de 5 (esES, esMX e inglés, sin tildes). Si un mensaje las nombra y no da tamaño de banda (10/20/25/40),
-- no es una banda: «toc 5», «FdA hc», «CdR con Arthas»... Los números ya van separados («toc5» -> «toc 5»).
B.MAZMORRAS = {
	-- Prueba del Campeón (TOC de 5)
	"toc 5", "toc de 5", "5 toc", "prueba del campeon", "trial of the champion", "pdc", "tdc", "to 5",
	-- Las tres de la Corona de Hielo
	"fda", "forja de almas", "forge of souls", "fos", "foso de saron", "pit of saron", "pos", "cdr", "camaras de reflexion",
	"salas de reflexion", "halls of reflection", "hor", "las 3 de icc", "las tres de icc", "icc 5", "5 icc", "mazmorras de icc",
	-- Resto de Rasganorte
	"nexo", "nexus", "oculus", "occulus", "bastion violeta", "fortaleza violeta", "violet hold", "vh",
	"utgarde", "pinaculo", "pinnacle", "gundrak", "drak'tharon", "drak tharon", "draktharon", "dtk",
	"azjol", "azjol-nerub", "azjol nerub", "ahn'kahet", "ahnkahet", "reino antiguo", "old kingdom", "camaras de piedra",
	"halls of stone", "hos", "camaras de relampagos", "camaras del relampago", "halls of lightning", "hol",
	"matanza de stratholme", "la matanza", "culling", "cos", "an hc", "an h",
	-- Terrallende (5)
	"bancal del magister", "magisters terrace", "mgt",
	-- Palabras de mazmorra
	"mazmorra", "mazmorras", "dungeon", "dungeons", "heroica diaria", "heroicas diarias", "daily hc", "diaria hc", "random hc",
	"rdf", "lfd", "5 man", "5 men", "5 ppl", "5 jugadores", "grupo de 5", "party de 5", "instancia de 5",
}

B.POR_CLAVE = {}
for i, b in ipairs(B.BANDAS) do b.orden = i; B.POR_CLAVE[b.key] = b end

-- Icono: el del primer logro que exista en el cliente; si no, el de la tabla; si no, la interrogación.
function B.IconoBanda(key)
	local b = B.POR_CLAVE[key]
	if not b then return "Interface\\Icons\\INV_Misc_QuestionMark" end
	if b._icono then return b._icono end
	local ico
	for _, id in ipairs(b.logros or {}) do
		-- GetAchievementInfo: id, nombre, puntos, hecho, mes, día, año, descripción, banderas, icono
		local ok, _, _, _, _, _, _, _, _, _, icon = pcall(GetAchievementInfo, id)
		if ok and icon then ico = icon break end
	end
	b._icono = ico or ("Interface\\Icons\\" .. (b.icono or "INV_Misc_QuestionMark"))
	return b._icono
end

-- Nombre corto con tamaño y dificultad: "ICC 25 HC"
function B.Titulo(a)
	local b = B.POR_CLAVE[a.banda]
	local t = b and b.corto or a.banda or "?"
	if a.tam then t = t .. " " .. a.tam end
	if a.dif == "H" then t = t .. " HC" end
	if a.tipo == "semanal" then t = t .. " (semanal)" elseif a.tipo == "farm" then t = t .. " (reputación)" end
	return t
end

-- Especializaciones por clase y pestaña de talentos: nombre y papel por defecto
B.SPECS = {
	WARRIOR = { { "Armas", "dps" }, { "Furia", "dps" }, { "Protección", "tank" } },
	PALADIN = { { "Sagrado", "heal" }, { "Protección", "tank" }, { "Reprensión", "dps" } },
	HUNTER = { { "Bestias", "dps" }, { "Puntería", "dps" }, { "Supervivencia", "dps" } },
	ROGUE = { { "Asesinato", "dps" }, { "Combate", "dps" }, { "Sutileza", "dps" } },
	PRIEST = { { "Disciplina", "heal" }, { "Sagrado", "heal" }, { "Sombra", "dps" } },
	DEATHKNIGHT = { { "Sangre", "tank" }, { "Escarcha", "dps" }, { "Profano", "dps" } },
	SHAMAN = { { "Elemental", "dps" }, { "Mejora", "dps" }, { "Restauración", "heal" } },
	MAGE = { { "Arcano", "dps" }, { "Fuego", "dps" }, { "Escarcha", "dps" } },
	WARLOCK = { { "Aflicción", "dps" }, { "Demonología", "dps" }, { "Destrucción", "dps" } },
	DRUID = { { "Equilibrio", "dps" }, { "Combate feral", "tank" }, { "Restauración", "heal" } },
}
B.ROLES = { tank = "Tanque", heal = "Sanador", dps = "DPS" }
B.ROL_COLOR = { tank = { 0.35, 0.55, 0.93 }, heal = { 0.3, 0.85, 0.48 }, dps = { 0.9, 0.33, 0.29 } }
-- Iconos de papel del buscador de grupos del juego
B.ROL_ICONO = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES"
B.ROL_COORDS = { tank = { 0, 19 / 64, 22 / 64, 41 / 64 }, heal = { 20 / 64, 39 / 64, 1 / 64, 20 / 64 }, dps = { 20 / 64, 39 / 64, 22 / 64, 41 / 64 } }
