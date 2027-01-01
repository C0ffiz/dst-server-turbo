-- Juntar itens do chão, com quem recolhe rápido por perto: o que fica, o que some, e quando. E o personagem que foi pegar o que
-- sumiu. Os itens são de mentira; o tempo de queda e o Action Queue foram vistos no jogo de verdade.
local mundo, jogadores, relogio, tarefas = {}, {}, 0, {}

local function dist2(a, x, z) return (a.x - x) ^ 2 + (a.z - z) ^ 2 end

local function item(nome, x, z, n, o)
    o = o or {}
    local it = { prefab = nome, x = x, z = z, vale = true, nao_juntar = o.nao_juntar }
    it.Transform = { GetWorldPosition = function() return it.x, 0, it.z end }
    function it:IsValid() return self.vale end
    function it:IsInLimbo() return false end
    function it:GetDistanceSqToPoint(px, _, pz) return dist2(self, px, pz) end
    function it:DoTaskInTime(t, fn, ...)
        local tarefa = { quando = relogio + t, fn = fn, args = { ... }, de = self }
        function tarefa:Cancel() self.fn = nil end
        tarefas[#tarefas + 1] = tarefa
        return tarefa
    end
    local pilha = { n = n or 1, max = o.max or 40 }
    function pilha:IsFull() return self.n >= self.max end
    function pilha:IsStack() return self.n > 1 end
    function pilha:CanStackWith(outro) return outro.prefab == nome end
    function pilha:Put(outro)
        assert(outro ~= it and outro.vale)
        local cabe = math.min(self.max - self.n, outro.components.stackable.n)
        self.n, outro.components.stackable.n = self.n + cabe, outro.components.stackable.n - cabe
        if outro.components.stackable.n == 0 then outro.vale = false end
    end
    it.components = { stackable = pilha, inventoryitem = { is_landed = o.no_ar ~= true, canbepickedup = true, IsHeld = function() return false end } }
    mundo[#mundo + 1] = it
    return it
end

local function passar(t)
    local fim = relogio + t
    while true do
        local qual
        for i, tarefa in ipairs(tarefas) do
            if tarefa.fn ~= nil and tarefa.quando <= fim and (qual == nil or tarefa.quando < tarefas[qual].quando) then qual = i end
        end
        if qual == nil then break end
        local tarefa = table.remove(tarefas, qual)
        relogio = tarefa.quando
        if tarefa.de.vale then tarefa.fn(tarefa.de, unpack(tarefa.args)) end
    end
    relogio = fim
end

local caiu
local function carregar()
    local ambiente = setmetatable({ GLOBAL = { AllPlayers = jogadores, GetTime = function() return relogio end, TheSim = { FindEntities = function(_, x, _, z, raio)
        local r = {}
        for _, it in ipairs(mundo) do if it.vale and dist2(it, x, z) <= raio * raio then r[#r + 1] = it end end
        table.sort(r, function(a, b) return dist2(a, x, z) < dist2(b, x, z) end)
        return r
    end } }, AddComponentPostInit = function() end }, { __index = _G })
    local f = assert(loadstring(HOST.read("../mods/otimizador-servidor/partes/itens.lua"), "itens.lua"))
    setfenv(f, ambiente)
    f().juntar_itens()(true)
    caiu = ambiente.JUNTAR
end

local function limpar() mundo, tarefas = {}, {} while #jogadores > 0 do table.remove(jogadores) end end
local function jogador(x, z)
    local j = { x = x, z = z, GetDistanceSqToPoint = function(s, px, _, pz) return dist2(s, px, pz) end, GetBufferedAction = function(s) return s.acao end }
    jogadores[#jogadores + 1] = j
    return j
end
local function vivos() local n, t = 0, 0 for _, it in ipairs(mundo) do if it.vale then n, t = n + 1, t + it.components.stackable.n end end return n .. " de " .. t end

carregar()

T.test("o que nasce junto já cai como uma pilha só, mesmo no ar", function()
    limpar() jogador(0, 0)
    local a, b, c, pinha = item("log", 3, 0, 1, { no_ar = true }), item("log", 2.9, 0, 1, { no_ar = true }), item("log", 3.1, 0, 1, { no_ar = true }), item("pinecone", 3, 0)
    local antigo = item("log", 3, 1, 5)
    for _, it in ipairs({ a, b, c, pinha }) do caiu(it) end
    passar(0)
    T.eq(b.components.stackable.n, 3, "não juntou na hora") T.eq(a.vale or c.vale, false) T.eq(pinha.vale, true)
    T.eq(antigo.components.stackable.n, 5, "a que já estava ali espera eles pousarem")
    b.components.inventoryitem.is_landed = true
    passar(.6)
    T.eq(antigo.components.stackable.n, 8)
end)

T.test("o que cai separado vira uma pilha só em meio segundo, e fica o mais perto do jogador", function()
    limpar() jogador(0, 0)
    local longe, perto, meio = item("log", 5.5, 0), item("log", 2, 0), item("log", 4, 2)
    for _, it in ipairs(mundo) do caiu(it) end
    passar(.45)
    T.eq(vivos(), "3 de 3", "cedo demais: ainda estão caindo")
    passar(.1)
    T.eq(vivos(), "1 de 3") T.eq(perto.vale, true, "sumiu justo o que o jogador ia pegar")
end)

T.test("o que já tem quem pegue não some, mesmo longe", function()
    limpar() local j = jogador(0, 0)
    local a, b, c = item("log", 1, 0), item("log", 4, 0), item("log", 2, 2)
    for _, it in ipairs(mundo) do caiu(it) end
    j.acao = { target = b }
    passar(.6)
    T.eq(vivos(), "1 de 3") T.eq(b.vale, true)
end)

T.test("dois jogadores pegando dois itens: nenhum dos dois some", function()
    limpar()
    local a, b, c = item("log", 1, 0), item("log", 2, 0), item("log", 3, 0)
    jogador(0, 0).acao, jogador(4, 0).acao = { target = a }, { target = b }
    for _, it in ipairs(mundo) do caiu(it) end
    passar(.6)
    T.eq(a.vale and b.vale, true) T.eq(c.vale, false)
    T.eq(vivos(), "2 de 3")
end)

T.test("a pilha que já estava no chão não sai do lugar", function()
    limpar() jogador(0, 0)
    local velha, novo = item("log", 3, 0, 12), item("log", 1, 0)
    caiu(novo)
    passar(.6)
    T.eq(velha.vale, true) T.eq(velha.components.stackable.n, 13)
end)

T.test("quem pousa atrasado entra na pilha já formada", function()
    limpar() jogador(0, 0)
    local a, b = item("log", 2, 0), item("log", 3, 0)
    caiu(a) caiu(b)
    passar(.2)
    local tarde = item("log", 1, 0, 1, { no_ar = true })
    caiu(tarde)
    passar(.7)
    T.eq(a.components.stackable.n, 2) T.eq(tarde.vale, true, "juntou no ar o que não nasceu junto")
    tarde.components.inventoryitem.is_landed = true
    passar(.2)
    T.eq(vivos(), "1 de 3") T.eq(a.vale, true, "a pilha pulou para o atrasado")
end)

T.test("pilha cheia: a sobra vai para outra; e quem pediu para não juntar fica de fora", function()
    limpar() jogador(0, 0)
    local quase, outra, solto = item("log", 1, 0, 39), item("log", 3, 0, 5), item("log", 1.5, 0, 4)
    local dele = item("log", 2, 0, 1, { nao_juntar = "KU_1" })
    caiu(solto) caiu(dele)
    passar(.6)
    T.eq(quase.components.stackable.n, 40) T.eq(outra.components.stackable.n, 8) T.eq(solto.vale, false) T.eq(dele.vale, true)
end)

T.test("foi pegar e sumiu: o personagem é solto logo, e não some nada do que o jogo fazia", function()
    local soltar = assert(loadstring(HOST.read("../mods/otimizador-servidor/scripts/painel_servidor/soltar.lua"), "soltar.lua"))()
    local chamadas = 0
    local estado = { onupdate = function() chamadas = chamadas + 1 end }
    local sg = { states = { doshortaction = estado } }
    soltar(sg)
    local unico = estado.onupdate
    local acoes = rawget(_G, "ACTIONS")
    if acoes == nil then rawset(_G, "ACTIONS", { PICKUP = {}, CHOP = {} }) end
    soltar(sg)
    T.eq(estado.onupdate, unico, "os dois mods ligados mexeram duas vezes")
    local agora, de_verdade = 10, GetTime
    GetTime = function() return agora end
    local alvo = { vale = true, IsValid = function(s) return s.vale end }
    local inst = { sg = { currentstate = estado, statemem = {} }, bufferedaction = { action = ACTIONS.PICKUP, target = alvo } }
    function inst:ClearBufferedAction() self.bufferedaction = nil end
    estado.onupdate(inst)
    agora = 11 estado.onupdate(inst)
    T.ok(inst.bufferedaction ~= nil, "soltou com o item ali")
    alvo.vale = false
    estado.onupdate(inst) agora = 11.1 estado.onupdate(inst)
    T.ok(inst.bufferedaction ~= nil, "não deu tempo de o servidor contar que pegou")
    agora = 11.25 estado.onupdate(inst)
    T.eq(inst.bufferedaction, nil, "continuou preso")
    T.eq(chamadas, 5)
    inst.bufferedaction = { action = ACTIONS.CHOP, target = alvo }
    agora = 20 estado.onupdate(inst) agora = 21 estado.onupdate(inst)
    T.ok(inst.bufferedaction ~= nil, "só vale para pegar")
    GetTime = de_verdade
    rawset(_G, "ACTIONS", acoes)
end)
