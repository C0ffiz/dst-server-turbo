-- Escolhe os textos no idioma do jogo. Um arquivo por idioma, em textos/; para acrescentar um, copie o en.lua.
-- O que faltar num idioma aparece em inglês.
local APELIDOS = { br = "pt", mex = "es", zhr = "zh", cn = "zh", chs = "zh", tw = "zht", cht = "zht" }
local PRONTOS = { en = true, pt = true, es = true, fr = true, de = true, it = true, pl = true, ru = true, ko = true, zh = true, zht = true }

local codigo = LOC ~= nil and LOC.GetLocaleCode ~= nil and LOC.GetLocaleCode() or nil
if codigo == nil or codigo == "en" then -- as traduções da Oficina não mudam o código do jogo, só este
    local t = rawget(_G, "LanguageTranslator")
    codigo = t ~= nil and t.defaultlang or codigo
end
local nome = APELIDOS[codigo] or codigo

local T = {}
for k, v in pairs(require("painel_servidor/textos/en")) do T[k] = v end
if nome ~= "en" and PRONTOS[nome] then
    for k, v in pairs(require("painel_servidor/textos/" .. nome)) do T[k] = v end
end
T.idioma = PRONTOS[nome] and nome or "en"
if codigo == "mex" then T.virgula = "." end -- no México o número se escreve com ponto

-- 2.65 -> "2,7"
function T.numero(n, casas)
    return (string.format("%." .. (casas or 0) .. "f", n):gsub("%.", T.virgula))
end

function T.porcento(fracao)
    return string.format("%d%%", math.floor(fracao * 100 + .5))
end

return T
