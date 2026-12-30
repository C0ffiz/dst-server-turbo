-- Roda no servidor, uma vez na superfície e outra nas cavernas (são dois programas). Guarda o que cada jogador
-- escolheu, mede o servidor e atende o administrador. As otimizações e as medidas estão na tabela OTIMIZADOR (modmain.lua).
--
-- O jogo perde o valor "false" nos recados entre programas (chega nil). Por isso sim e não viajam como 1 e 0.
local json = require("json")

local NOME = "painel_servidor"
local INTERVALO = 2     -- segundos entre uma medida e outra
local ESPERA_SALVAR = 10
local LEVE = { "fabricacao", "setas", "umidade", "malbatroz", "camera" } -- no painel elas são uma opção só

local S = { versao = "?" }
local jogadores = {}    -- userid -> { quer = recebe as medidas, juntar = o que larga se junta em pilhas }
local soltos = {}       -- userid -> { item = true }: o que cada um largou com a junção em Não
local antes = nil       -- a leitura anterior
local salvou = nil

local function administrador(jogador)
    local c = TheNet:GetClientTableForUser(jogador.userid)
    return c ~= nil and c.admin == true
end

------------------------------------------------------------------
-- o que vale para todos
------------------------------------------------------------------

-- { juntar_itens = bool, leve = bool, salvar_sem_travar = bool }; o que não foi carregado fica de fora
local function opcoes()
    local e, r = OTIMIZADOR.estado(), {}
    r.juntar_itens, r.salvar_sem_travar = e.juntar_itens, e.salvar_sem_travar
    for _, nome in ipairs(LEVE) do
        if e[nome] ~= nil then r.leve = r.leve or e[nome] end
    end
    return r
end

local function aplicar(nome, ligar)
    if opcoes()[nome] == nil then return false end
    for _, parte in ipairs(nome == "leve" and LEVE or { nome }) do OTIMIZADOR.ligar(parte, ligar) end
    return true
end

------------------------------------------------------------------
-- respostas
------------------------------------------------------------------

local function mandar_estado(jogador)
    if jogadores[jogador.userid] == nil then return end
    SendModRPCToClient(GetClientModRPC(NOME, "estado"), jogador.userid, json.encode({
        versao = S.versao,
        admin = administrador(jogador),
        caverna = TheWorld:HasTag("cave"),
        opcoes = opcoes(),
        info = OTIMIZADOR.info,
    }))
end

-- Vários pedidos seguidos do mesmo jogador viram uma resposta só.
local function responder(jogador)
    if jogador.painel_resposta == nil then
        jogador.painel_resposta = jogador:DoStaticTaskInTime(.2, function()
            jogador.painel_resposta = nil
            mandar_estado(jogador)
        end)
    end
end

local function responder_a_todos()
    for _, jogador in ipairs(AllPlayers) do
        if jogadores[jogador.userid] ~= nil then responder(jogador) end
    end
end

------------------------------------------------------------------
-- medidas
------------------------------------------------------------------

-- As duas medidas: a do programa de fora, se houver, e a dos scripts. Cada uma é { quando e trabalho em segundos, pior em ms
-- desde a leitura anterior, memoria em MB, ciclo }.
local function ler()
    local fora, dentro = OTIMIZADOR.medida(), OTIMIZADOR.medida_dos_scripts()
    if fora ~= nil then fora.ciclo = GetTick() end
    return { fora = fora, dentro = dentro }
end

local function entre(a, b)
    if a == nil or b == nil then return nil end
    local tempo, ciclos, trabalho = b.quando - a.quando, b.ciclo - a.ciclo, b.trabalho - a.trabalho
    if tempo < INTERVALO / 2 or ciclos <= 0 then return nil end
    return { uso = trabalho / tempo, ms = trabalho * 1000 / ciclos, pior = b.pior, ritmo = ciclos * FRAMES / tempo, memoria = b.memoria }
end

local function medir()
    local quem = {}
    for id, j in pairs(jogadores) do
        if j.quer then quem[#quem + 1] = id end
    end
    if #quem == 0 or TheNet:IsServerPaused() then -- jogo pausado não é servidor lento
        antes = nil
        return
    end
    local a, b = antes, ler()
    antes = b
    if a == nil then return end
    -- O programa soma o trabalho entre um descanso e outro. Sem descanso nenhum ele marca zero, e aí vale a dos scripts.
    local fora, dentro = entre(a.fora, b.fora), entre(a.dentro, b.dentro)
    local m = fora or dentro
    if m == nil then return end
    if fora ~= nil and dentro ~= nil then
        for _, k in ipairs({ "uso", "ms", "pior" }) do m[k] = math.max(fora[k], dentro[k]) end
    end
    SendModRPCToClient(GetClientModRPC(NOME, "medida"), quem, math.clamp(m.uso, 0, 1), m.ms, m.pior, math.clamp(m.ritmo, 0, 1),
        m.memoria or 0, #AllPlayers) -- memória 0 = não dá para saber
end

------------------------------------------------------------------
-- pedidos dos jogadores. Tudo que chega aqui veio de fora: nada é usado sem conferir.
------------------------------------------------------------------

-- Quem passa para Sim quer juntar também o que já tinha largado.
local function liberar(id)
    for item in pairs(soltos[id] or {}) do
        if item:IsValid() and item.nao_juntar == id then
            item.nao_juntar = nil
            OTIMIZADOR.juntar(item)
        end
    end
    soltos[id] = nil
end

-- O jogador entrou ou mudou uma opção dele.
function S.ola(jogador, versao, quer, juntar)
    if type(jogador) ~= "table" or type(jogador.userid) ~= "string" or jogador.userid == "" then return end
    jogadores[jogador.userid] = { quer = quer == 1, juntar = juntar ~= 0 }
    if juntar ~= 0 then liberar(jogador.userid) end
    if quer == 1 and antes == nil then antes = ler() end
    responder(jogador)
end

-- O administrador ligou ou desligou algo para todos.
function S.todos(jogador, nome, ligar)
    if type(jogador) ~= "table" or type(nome) ~= "string" or ligar ~= 1 and ligar ~= 0 then return end
    if administrador(jogador) and aplicar(nome, ligar == 1) then
        print(string.format("[Painel] %s %s %s", tostring(jogador.name), ligar == 1 and "ligou" or "desligou", nome))
        SendModRPCToShard(GetShardModRPC(NOME, "todos"), nil, nome, ligar)
        responder_a_todos()
    else
        responder(jogador) -- devolve o que está valendo, para o menu dele voltar atrás
    end
end

-- A superfície e as cavernas são programas separados: uma repete o que mudou na outra.
function S.da_outra_parte(nome, ligar)
    if type(nome) == "string" and (ligar == 1 or ligar == 0) and aplicar(nome, ligar == 1) then responder_a_todos() end
end

function S.salvar(jogador)
    if type(jogador) ~= "table" or not administrador(jogador) then return end
    if salvou ~= nil and GetStaticTime() - salvou < ESPERA_SALVAR then return end
    salvou = GetStaticTime()
    print("[Painel] " .. tostring(jogador.name) .. " pediu para salvar")
    TheWorld:PushEvent("ms_save")
end

------------------------------------------------------------------

function S.jogador(jogador)
    -- O item avisa que caiu antes de o jogador avisar que largou; a junção só acontece um segundo depois.
    jogador:ListenForEvent("dropitem", function(_, dados)
        local item, j = dados ~= nil and dados.item or nil, jogadores[jogador.userid]
        if item == nil then return end
        item.nao_juntar = nil
        if j ~= nil and not j.juntar then
            local id = jogador.userid
            item.nao_juntar = id
            soltos[id] = soltos[id] or setmetatable({}, { __mode = "k" }) -- não segura na memória o item que sumiu
            soltos[id][item] = true
        end
    end)
end

function S.comecar()
    TheWorld:ListenForEvent("ms_playerleft", function(_, jogador)
        if jogador ~= nil and jogador.userid ~= nil then jogadores[jogador.userid] = nil end
    end)
    TheWorld:DoStaticPeriodicTask(INTERVALO, medir)
end

return S
