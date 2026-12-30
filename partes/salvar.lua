-- Salvar sem travar. O jogo leva de 0,2 a 1 segundo para salvar um mundo grande, com todos os jogadores parados.
-- Aqui o processo é copiado (a cópia enxerga o mundo exatamente como estava naquele instante). A cópia grava o arquivo,
-- confere e avisa. Enquanto isso o jogo continua. Só depois do "ok" o jogo conta o salvamento.
-- Se qualquer coisa falhar, ele salva do jeito normal, na hora.
local G = GLOBAL
local pairs, type, pcall, rawset, rawget = G.pairs, G.type, G.pcall, G.rawset, G.rawget
local salvar = {}

local function pedir(o)
    local f = G.io.open(MODROOT .. "otm." .. o, "r")
    if f == nil then return nil end
    local s = f:read("*a")
    f:close()
    return s
end

function salvar.salvar_sem_travar()
    if pedir("existe") ~= "sim" then return nil, "o pacote para Linux não está neste servidor" end
    if type(G.SaveGame) ~= "function" or type(G.SerializeWorldSession) ~= "function" then return nil, "SaveGame mudou" end
    local original = G.SaveGame
    local ligado, na_copia, pendente = false, false, nil

    -- Roda o SaveGame do próprio jogo com um mundo vazio, só para ele fazer a contabilidade em memória (passar para o
    -- próximo número). Tudo que vai para o disco a cópia já gravou, na ordem do jogo: mundo, índices e limpeza.
    local function contar(cb)
        local mundo, indice = G.TheWorld, G.ShardGameIndex
        local antes = { Ents = G.Ents, DataDumper = G.DataDumper, SerializeUserSession = G.SerializeUserSession, SerializeWorldSession = G.SerializeWorldSession }
        local partes, chamou = { mundo, mundo.net, mundo.shard }, false
        local mapa, dados = rawget(mundo, "Map"), {}
        local function devolver()
            for nome, v in pairs(antes) do G[nome] = v end
            for i, p in pairs(partes) do rawset(p, "GetPersistData", dados[i]) end
            rawset(mundo, "Map", mapa)
        end
        for i, p in pairs(partes) do
            dados[i] = rawget(p, "GetPersistData")
            rawset(p, "GetPersistData", function() return {}, nil end)
        end
        rawset(mundo, "Map", G.setmetatable({}, { __index = function() return function() return "0", "0" end end }))
        G.Ents = {}
        G.DataDumper = function() return "" end
        G.SerializeUserSession = function() end
        G.SerializeWorldSession = function(_, _, continuar)
            devolver()
            chamou = true
            local gravar_indice, gravar_hora = rawget(indice, "Save"), rawget(indice, "WriteTimeFile")
            rawset(indice, "Save", function(s, depois) s.isdirty = false if depois then depois() end end)
            rawset(indice, "WriteTimeFile", function(_, depois) if depois then depois() end end)
            local certo, erro = pcall(continuar)
            rawset(indice, "Save", gravar_indice)
            rawset(indice, "WriteTimeFile", gravar_hora)
            if not certo then G.error(erro, 0) end
        end
        local certo, erro = pcall(original, false, cb)
        if not chamou then devolver() end
        return certo and chamou, erro
    end

    local function concluir(r)
        local p = pendente
        pendente = nil
        if p.vigia ~= nil then p.vigia:Cancel() end
        if r ~= nil and r:sub(1, 3) == "ok " then
            local certo, erro = contar(p.cb)
            if certo then
                print("[otimizador] mundo salvo sem travar: " .. r .. " " .. p.copia)
                return true
            end
            print("[otimizador] a contagem do salvamento falhou: " .. G.tostring(erro))
        end
        print("[otimizador] a cópia não confirmou o salvamento (" .. G.tostring(r) .. "). Salvando do jeito normal.")
        original(false, p.cb)
        return false
    end

    -- Espera a cópia. Tudo que mexe nos arquivos de salvamento passa por aqui antes, para manter a ordem.
    local function terminar()
        if pendente ~= nil and not na_copia then return concluir(pedir("salvar.esperar")) end
    end

    local function gravar_na_copia()
        na_copia = true
        local pronto, soma, gravar = false, 0, G.SerializeWorldSession
        G.SerializeWorldSession = function(dados, sessao, continuar, meta)
            for _, v in pairs(dados) do
                if type(v) == "string" then
                    soma = soma + #v
                else
                    for _, w in pairs(v) do soma = soma + #w end
                end
            end
            gravar(dados, sessao, function()
                -- Só depois de conferir o mundo no disco a cópia apaga salvamentos antigos e grava os índices.
                if pedir("salvar.conferir." .. G.string.format("%d", soma)) == "ok" then
                    continuar()
                    pronto = true
                end
            end, meta)
        end
        local certo, erro = pcall(original, false, nil)
        if not certo then print("[otimizador] erro na cópia: " .. G.tostring(erro)) end
        pedir(certo and pronto and "salvar.fim.ok" or "salvar.fim.erro")
        while true do pedir("salvar.fim.erro") end -- a cópia nunca volta para o jogo
    end

    G.SaveGame = function(parando, cb, ...)
        if na_copia then return original(parando, cb, ...) end
        terminar()
        if not ligado or parando or G.TheWorld == nil then return original(parando, cb, ...) end
        local r = pedir("salvar.copiar")
        if r == "filho" then
            gravar_na_copia()
        elseif r ~= nil and r:sub(1, 4) == "pai " then
            pendente = { cb = cb, copia = r:sub(5) .. " us" }
            pendente.vigia = G.TheWorld:DoStaticPeriodicTask(.1, function()
                local s = pedir("salvar.ver")
                if s ~= "rodando" then concluir(s) end
            end)
        else
            print("[otimizador] sem cópia agora (" .. G.tostring(r) .. "). Salvando do jeito normal.")
            return original(parando, cb, ...)
        end
    end

    local metodos = G.getmetatable(G.TheNet).__index
    if type(metodos) ~= "table" then
        G.SaveGame = original
        return nil, "TheNet mudou"
    end
    for _, nome in G.ipairs({ "SerializeUserSession", "DeserializeUserSession", "DeleteUserSession", "DeleteSession", "TruncateSnapshots",
        "SetCurrentSnapshot", "IncrementSnapshot", "GetCurrentSnapshot", "GetUserSessionFile", "GetWorldSessionFile", "ListSnapshots", "BeginSession" }) do
        local f = metodos[nome]
        if f ~= nil then
            metodos[nome] = function(...)
                if pendente ~= nil then terminar() end
                return f(...)
            end
        end
    end
    for _, nome in G.ipairs({ "SimReset", "Shutdown" }) do
        local f = G[nome]
        G[nome] = function(...)
            terminar()
            return f(...)
        end
    end

    -- Prova: salva pela cópia e, no mesmo instante do jogo, do jeito normal. Os dois arquivos têm de ser idênticos.
    PROVA_SALVAR = function()
        terminar()
        local r = pedir("salvar.copiar")
        if r == "filho" then gravar_na_copia() end
        local s = pedir("salvar.esperar") or "?"
        original(false, nil)
        local n = pedir("salvar.resumo") or "?"
        return (s:match("^ok (%d+ %x+)") == n and "IDENTICOS " or "DIFERENTES ") .. s .. " | " .. n
    end

    return function(ligar)
        if not ligar then terminar() end
        ligado = ligar
    end
end

return salvar
