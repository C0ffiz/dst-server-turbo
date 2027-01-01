-- Roda no jogo de cada um. As opções do jogador ficam no PC dele e vão ao servidor sempre que ele entra: assim valem
-- também nas cavernas, que são outro programa.
local json = require("json")
local T = require("painel_servidor/textos")
local graficos = require("painel_servidor/graficos")
local reconectar = require("painel_servidor/reconectar")

local NOME = "painel_servidor"
local PADRAO = { medidor = 1, avisar = false, juntar = true, tamanho = 2, viu_guia = false } -- x e y só existem depois que ele arrasta o ícone
local SEGUIDAS = 3              -- medidas ruins seguidas para avisar
local DESCANSO = 120            -- segundos entre um aviso e outro
local TRAVA = 700               -- ms parado que merece aviso
local GUIA = "https://github.com/C0ffiz/dst-server-turbo/blob/main/docs/install/%s.md#%s" -- fixo aqui: o servidor não escolhe a página

local MOD_CLIENTE = "https://steamcommunity.com/sharedfiles/filedetails/?id=3867550758"
local MOTOR_CLIENTE = "https://github.com/C0ffiz/dst-client-turbo#accelerated-engine"

local C = { textos = T, graficos = graficos, reconectar = reconectar, versao = "?", opcoes = {}, srv = nil, m = nil, icone = nil, tela = nil, fps = nil }

------------------------------------------------------------------
-- opções do jogador
------------------------------------------------------------------

for nome, valor in pairs(PADRAO) do C.opcoes[nome] = valor end
C.opcoes.graficos = graficos.opcoes

TheSim:GetPersistentString(NOME, function(ok, texto)
    if not ok or type(texto) ~= "string" or texto == "" then return end
    local certo, salvas = pcall(json.decode, texto)
    if not certo or type(salvas) ~= "table" then return end
    for nome, valor in pairs(PADRAO) do
        if type(salvas[nome]) == type(valor) then C.opcoes[nome] = salvas[nome] end
    end
    C.opcoes.medidor, C.opcoes.tamanho = math.clamp(C.opcoes.medidor, 0, 2), math.clamp(C.opcoes.tamanho, 1, 3)
    if type(salvas.x) == "number" and type(salvas.y) == "number" then C.opcoes.x, C.opcoes.y = salvas.x, salvas.y end
    graficos.ler(salvas.graficos)
end)

function C.guardar()
    TheSim:SetPersistentString(NOME, json.encode(C.opcoes), false)
end

function C.mudar(nome, valor)
    if C.opcoes[nome] == valor then return end
    C.opcoes[nome] = valor
    C.guardar()
    if nome ~= "tamanho" then C.falar() end
    C.redesenhar()
end

-- Os filtros de tela entram com o mundo ainda nascendo, para saber tudo o que o jogo pediu desde o começo.
function C.preparar(mundo)
    graficos.preparar(mundo)
end

function C.mudar_grafico(nome, valor)
    graficos.mudar(nome, valor)
    C.guardar()
end

function C.escolher_preset(nome)
    graficos.escolher_preset(nome)
    C.guardar()
end

-- a mesma opção do menu do jogo
function C.compensar_atraso(ligar)
    Profile:SetMovementPredictionEnabled(ligar)
    Profile:Save()
    if ThePlayer ~= nil and ThePlayer.EnableMovementPrediction ~= nil then ThePlayer:EnableMovementPrediction(ligar) end
end

reconectar.ligar()

function C.redesenhar()
    if C.icone ~= nil and C.icone.inst:IsValid() then C.icone:Atualizar() end
end

------------------------------------------------------------------
-- o que está ligado no servidor, e o que falta
------------------------------------------------------------------

-- { nome = texto, ligada, falta, valor = o que escrever no lugar de Ligado, meia = ligada pela metade }, na ordem da tela. falta = vem num programa à parte que não está lá. Só o administrador vê
-- as que faltam, e só as que existem para o sistema do servidor: os outros não podem fazer nada.
function C.otimizacoes()
    local info, op, r = C.srv.info or {}, C.srv.opcoes, {}
    local function de_fora(nome, existe, ligada, sistema, valor)
        if existe or C.srv.admin and sistema then r[#r + 1] = { nome = nome, ligada = existe and ligada, falta = not existe, valor = existe and ligada and valor or nil } end
    end
    local motor, linux = info.motor ~= nil and info.motor ~= "", info.sistema == "linux"
    de_fora("motor", motor, true, linux or info.sistema == "windows", info.metade ~= nil and T.so_scripts or nil)
    if motor and info.metade ~= nil then r[#r].meia = true end
    de_fora("paginas", info.paginas == true, true, linux)
    de_fora("salvar", op.salvar_sem_travar ~= nil, op.salvar_sem_travar == true, linux, info.aos_poucos and T.aos_poucos or nil)
    r[#r + 1] = { nome = "leve", ligada = op.leve == true }
    r[#r + 1] = { nome = "juntar_todos", ligada = op.juntar_itens == true }
    return r
end

function C.falta()
    for _, o in ipairs(C.otimizacoes()) do
        if o.falta then return true end
    end
    return false
end

function C.guia()
    return string.format(GUIA, T.idioma, C.srv.info.sistema)
end

-- O nosso mod de cliente, que é opcional e cada um instala no próprio PC (dst-client-turbo). Os dois rodam no mesmo programa:
-- basta olhar se ele está lá. Com os dois, há um menu só, este, e a página dele entra aqui.
-- São duas peças, cada uma num lugar: o mod, na Oficina, e o motor acelerado, no GitHub. Um não traz o outro.
C.pagina_do_mod, C.pagina_do_motor = MOD_CLIENTE, MOTOR_CLIENTE

-- o motor acelerado neste PC: "nada", "metade" (e por causa de quais DLLs) ou "inteiro". Só existe para o jogo no Windows.
function C.meu_motor()
    local m = rawget(_G, "starvejit")
    if type(m) ~= "table" then return PLATFORM:find("WIN32") ~= nil and "nada" or nil end
    local outras = m.conflict_dlls
    if type(outras) == "string" and outras ~= "" then return "metade", outras end
    return "inteiro"
end

function C.mod_cliente()
    local m = rawget(_G, "CLIENT_TURBO")
    return type(m) == "table" and m or nil
end

function C.sugerir_cliente() return C.mod_cliente() == nil and (C.srv.info or {}).cliente == true end

function C.meu_pc()
    local m = C.mod_cliente()
    return m ~= nil and type(m.pagina) == "table" and m.pagina or nil
end

function C.abas()
    local r = { "mim", "mundo", "tela", "mods" }
    if C.meu_pc() ~= nil then r[#r + 1] = "meu_pc" end
    r[#r + 1] = "servidor"
    if C.srv.admin then r[#r + 1] = "todos" end
    return r
end

-- Uma vez só, para quem administra: sem isto ele nunca saberia que há mais para ligar.
local function contar_do_guia()
    if C.opcoes.viu_guia or not C.falta() then return end
    C.opcoes.viu_guia = true
    C.guardar()
    C.avisar_no_chat(string.format(T.aviso_ativar, T.aba_servidor, T.como_ativar))
end

------------------------------------------------------------------
-- conversa com o servidor
------------------------------------------------------------------

function C.quer_medidas()
    return C.opcoes.medidor > 0 or C.opcoes.avisar or C.tela ~= nil
end

-- Diz ao servidor quem somos e o que escolhemos. Ele responde com "estado". Sim e não vão como 1 e 0 (ver servidor.lua).
function C.falar()
    if ThePlayer == nil then return end -- saindo do mundo
    local quer = C.quer_medidas()
    if not quer then C.m = nil end
    SendModRPCToServer(GetModRPC(NOME, "ola"), C.versao, quer and 1 or 0, C.opcoes.juntar and 1 or 0)
end

function C.pedir_para_todos(nome, ligar)
    SendModRPCToServer(GetModRPC(NOME, "todos"), nome, ligar and 1 or 0)
end

function C.salvar_agora()
    SendModRPCToServer(GetModRPC(NOME, "salvar"))
    C.avisar_no_chat(T.salvando)
end

-- O HUD acabou de ser criado: entrou no mundo, trocou de personagem, ou passou para as cavernas.
function C.entrar(controles)
    C.controles, C.icone, C.srv, C.m = controles, nil, nil, nil
    local restam = 4
    local function chamar()
        if C.controles == controles and C.srv == nil and restam > 0 then
            restam = restam - 1
            C.falar()
            controles.inst:DoTaskInTime(5, chamar)
        end
    end
    controles.inst:DoTaskInTime(1, chamar) -- nos primeiros instantes o jogo ainda não manda pedidos
end

-- Resposta do servidor. Só agora o ícone aparece e os gráficos escolhidos valem: o dono pode ter desligado o menu.
function C.estado(texto)
    local certo, srv = pcall(json.decode, texto)
    local controles = C.controles
    if not certo or type(srv) ~= "table" or controles == nil or not controles.inst:IsValid() then return end
    C.srv = srv
    if C.icone == nil then
        C.icone = controles.bottomright_root:AddChild(require("painel_servidor/icone")(C))
        graficos.entrar(controles)
        contar_do_guia()
    end
    C.redesenhar()
    if C.tela ~= nil then C.tela:Atualizar() end
end

-- uso e ritmo de 0 a 1; ms e pior em milissegundos; memoria em MB. Chega a cada 2 segundos, se o servidor souber medir.
function C.medida(uso, ms, pior, ritmo, memoria, jogadores)
    for _, v in pairs({ uso or false, ms or false, pior or false, ritmo or false, memoria or false, jogadores or false }) do
        if type(v) ~= "number" then return end
    end
    C.m = { uso = uso, ms = ms, pior = pior, ritmo = ritmo, memoria = memoria, jogadores = jogadores }
    C.vigiar()
    C.redesenhar()
    if C.tela ~= nil then C.tela:Numeros() end
end

------------------------------------------------------------------
-- leitura das medidas
------------------------------------------------------------------

-- 1 leve, 2 puxado, 3 pesado; nil = ainda sem medida
function C.nivel()
    local m = C.m
    if m == nil then return nil end
    return (m.uso >= .85 or m.ritmo < .8) and 3 or (m.uso >= .5 or m.ritmo < .93) and 2 or 1
end

function C.ping()
    local ping = TheNet:GetAveragePing()
    return type(ping) == "number" and ping >= 0 and string.format("%d ms", ping) or "-"
end

function C.avisar_no_chat(texto)
    ChatHistory:SendCommandResponse(texto)
end

local ruins, ultimo = 0, nil

function C.vigiar()
    local m = C.m
    ruins = C.nivel() == 3 and ruins + 1 or 0
    if not C.opcoes.avisar or ultimo ~= nil and GetStaticTime() - ultimo < DESCANSO then return end
    local texto = m.pior >= TRAVA and string.format(T.aviso_trava, T.numero(m.pior / 1000, 1))
        or ruins >= SEGUIDAS and (m.ritmo < .8 and string.format(T.aviso_lento, T.porcento(m.ritmo))
            or string.format(T.aviso_pesado, T.porcento(m.uso))) or nil
    if texto ~= nil then
        ultimo, ruins = GetStaticTime(), 0
        C.avisar_no_chat(texto)
    end
end

------------------------------------------------------------------

function C.abrir()
    local jogador = ThePlayer
    if C.srv == nil or C.tela ~= nil or jogador == nil or jogador.HUD == nil then return end
    C.tela = require("painel_servidor/tela")(C)
    TheFrontEnd:PushScreen(C.tela)
    C.falar() -- com o menu aberto as medidas chegam mesmo com o medidor desligado
end

function C.fechou()
    C.tela = nil
    C.falar()
    C.redesenhar()
end

return require("painel_servidor/proteger")("cliente", C)
