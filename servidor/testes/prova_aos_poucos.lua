-- Prova do salvamento aos poucos, como modmain de um mod de teste com prioridade maior que a do otimizador, num servidor local.
-- No instante em que ele acaba de juntar, faz também um salvamento inteiro do jogo original e compara os dois, valor por valor.
local G = GLOBAL
local pairs, type, clock = G.pairs, G.type, G.os.clock
local SaveGame0, DataDumper0, GetSaveRecord0 = G.SaveGame, G.DataDumper, G.EntityScript.GetSaveRecord
local gravar0, usuario0 = G.SerializeWorldSession, G.SerializeUserSession
local natural, comparar, estragar, falhas, mexer = nil, false, nil, 0, true
local function diz(s) print("PROVA " .. s) end

local parar, meu_texto = G.coroutine.yield, nil
G.coroutine.yield = function(...)
    if comparar and natural == nil and G.DataDumper ~= meu_texto then -- só o otimizador troca o DataDumper; o jogo tem outras corrotinas
        local a, b, c, d = G.DataDumper, G.EntityScript.GetSaveRecord, G.SerializeUserSession, G.SerializeWorldSession
        G.DataDumper, G.EntityScript.GetSaveRecord, G.SerializeUserSession = DataDumper0, GetSaveRecord0, function() end
        G.SerializeWorldSession = function(dados, id, cb, meta) natural = { dados = dados, meta = meta } end
        local mundo = G.TheWorld
        local g = {}
        for i, p in pairs({ mundo, mundo.net, mundo.shard }) do g[p] = G.rawget(p, "GetPersistData") G.rawset(p, "GetPersistData", nil) end
        SaveGame0(false, nil)
        for p, f in pairs(g) do G.rawset(p, "GetPersistData", f) end
        G.DataDumper, G.EntityScript.GetSaveRecord, G.SerializeUserSession, G.SerializeWorldSession = a, b, c, d
    end
    return parar(...)
end
meu_texto = function(...)
    if estragar ~= nil then
        estragar = estragar - 1
        if estragar <= 0 then estragar = nil G.error("falha de proposito") end
    end
    return DataDumper0(...)
end
G.DataDumper = meu_texto

local tipos, tempos, valores
local function diferenca(caminho, a, b)
    if type(a) == "table" and type(b) == "table" then
        for k, v in pairs(a) do diferenca(caminho .. "." .. G.tostring(k), v, b[k]) end
        for k, v in pairs(b) do if a[k] == nil then diferenca(caminho .. "." .. G.tostring(k), nil, v) end end
        return
    end
    valores = valores + 1
    if a == b then return end
    if type(a) == "number" and type(b) == "number" and G.math.abs(a - b) <= 4 then tempos = tempos + 1 return end
    local c = caminho:gsub("%.%d+", ".#")
    if tipos[c] == nil then tipos[c] = { 0, G.tostring(a):sub(1, 40), G.tostring(b):sub(1, 40), caminho } end
    tipos[c][1] = tipos[c][1] + 1
end
G.SerializeWorldSession = function(dados, id, cb, meta)
    if natural ~= nil then
        tipos, tempos, valores = {}, 0, 0
        local function abrir(s) return G.assert(G.loadstring(s))() end
        for k, v in pairs(natural.dados) do
            if k == "ents" then
                for p, s in pairs(v) do diferenca("ents." .. p, abrir(s), dados.ents[p] and abrir(dados.ents[p])) end
                for p in pairs(dados.ents) do if v[p] == nil then diferenca("ents." .. p, nil, true) end end
            else
                diferenca(k, abrir(v), dados[k] and abrir(dados[k]))
            end
        end
        diferenca("meta", abrir(natural.meta), abrir(meta))
        local n = 0
        for c, d in pairs(tipos) do n = n + 1 if n <= 15 then diz(("DIF %dx %s: %s | %s (%s)"):format(d[1], c, d[2], d[3], d[4])) end end
        diz(("comparados %d valores, %d tipos de diferenca, %d tempos com ate 4 s de diferenca"):format(valores, n, tempos))
        if n > 0 then falhas = falhas + 1 end
        natural, comparar = nil, false
    end
    return gravar0(dados, id, cb, meta)
end

AddSimPostInit(function()
    local W = G.TheWorld
    if W == nil then return end
    local function contar() local n = 0 for _, v in pairs(G.Ents) do if v.persists and v.prefab ~= nil and v.Transform ~= nil and v.entity:GetParent() == nil then n = n + 1 end end return n end
    diz("mundo aberto com " .. contar() .. " coisas, salvamento " .. G.TheNet:GetCurrentSnapshot())
    local bonecos = {}
    W:DoStaticTaskInTime(4, function()
        local x, y, z = W.components.playerspawner:GetAnySpawnPoint()
        for i = 1, 3 do
            local p = G.SpawnPrefab("wilson")
            p.Transform:SetPosition(x + i * 3, 0, z)
            if p.components.health then p.components.health:SetInvincible(true) end
            bonecos[i] = p
        end
        diz("jogadores " .. #G.AllPlayers)
    end)
    -- gente andando, itens caindo, árvores sendo cortadas e bichos nascendo o tempo todo
    W:DoStaticPeriodicTask(.2, function()
        if not mexer or bonecos[1] == nil then return end
        for _, p in G.ipairs(bonecos) do
            local x, _, z = p.Transform:GetWorldPosition()
            p.Transform:SetPosition(x + G.math.random() * 6 - 3, 0, z + G.math.random() * 6 - 3)
            local e = G.TheSim:FindEntities(x, 0, z, 20)
            local a = e[G.math.random(#e)]
            if a ~= nil and a.components ~= nil and a.components.workable ~= nil and a.components.workable:CanBeWorked() then a.components.workable:WorkedBy(p, 1) end
            local i = G.SpawnPrefab(({ "log", "cutgrass", "spider", "backpack" })[G.math.random(4)])
            if i then i.Transform:SetPosition(x, 0, z) if i.components.inventoryitem and i.prefab ~= "backpack" and p.components.inventory then p.components.inventory:GiveItem(i) end end
        end
    end)
    local prontos = 0
    local function salvar(nome, depois)
        local antes, t0 = G.TheNet:GetCurrentSnapshot(), clock()
        G.SaveGame(false, function()
            prontos = prontos + 1
            diz(("%s: ok, salvamento %d > %d, %.1f s"):format(nome, antes, G.TheNet:GetCurrentSnapshot(), clock() - t0))
        end)
        if depois then depois() end
    end
    local em = 8
    local function agendar(f, espera) W:DoStaticTaskInTime(em, f) em = em + (espera or 4) end
    for i = 1, 3 do agendar(function() comparar = true salvar("comparado " .. i) end, 6) end
    agendar(function() salvar("sem comparar") end)
    agendar(function() salvar("interrompido", function() W:DoStaticTaskInTime(.3, function() G.TheNet:GetCurrentSnapshot() diz("interrompido por outro pedido, prontos " .. prontos) end) end) end)
    agendar(function() salvar("dois seguidos, 1") salvar("dois seguidos, 2") end, 5)
    agendar(function() estragar = 60 salvar("com falha no meio do texto") end)
    agendar(function() estragar = 1 salvar("com falha logo no comeco") end)
    agendar(function() mexer = false comparar = true salvar("ultimo") end, 5)
    agendar(function() diz(("ACABOU prontos %d de 10, falhas %d, %d coisas"):format(prontos, falhas, contar())) end)
end)
