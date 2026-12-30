-- Os mods de cliente instalados no PC do jogador: ligar e desligar daqui vale quando os scripts recomeçam (ver reconectar.lua).
-- Mods de servidor ficam de fora: só quem liga o servidor os escolhe.
local M = {}

local function limpo(texto)
    return (tostring(texto or ""):gsub("[\r\n\t]+", " "):gsub("^ +", ""):gsub(" +$", ""))
end

local function carregados()
    local r = {}
    for _, nome in ipairs(ModManager.modnames) do r[nome] = true end
    return r
end

local function ligado(nome) return KnownModIndex:IsModEnabled(nome) == true end

-- em ordem de nome; mudou = a escolha é diferente do que está rodando agora
function M.lista()
    KnownModIndex:UpdateModInfo() -- também acha o que a Steam acabou de baixar
    local rodando, r = carregados(), {}
    for _, nome in ipairs(KnownModIndex:GetClientModNames()) do
        local info = KnownModIndex:GetModInfo(nome)
        if info ~= nil and not KnownModIndex:IsModForceEnabled(nome) then
            local titulo = limpo(info.name)
            r[#r + 1] = { nome = nome, titulo = titulo ~= "" and titulo or nome, versao = limpo(info.version), autor = limpo(info.author),
                rodando = rodando[nome] == true, barrado = KnownModIndex:IsModTempDisabled(nome) == true }
        end
    end
    table.sort(r, function(a, b)
        local x, y = a.titulo:lower(), b.titulo:lower()
        if x == y then return a.nome < b.nome end
        return x < y
    end)
    return r
end

function M.ligado(mod) return ligado(mod.nome) end

function M.mudou(mod) return not mod.barrado and ligado(mod.nome) ~= mod.rodando end

function M.mudancas(lista)
    local n = 0
    for _, mod in ipairs(lista) do if M.mudou(mod) then n = n + 1 end end
    return n
end

-- Liga ou desliga. Ao ligar, liga junto os mods instalados de que ele precisa; devolve os que faltam instalar.
function M.trocar(mod)
    local faltam = {}
    if ligado(mod.nome) then
        KnownModIndex:Disable(mod.nome)
    else
        KnownModIndex:Enable(mod.nome)
        for _, outro in ipairs(KnownModIndex:GetModDependencies(mod.nome, true)) do
            if KnownModIndex:GetModInfo(outro) == nil then
                faltam[#faltam + 1] = outro
            elseif not ligado(outro) then
                KnownModIndex:Enable(outro)
            end
        end
    end
    KnownModIndex:Save()
    return faltam
end

return require("painel_servidor/proteger")("mods", M)
