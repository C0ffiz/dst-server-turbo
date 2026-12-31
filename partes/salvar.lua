-- Salvar sem travar. O jogo leva de 0,2 a 1 segundo para salvar um mundo grande, com todos os jogadores parados.
-- Há dois jeitos: com o pacote para Linux, a cópia (salvar_com_copia); em qualquer outro lugar, aos poucos (salvar_aos_poucos).
--
-- Com a cópia: o processo é copiado (a cópia enxerga o mundo exatamente como estava naquele instante). A cópia grava o arquivo,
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

-- Tudo que mexe nos arquivos de salvamento passa antes por terminar(), para o salvamento em andamento acabar na ordem certa.
local METODOS = { "SerializeUserSession", "DeserializeUserSession", "DeleteUserSession", "DeleteSession", "TruncateSnapshots",
    "SetCurrentSnapshot", "IncrementSnapshot", "GetCurrentSnapshot", "GetUserSessionFile", "GetWorldSessionFile", "ListSnapshots", "BeginSession" }
local function manter_ordem(terminar)
    local metodos = G.getmetatable(G.TheNet).__index
    if type(metodos) ~= "table" then return false end
    for _, nome in G.ipairs(METODOS) do
        local f = metodos[nome]
        if f ~= nil then
            metodos[nome] = function(...)
                terminar()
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
    return true
end

local function salvar_com_copia()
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

    -- Espera a cópia.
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

    if not manter_ordem(terminar) then
        G.SaveGame = original
        return nil, "TheNet mudou"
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

------------------------------------------------------------------
-- aos poucos: em qualquer sistema, só com os scripts
------------------------------------------------------------------

-- O SaveGame do jogo junta o que há no mundo, transforma em texto e grava, tudo no mesmo ciclo. Aqui quem salva é ele mesmo,
-- mas numa corrotina que para de tempos em tempos, e o trabalho se espalha:
--   1. adiantar: o registro das plantas e pedras que estão dormindo, longe de todos, em alguns ciclos (são a maior parte);
--   2. juntar: todo o resto, num ciclo só, para o mundo salvo ser o de um instante;
--   3. escrever: o texto, um pouco por ciclo. O que foi juntado é copiado, e o jogo pode seguir mexendo no dele;
--   4. gravar: as funções do jogo, num ciclo só.
-- As plantas adiantadas valem de um ou dois segundos antes: não têm nada que passe de uma para outra, nem para um jogador.
-- Se algo falhar antes de gravar, salva do jeito normal, na hora.
local PASSO = .004              -- segundos de trabalho por ciclo
local PEDACO = 100              -- registros por vez ao escrever uma lista grande
-- Uma coisa só é adiantada se não tiver nenhum componente fora destes.
local INDEPENDENTES = {}
for nome in ([[bait burnable cattoy floater growable halloweenmoonmutable hauntable inspectable lootdropper lunarhailbuildup
    petrifiable pickable plantregrowth propagator roseinspectable simplemagicgrower timer upgradeable waterphysics waxable witherable workable]]):gmatch("%w+") do
    INDEPENDENTES[nome] = true
end

local function copiar(t)
    local r = {}
    for k, v in pairs(t) do r[k] = type(v) == "table" and copiar(v) or v end
    return r
end

local function salvar_aos_poucos()
    local coroutine, clock, EntityScript = G.coroutine, G.os.clock, G.EntityScript
    if type(G.DataDumper) ~= "function" or type(EntityScript) ~= "table" or type(EntityScript.GetSaveRecord) ~= "function" then return nil, "o jeito de salvar mudou" end
    local original = G.SaveGame
    local ligado, atual, dentro = false, nil, false

    local function independente(v)
        if not (v.persists and v.prefab ~= nil and v.components ~= nil and v.Transform ~= nil and v:IsValid() and v:IsAsleep()) or v.entity:GetParent() ~= nil then return false end
        for nome in pairs(v.components) do
            if not INDEPENDENTES[nome] then return false end
        end
        return v.components.workable ~= nil or v.components.pickable ~= nil -- é de cortar, minerar ou colher
    end

    -- Devolve true quando não há mais o que adiantar.
    local function adiantar(s)
        if s.lista == nil then
            local lista, serve, n = {}, {}, 0
            for _, v in pairs(G.Ents) do
                local p = v.prefab
                if p ~= nil then
                    if serve[p] == nil then serve[p] = independente(v) end -- a primeira diz se vale olhar as outras do mesmo tipo
                    if serve[p] then n = n + 1 lista[n] = v end
                end
            end
            s.lista, s.i = lista, 0
            return false
        end
        while s.i < #s.lista do
            s.i = s.i + 1
            local v = s.lista[s.i]
            if v:IsValid() and independente(v) then
                local registro, outros = v:GetSaveRecord()
                if outros == nil or G.next(outros) == nil then s.prontos[v] = { copiar(registro), outros } end
            end
            if s.i % 16 == 0 and clock() > s.prazo then return false end
        end
        return true
    end

    -- As funções que o SaveGame chama, trocadas só enquanto ele anda. s.prazo = até quando trabalhar neste ciclo, ou nil para ir
    -- até o fim sem parar.
    local function preparar(s)
        local DataDumper, GetSaveRecord, SerializeUserSession, SerializeWorldSession = G.DataDumper, EntityScript.GetSaveRecord, G.SerializeUserSession, G.SerializeWorldSession
        local fundo, inteiro = 0, 0 -- dentro de outro registro; dentro de algo que não pode parar no meio
        local function parar(sempre)
            if s.prazo ~= nil and (sempre or clock() > s.prazo) then coroutine.yield() end
        end
        s.GetSaveRecord = function(v, ...)
            local p = fundo == 0 and s.prontos[v] or nil
            if p ~= nil and v:IsAsleep() then return p[1], p[2] end
            fundo = fundo + 1
            local registro, outros = GetSaveRecord(v, ...)
            fundo = fundo - 1
            if fundo > 0 then return registro, outros end -- vai copiado junto com aquilo em que está
            return copiar(registro), outros
        end
        s.GetPersistData = function(p)
            local f = p.GetPersistData
            return function(...)
                fundo = fundo + 1
                local dados, outros = f(...)
                fundo = fundo - 1
                return type(dados) == "table" and copiar(dados) or dados, outros
            end
        end
        s.SerializeUserSession = function(...)
            inteiro = inteiro + 1
            SerializeUserSession(...)
            inteiro = inteiro - 1
        end
        s.DataDumper = function(valor, nome, rapido, ...)
            if inteiro > 0 then return DataDumper(valor, nome, rapido, ...) end
            if not s.juntou then
                s.juntou = true -- o primeiro texto do mundo: tudo já foi juntado
                parar(true)
            end
            local n, chaves, r = type(valor) == "table" and #valor or 0, 0, nil
            if n > PEDACO and rapido and nome == nil then
                for _ in pairs(valor) do chaves = chaves + 1 end
            end
            if chaves == n and n > PEDACO then -- só uma lista: em pedaços
                local textos = {}
                for i = 1, n, PEDACO do
                    local pedaco = {}
                    for j = i, G.math.min(i + PEDACO - 1, n) do pedaco[#pedaco + 1] = valor[j] end
                    textos[#textos + 1] = DataDumper(pedaco, nil, true):match("^return {(.*)}$")
                    parar()
                end
                if #textos == G.math.ceil(n / PEDACO) then r = "return {" .. G.table.concat(textos, ",") .. "}" end
            end
            r = r or DataDumper(valor, nome, rapido, ...)
            parar()
            return r
        end
        s.SerializeWorldSession = function(...)
            parar(true)
            inteiro = inteiro + 1
            s.gravou = true
            SerializeWorldSession(...)
            inteiro = inteiro - 1
        end
        s.corrotina = coroutine.create(function() original(false, s.cb) end)
    end

    local function andar(s)
        local mundo = G.TheWorld
        local partes, dele = { mundo, mundo.net, mundo.shard }, {}
        local DataDumper, GetSaveRecord, SerializeUserSession, SerializeWorldSession = G.DataDumper, EntityScript.GetSaveRecord, G.SerializeUserSession, G.SerializeWorldSession
        G.DataDumper, EntityScript.GetSaveRecord, G.SerializeUserSession, G.SerializeWorldSession = s.DataDumper, s.GetSaveRecord, s.SerializeUserSession, s.SerializeWorldSession
        for i, p in pairs(partes) do
            dele[i] = rawget(p, "GetPersistData")
            rawset(p, "GetPersistData", s.GetPersistData(p))
        end
        dentro = true
        local certo, erro = coroutine.resume(s.corrotina)
        dentro = false
        G.DataDumper, EntityScript.GetSaveRecord, G.SerializeUserSession, G.SerializeWorldSession = DataDumper, GetSaveRecord, SerializeUserSession, SerializeWorldSession
        for i, p in pairs(partes) do rawset(p, "GetPersistData", dele[i]) end
        return certo, erro
    end

    local function medir(s, t0, parte)
        local t = clock() - t0
        s.ciclos, s.soma = s.ciclos + 1, s.soma + t
        if t > s.pior then s.pior, s.onde = t, parte end
    end

    -- Um ciclo de trabalho. Devolve true quando acabou.
    local function passo(s)
        local t0 = clock()
        if s.corrotina == nil then
            if not s.pressa and not adiantar(s) then
                medir(s, t0, "adiantar")
                return false
            end
            preparar(s)
            if not s.pressa then
                medir(s, t0, "adiantar")
                return false
            end
        end
        local parte = s.gravou and "gravar" or s.juntou and "escrever" or "juntar"
        local certo, erro = andar(s)
        if s.gravou then parte = "gravar" end
        medir(s, t0, parte)
        if not certo then
            atual = nil
            if s.gravou then
                if s.vigia ~= nil then s.vigia:Cancel() end
                G.error(erro, 0) -- como no jogo: já não é o nosso trabalho
            end
            print("[otimizador] salvar aos poucos falhou (" .. G.tostring(erro) .. "). Salvando do jeito normal.")
            original(false, s.cb)
            return true
        end
        return coroutine.status(s.corrotina) == "dead"
    end

    local function acabar(s)
        if s.vigia ~= nil then s.vigia:Cancel() end
        if atual == s then atual = nil end
        salvar.ultimo = { pior = s.pior * 1000, onde = s.onde, total = s.soma * 1000, ciclos = s.ciclos, pressa = s.pressa }
        print(("[otimizador] mundo salvo aos poucos: %.0f ms em %d ciclos, o mais longo com %.0f ms (%s)%s"):format(s.soma * 1000, s.ciclos, s.pior * 1000, s.onde, s.pressa and ", terminado às pressas" or ""))
    end

    local function terminar()
        local s = atual
        if s == nil or dentro then return end
        s.pressa, s.prazo = true, nil
        while atual == s and not passo(s) do end
        acabar(s)
    end

    G.SaveGame = function(parando, cb, ...)
        if dentro then return original(parando, cb, ...) end
        terminar()
        -- Sem ninguém conectado não há quem sinta a parada, e o jogo para de contar o tempo.
        if not ligado or parando or G.TheWorld == nil or not G.TheNet:GetIsServer() or #G.AllPlayers == 0 or G.TheNet:IsServerPaused() then return original(parando, cb, ...) end
        local s = { cb = cb, prontos = {}, ciclos = 0, soma = 0, pior = 0, onde = "?", prazo = clock() + PASSO }
        atual = s
        s.vigia = G.TheWorld:DoStaticPeriodicTask(0, function()
            if atual ~= s or dentro then return end
            s.prazo = clock() + PASSO
            if passo(s) then acabar(s) end
        end)
    end

    if not manter_ordem(terminar) then
        G.SaveGame = original
        return nil, "TheNet mudou"
    end
    return function(ligar)
        if not ligar then terminar() end
        ligado = ligar
    end
end

function salvar.salvar_sem_travar()
    if type(G.SaveGame) ~= "function" or type(G.SerializeWorldSession) ~= "function" then return nil, "SaveGame mudou" end
    if pedir("existe") == "sim" then return salvar_com_copia() end
    return salvar_aos_poucos()
end

return salvar
