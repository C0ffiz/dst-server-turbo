-- Mod único do servidor: as otimizações, o medidor e o menu de cada jogador.
--   partes/turbo.lua    contas que o jogo repete sem precisar      partes/itens.lua   junta itens iguais no chão
--   partes/salvar.lua   salvar sem travar                          partes/medidor.lua a carga, sem programa de fora
--   modservercreationmain.lua, na tela de abrir o mundo: quantas atualizações por segundo
--   scripts/painel_servidor/: servidor.lua (escolhas de cada um, medidas, pedidos do administrador), cliente.lua (as opções
--   do jogador e a conversa com o servidor), icone.lua, tela.lua, textos.lua, soltar.lua (o personagem não fica
--   preso pegando o que já sumiu) e proteger.lua (um erro nosso nunca fecha o jogo)
-- No servidor do autor, o otimizador.py escreve em data/otimizador/ligadas.lua o que fica ligado: fora da pasta de mods, porque
-- o jogo só deixa ler arquivos de mods ligados. Nos outros valem as opções do mod, e ele descobre sozinho o que vem de fora:
-- o pacote de pacote/ (salvar sem travar e páginas grandes) e o StarveJIT (motor).
-- Para comparar na hora, no console:  OTIMIZADOR.lista()  ou  OTIMIZADOR.ligar("fabricacao", false)
local G = GLOBAL

-- A cópia da Oficina e a local ligadas juntas fariam tudo em dobro: só a primeira trabalha.
if G.rawget(G, "OTIMIZADOR_MOD") ~= nil then
    print("[otimizador] já há outra cópia ligada: " .. G.OTIMIZADOR_MOD)
    return
end
G.rawset(G, "OTIMIZADOR_MOD", modname)

Assets = { Asset("ATLAS", "images/painel_servidor.xml"), Asset("IMAGE", "images/painel_servidor.tex") }

local no_servidor = G.TheNet:GetIsServer()
local com_menu = true

------------------------------------------------------------------
-- otimizações
------------------------------------------------------------------

local function ler(caminho)
    local f = G.kleiloadlua(caminho)
    if type(f) ~= "function" then return nil end
    G.setfenv(f, env)
    local ok, r = G.pcall(f)
    return ok and r or nil
end

if no_servidor then
    local escolhas = ler("otimizador/ligadas.lua")
    local ligadas = escolhas
    if ligadas == nil then -- servidor de outra pessoa: valem as opções do mod. Salvar sem travar só carrega com o pacote
        local leve = GetModConfigData("LEVE") ~= false
        ligadas = { fabricacao = leve, setas = leve, umidade = leve, malbatroz = leve, camera = leve, juntar_itens = GetModConfigData("JUNTAR") == true, salvar_sem_travar = true }
    end
    com_menu = escolhas == nil or escolhas.painel == true

    local partes = {}
    for _, arquivo in ipairs({ "turbo", "itens", "salvar" }) do
        for nome, criar in pairs(ler(MODROOT .. "partes/" .. arquivo .. ".lua") or {}) do
            local ok, chave, motivo = G.pcall(criar)
            if ok and type(chave) == "function" then
                partes[nome] = { chave = chave, ligada = false }
            else
                print("[otimizador] " .. nome .. " não foi carregada: " .. tostring(ok and motivo or chave))
            end
        end
    end

    local O = {}
    function O.ligar(nome, ligar)
        local p = partes[nome]
        if p == nil then return "não existe: " .. tostring(nome) end
        ligar = ligar ~= false
        if p.ligada ~= ligar then
            p.chave(ligar)
            p.ligada = ligar
        end
        return nome .. (ligar and " ligada" or " desligada")
    end
    function O.lista()
        local s = {}
        for nome, p in pairs(partes) do s[#s + 1] = nome .. "=" .. (p.ligada and "sim" or "nao") end
        table.sort(s)
        return table.concat(s, " ")
    end
    -- tenta de novo juntar um item que já está no chão
    function O.juntar(item)
        if JUNTAR ~= nil then JUNTAR(item) end
    end
    -- o que está ligado, por nome
    function O.estado()
        local e = {}
        for nome, p in pairs(partes) do e[nome] = p.ligada end
        return e
    end
    -- Medidas do programa: relógio e trabalho em segundos, pior ciclo em ms desde a última pergunta, memória em MB. O
    -- relógio vem daqui porque o do jogo, no Linux, conta tempo de processador. Sem o programa devolve nil.
    local function perguntar(o)
        local f = G.io.open(MODROOT .. "otm." .. o, "r")
        if f == nil then return nil end
        local s = f:read("*a")
        f:close()
        return s
    end
    function O.medida()
        local s = perguntar("medida")
        local quando, trabalho, pior, memoria = (s or ""):match("^(%d+) (%d+) (%d+) (%d+)$")
        if quando == nil then return nil end
        return { quando = G.tonumber(quando) / 1000000, trabalho = G.tonumber(trabalho) / 1000000, pior = G.tonumber(pior) / 1000, memoria = G.tonumber(memoria) }
    end
    -- o mesmo, medido só com os scripts: funciona em qualquer servidor, mas não vê a memória
    local medidor = com_menu and ler(MODROOT .. "partes/medidor.lua") or nil
    if medidor ~= nil then AddSimPostInit(medidor.instalar) end
    function O.medida_dos_scripts() return medidor ~= nil and medidor.ler() or nil end
    -- O que só muda com reinício. sistema = "linux", "windows" ou nada; motor = versão do StarveJIT que está rodando, ou "";
    -- metade = as DLLs que não deixam o motor ligar inteiro; memoria = dá para medir; rede = envios por segundo.
    local starvejit, sistema, info = G.rawget(G, "starvejit"), G.tostring(G.PLATFORM), ligadas.info or {}
    if G.type(starvejit) ~= "table" then starvejit = nil end
    -- Com certas DLLs de outros mods na pasta do jogo, o motor liga só a metade dos scripts. Ele diz quais são.
    local conflito = starvejit ~= nil and starvejit.conflict_dlls or nil
    local _, rede = G.pcall(function() return G.tonumber((G.TheSim:GetSetting("network", "tick_rate"))) end)
    O.info = {
        sistema = sistema:find("LINUX") and "linux" or sistema:find("WIN32") and "windows" or nil,
        motor = starvejit ~= nil and G.tostring(starvejit.version):match("%d[%d%.]*") or "",
        metade = G.type(conflito) == "string" and conflito ~= "" and conflito or nil,
        aos_poucos = perguntar("existe") ~= "sim",
        paginas = info.paginas == true or perguntar("paginas") == "sim",
        medidor = info.medidor == true or medidor ~= nil,
        memoria = O.medida() ~= nil,
        rede = G.type(rede) == "number" and rede or info.rede or 15, -- 15 é o que o jogo usa sozinho
        cliente = GetModConfigData("CLIENTE") ~= false, -- contar do mod de cliente a quem não tem
    }
    function O.prova() return PROVA_SALVAR ~= nil and PROVA_SALVAR() or "o salvar_sem_travar não está carregado" end
    for nome in pairs(partes) do
        if ligadas[nome] == true then O.ligar(nome, true) end
    end
    G.rawset(G, "OTIMIZADOR", O)
    print("[otimizador] " .. O.lista() .. " menu=" .. (com_menu and "sim" or "nao"))
end

------------------------------------------------------------------
-- medidor e menu
------------------------------------------------------------------

local NOME = "painel_servidor"
local servidor = no_servidor and com_menu and G.require(NOME .. "/servidor") or nil
local cliente = not G.TheNet:IsDedicated() and G.require(NOME .. "/cliente") or nil

-- Um erro daqui não pode derrubar o jogo de ninguém: escreve no registro e segue.
local function seguro(parte, nome, ...)
    if parte == nil then return end
    local args, n = { ... }, G.select("#", ...)
    local ok, erro = G.xpcall(function() parte[nome](G.unpack(args, 1, n)) end, G.debug.traceback)
    if not ok then print("[Painel] ERRO em " .. nome .. ": " .. G.tostring(erro)) end
end

-- O jogo numera os pedidos pela ordem em que são registrados: os dois lados registram todos, nesta ordem.
for _, nome in G.ipairs({ "ola", "todos", "salvar" }) do
    AddModRPCHandler(NOME, nome, function(...) seguro(servidor, nome, ...) end)
end
for _, nome in G.ipairs({ "estado", "medida" }) do
    AddClientModRPCHandler(NOME, nome, function(...) seguro(cliente, nome, ...) end)
end
AddShardModRPCHandler(NOME, "todos", function(parte, ...) seguro(servidor, "da_outra_parte", ...) end)

if servidor ~= nil then
    servidor.versao = modinfo.version
    AddPlayerPostInit(function(jogador) seguro(servidor, "jogador", jogador) end)
    AddSimPostInit(function() seguro(servidor, "comecar") end)
end

if cliente ~= nil then
    cliente.versao = modinfo.version
    AddComponentPostInit("colourcube", function(_, mundo) seguro(cliente, "preparar", mundo) end) -- o mundo está nascendo
    AddClassPostConstruct("widgets/controls", function(controles) seguro(cliente, "entrar", controles) end)
    AddStategraphPostInit("wilson_client", function(sg) G.pcall(function() G.require(NOME .. "/soltar")(sg) end) end)
    -- Para quem joga com controle, ou perdeu o ícone de vista.
    AddUserCommand("painel", {
        aliases = { "panel" },
        prettyname = function() return cliente.textos.titulo end,
        desc = function() return cliente.textos.comando end,
        permission = G.COMMAND_PERMISSION.USER,
        slash = true,
        usermenu = false,
        servermenu = true,
        params = {},
        vote = false,
        localfn = function() seguro(cliente, "abrir") end,
    })
end

------------------------------------------------------------------
-- versão nova
------------------------------------------------------------------

-- O jogo só acompanha as versões dos mods enviados pelo programa da Klei, e este foi enviado de outro jeito: sem isto, a versão
-- nova só viria quando a Steam percebesse. Quem hospeda pelo próprio jogo pergunta a ela ao sair do mundo, quando ninguém mais
-- usa estes arquivos; se não houver versão nova, nada é baixado. O servidor dedicado já busca cada mod pelo número ao abrir.
if not G.TheNet:IsDedicated() then
    local hospeda, sair = false, G.StartNextInstance
    AddSimPostInit(function() hospeda = G.TheWorld ~= nil and (G.TheNet:GetIsHosting() or G.TheNet:GetIsServer()) end)
    G.StartNextInstance = function(...)
        -- com parâmetros é trocar de parte do mundo ou recarregá-lo: ele continua aberto
        if hospeda and (...) == nil and G.IsWorkshopMod(modname) then G.pcall(function() G.TheSim:UpdateWorkshopMod(modname) end) end
        return sair(...)
    end
end
