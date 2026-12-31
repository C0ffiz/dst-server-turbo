-- A aba Mods e a reconexão, contra os scripts reais do jogo. A rede é de mentira: a prova dela foi feita no jogo.
local H = assert(loadstring(HOST.read("../mods/otimizador-servidor/tests/apoio.lua"), "apoio.lua"))()
local C, pagina = H.cliente, H.pagina
local R, M = C.reconectar, require("painel_servidor/mods")

local classe = getmetatable(TheNet).__index
local lista, senha, entrou, saiu = nil, false, {}, 0
local servidor, aqui = "SUPERFICIE", "SUPERFICIE" -- a sessão do servidor e a da parte em que o jogador está
classe.GetIsHosting = function() return false end
classe.GetSessionIdentifier = function() return aqui end
local function no_mundo()
    if rawget(_G, "TheWorld") == nil then rawset(_G, "TheWorld", { components = {}, state = {}, HasTag = function() return false end }) end
    TheWorld.net = TheWorld.net or { components = {} }
    TheWorld.net.components = TheWorld.net.components or {}
    TheWorld.net.components.shardstate = { GetMasterSessionId = function() return servidor end }
end
classe.GetIsClient = function() return true end
classe.GetServerName = function() return "Servidor de teste" end
classe.GetServerListing = function() return lista end
classe.GetServerHasPassword = function() return senha end
classe.Disconnect = function() saiu = saiu + 1 end
rawset(_G, "StartNextInstance", function(p) entrou[#entrou + 1] = p end)
classe.StartClient = function(_, ip, porta, _, s) entrou[#entrou + 1] = { direto = true, serverIp = ip, serverPort = porta, serverPassword = s } return true end
-- a tela de carregamento do próprio jogo; as dicas dela leem as teclas, que aqui não existem
TheLoadingTips.PickLoadingTip = function() end
rawset(_G, "global_loading_widget", require("widgets/redux/loadingwidget")())
local function chegou() T.eq(TheFrontEnd:GetActiveScreen().name, "PainelEspera") TheFrontEnd:PopScreen() end
rawset(_G, "SerializeUserSession", function() end)

-- mods de mentira no lugar dos instalados
local instalados = {}
local function mod(nome, titulo, ligado, precisa) instalados[nome] = { info = { name = titulo, version = "1.2", author = "Alguém" }, ligado = ligado, precisa = precisa } end
local I = KnownModIndex
local gravou = 0
I.UpdateModInfo = function() end
I.GetClientModNames = function() local r = {} for n in pairs(instalados) do r[#r + 1] = n end return r end
I.GetModInfo = function(_, n) return instalados[n] and instalados[n].info end
I.IsModEnabled = function(_, n) return instalados[n] ~= nil and instalados[n].ligado end
I.IsModForceEnabled = function() return false end
I.IsModTempDisabled = function(_, n) return instalados[n] ~= nil and instalados[n].barrado == true end
I.Enable = function(_, n) instalados[n].ligado = true end
I.Disable = function(_, n) instalados[n].ligado = false end
I.GetModDependencies = function(_, n) return instalados[n].precisa or {} end
I.Save = function(_, fn) gravou = gravou + 1 if fn then fn() end end

for i = 1, 20 do mod("workshop-10" .. i, string.format("Mod número %02d", i), i % 2 == 0) end
mod("workshop-201", "Baús com um nome comprido demais para caber numa linha só da lista", false)
mod("workshop-202", "Aranhas falantes", false, { "workshop-203" })
mod("workshop-203", "Biblioteca", false)
mod("workshop-204", "Zebra que precisa do que falta", false, { "workshop-999" })
ModManager.modnames = {}
for n, m in pairs(instalados) do if m.ligado then table.insert(ModManager.modnames, n) end end

local function linha(titulo)
    for _, w in ipairs(pagina().lista:GetListWidgets()) do
        if w.mod ~= nil and w.shown and w.mod.titulo:find(titulo, 1, true) then return w end
    end
    error("sem a linha " .. titulo, 2)
end
local function botao(raiz, texto)
    return H.achar(raiz, function(w) return w.onclick ~= nil and w.text ~= nil and w.text:GetString() == texto end) or error("sem o botão " .. texto, 2)
end
local tela = function() return TheFrontEnd:GetActiveScreen() end
local T_ = C.textos

T.test("a lista: em ordem, com o que está ligado", function()
    H.jogar()
    no_mundo()
    C.abrir()
    H.aba(4)
    T.eq(#M.lista(), 24, "mods")
    T.eq(M.lista()[1].titulo, "Aranhas falantes", "ordem")
    T.ok(H.mostra(linha("Mod número 02"), "Ligado") and H.mostra(linha("Mod número 01"), "Desligado"), "estado")
    T.ok(not pagina().aplicar.shown, "nada mudou, e o botão apareceu")
    local nome = linha("Baús").nome
    T.ok(HOST.text_width(CHATFONT, 22, nome:GetString()) <= 312 and nome:GetString():find("...", 1, true), "o nome comprido passa: " .. nome:GetString())
    shot("30-mods")
end)

T.test("clicar troca, grava e oferece reconectar; desfazer tira o botão", function()
    lista = { ip = "10.0.0.7", port = 10999 }
    local antes = gravou
    linha("Mod número 02").fundo.onclick()
    T.eq(instalados["workshop-102"].ligado, false, "não desligou") T.eq(gravou, antes + 1, "não gravou")
    T.ok(pagina().aplicar.shown, "sem o botão")
    linha("Aranhas"):SetFocus()
    linha("Aranhas").fundo.onclick()
    T.ok(instalados["workshop-203"].ligado, "não ligou o mod de que ele precisa")
    T.ok(H.mostra(linha("Biblioteca"), "Ligado"), "a lista não mostrou")
    shot("31-mods-trocados")
    for _, n in ipairs({ "Mod número 02", "Aranhas", "Biblioteca" }) do linha(n).fundo.onclick() end
    T.ok(not pagina().aplicar.shown, "desfez tudo e o botão ficou")
end)

T.test("a dica mostra versão e autor da linha apontada, também depois de rolar", function()
    linha("Aranhas"):SetFocus()
    linha("Biblioteca").fundo:OnLoseFocus()
    T.eq(pagina().dica:GetString(), "Aranhas falantes  1.2  (Alguém)", "dica")
    local w, lista_ = linha("Aranhas"), pagina().lista
    lista_.update_fn(lista_.context, w, lista_.items[4], 4) -- rolar troca o mod da linha debaixo do mouse
    T.ok(H.mostra(pagina().dica, lista_.items[4].titulo), pagina().dica:GetString())
    lista_:RefreshView()
end)

T.test("avisa quando falta instalar outro mod", function()
    local w = pagina().lista
    w:ScrollToDataIndex(24)
    H.passar(1)
    linha("Zebra").fundo.onclick()
    linha("Zebra"):SetFocus()
    pagina().abas.menu.items[4]:OnLoseFocus() -- no jogo, a perda de foco de quem estava antes chega depois
    linha("Mod número 19").fundo:OnLoseFocus()
    T.ok(H.mostra(pagina().dica, "mais 1 mod"), pagina().dica:GetString())
    linha("Zebra").fundo.onclick()
    w:ResetScroll()
    H.passar(1)
end)

T.test("reconectar sem senha: confirma, sai, espera e só então entra", function()
    linha("Mod número 02").fundo.onclick()
    pagina().aplicar.onclick()
    shot("32-mods-confirma")
    botao(tela(), STRINGS.UI.SERVERLISTINGSCREEN.CANCEL).onclick()
    T.eq(saiu, 0, "cancelou e saiu")
    pagina().aplicar.onclick()
    botao(tela(), T_.reconectar).onclick()
    T.ok(global_loading_widget.shown, "sem carregamento na tela") T.eq(saiu, 0, "parou para salvar antes de a tela aparecer")
    H.passar(.15)
    T.eq(saiu, 1, "não saiu") T.eq(#entrou, 0, "não esperou")
    R.reconectar()
    T.eq(tela():OnControl(CONTROL_CANCEL, false), true)
    H.passar(R.ESPERA + .2)
    T.eq(#entrou, 1, "um segundo clique recomeçou tudo") T.eq(saiu, 1)
    T.eq(entrou[1].serverIp .. ":" .. entrou[1].serverPort .. " " .. entrou[1].serverPassword .. tostring(entrou[1].direto), "10.0.0.7:10999 true", "pedido")
    T.ok(global_loading_widget.shown and global_loading_widget.is_enabled, "o carregamento se escondeu sozinho")
    ShowConnectingToGamePopup()
    T.eq(tela().name, "PainelEspera", "a janela Conectando do jogo entrou por cima")
    -- ocupado: insiste; senha errada: pergunta, sem o carregamento na frente; outro erro: vai como o jogo faz
    OnNetworkDisconnect("ID_DST_INCOMING_CONNECTIONS_DISABLED", true)
    H.passar(R.REPETE + .2)
    T.eq(#entrou, 2)
    OnNetworkDisconnect("ID_INVALID_PASSWORD", true)
    T.eq(tela().name, "InputDialogScreen") T.eq(global_loading_widget.shown, false, "taparia a janela da senha")
    tela().edit_text:SetString("outra")
    botao(tela(), STRINGS.UI.SERVERLISTINGSCREEN.JOIN).onclick()
    T.eq(entrou[3].serverPassword, "outra") T.eq(global_loading_widget.shown, true, "não voltou")
    OnNetworkDisconnect("ID_CONNECTION_ATTEMPT_FAILED", true)
    H.passar(.1)
    T.eq(entrou[4].reset_action, RESET_ACTION.JOIN_SERVER) T.eq(entrou[4].ww_try, 1)
    chegou()
end)

T.test("com senha: pede antes, cancelar fica no mundo, e ela não é guardada", function()
    senha, entrou, saiu = true, {}, 0
    pagina().aplicar.onclick()
    T.ok(H.mostra(tela(), T_.reconectar_senha), "não avisou da senha")
    botao(tela(), T_.reconectar).onclick()
    T.eq(tela().name, "InputDialogScreen", "janela")
    botao(tela(), STRINGS.UI.SERVERLISTINGSCREEN.CANCEL).onclick()
    H.passar(3)
    T.eq(saiu + #entrou, 0, "cancelou e saiu")
    pagina().aplicar.onclick()
    botao(tela(), T_.reconectar).onclick()
    tela().edit_text:SetString("segredo-de-teste")
    botao(tela(), STRINGS.UI.SERVERLISTINGSCREEN.JOIN).onclick()
    H.passar(R.ESPERA + .2)
    T.eq(entrou[1].serverPassword, "segredo-de-teste", "senha")
    chegou()
    for nome, texto in pairs(ENGINE.storage) do T.ok(not tostring(texto):find("segredo-de-teste", 1, true), "guardou a senha em " .. nome) end
    for _, l in ipairs(T.log) do T.ok(not l:find("segredo-de-teste", 1, true), "senha no registro") end
end)

T.test("o endereço guardado vale só para o mesmo servidor, e nunca no mundo do próprio jogador", function()
    lista = nil
    T.ok(R.pode(), "esqueceu")
    servidor, aqui = "OUTRO", "OUTRO"
    T.ok(not R.pode(), "iria para o servidor errado")
    servidor, aqui = "SUPERFICIE", "SUPERFICIE"
    classe.GetIsClient = function() return false end
    T.ok(not R.pode(), "mundo dele")
    linha("Mod número 04"):SetFocus()
    linha("Mod número 04").fundo.onclick()
    T.ok(not pagina().aplicar.shown, "botão sem ter como voltar")
    pagina().fechar:SetFocus()
    T.eq(pagina().dica:GetString(), T_.mods_sem_volta, "aviso")
    classe.GetIsClient = function() return true end
end)

T.test("nas cavernas: volta pela superfície, e a senha interna delas não conta", function()
    aqui, lista, senha = "CAVERNA", { ip = "10.0.0.7", port = 10998 }, true
    T.eq(R.endereco().port, 10999, "iria direto nas cavernas, que recusam")
    T.ok(R.tem_senha(), "o servidor tinha senha na superfície")
    aqui, lista, senha = "SUPERFICIE", { ip = "10.0.0.7", port = 10999 }, false
    T.ok(not R.tem_senha() and R.endereco().pass == false, "a senha saiu")
    aqui, lista, senha = "CAVERNA", { ip = "10.0.0.7", port = 10998 }, true
    T.ok(not R.tem_senha(), "pediria uma senha que não existe")
    servidor = "NUNCA VISTO"
    H.aba(4)
    linha("Mod número 06").fundo.onclick()
    pagina().fechar:SetFocus()
    T.ok(not pagina().aplicar.shown and pagina().dica:GetString() == T_.mods_suba, pagina().dica:GetString())
    linha("Mod número 06").fundo.onclick()
    servidor, aqui, lista = "SUPERFICIE", "SUPERFICIE", nil
end)

T.test("no mundo que ele hospeda: com cavernas volta pelo endereço do PC; sem elas, salva e recomeça", function()
    classe.GetIsHosting = function() return true end
    servidor, aqui, senha = "MEU", "CAVERNA", true
    T.eq(R.endereco().ip .. ":" .. R.endereco().port, "127.0.0.1:10999")
    T.ok(not R.tem_senha(), "a senha interna das cavernas não é a dele")
    local indice = rawget(_G, "ShardSaveGameIndex")
    getmetatable(TheSim).__index.GetSaveFiles = function() return { [1] = true, [3] = true } end
    rawset(_G, "ShardSaveGameIndex", { GetShardIndex = function(_, v)
        return { GetSession = function() return v == 3 and "MEU" or "OUTRO" end, GetServerData = function() return { password = v == 3 and "senha-do-dono" or "de-outro-mundo" } end }
    end })
    aqui, entrou = "MEU", {}
    T.ok(not R.tem_senha(), "perguntou a senha do mundo dele")
    R.reconectar()
    H.passar(R.ESPERA + .2)
    T.eq(entrou[1].serverPassword, "senha-do-dono", "senha")
    chegou()
    T.ok(not ENGINE.storage.reconnect_address:find("senha-do-dono", 1, true), "guardou a senha")
    rawset(_G, "ShardSaveGameIndex", indice)
    classe.GetIsHosting = function() return false end
    servidor, aqui, senha = "SUPERFICIE", "SUPERFICIE", false
    local passos = {}
    classe.GetIsClient = function() return false end
    classe.IsDedicated = function() return false end
    classe.SendWorldRollbackRequestToServer = function(_, n) passos[#passos + 1] = "recomeça " .. n end
    local antes = rawget(_G, "ShardGameIndex")
    rawset(_G, "ShardGameIndex", { SaveCurrent = function(_, fn) passos[#passos + 1] = "salva" fn() end })
    TheWorld.ismastersim = true
    H.aba(4)
    linha("Mod número 06").fundo.onclick()
    T.ok(pagina().aplicar.shown, "sem o botão")
    pagina().aplicar.onclick()
    T.ok(H.mostra(tela(), T_.reconectar_mundo), "texto")
    botao(tela(), T_.reconectar).onclick()
    T.eq(table.concat(passos, ", "), "salva, recomeça 0")
    linha("Mod número 06").fundo.onclick()
    rawset(_G, "ShardGameIndex", antes)
    TheWorld.ismastersim = false
    classe.GetIsClient = function() return true end
end)

T.test("um mod que o servidor não deixa usar não conta como mudança", function()
    instalados["workshop-104"].ligado = true
    instalados["workshop-104"].barrado = true
    H.aba(4)
    T.ok(not M.mudou(linha("Mod número 04").mod), "contou")
    instalados["workshop-104"].barrado = nil
end)

-- o que o mod faz no recomeço seguinte, já conectando
local function recomecar(ajustes)
    rawset(_G, "DST_RECONNECT_HOOKED", nil)
    Settings = ajustes
    local avisos = {}
    OnNetworkDisconnect = function(m) avisos[#avisos + 1] = m end
    package.loaded["painel_servidor/reconectar"] = nil
    require("painel_servidor/reconectar").ligar()
    return avisos
end

T.test("servidor ocupado: insiste com limite; senha errada: pergunta de novo; o resto é com o jogo", function()
    entrou = {}
    local base = { reset_action = RESET_ACTION.JOIN_SERVER, serverIp = "10.0.0.7", serverPort = 10999, serverPassword = "x", ww_try = 1 }
    local avisos = recomecar(base)
    OnNetworkDisconnect("ID_DST_INCOMING_CONNECTIONS_DISABLED", true)
    H.passar(R.REPETE + .2)
    T.eq(entrou[1].ww_try .. " " .. entrou[1].serverPassword .. " " .. #avisos, "2 x 0", "insistir")
    base.ww_try = R.VEZES
    avisos = recomecar(base)
    OnNetworkDisconnect("ID_DST_INCOMING_CONNECTIONS_DISABLED", true)
    H.passar(R.REPETE + .2)
    T.eq(#entrou .. " " .. #avisos, "1 1", "limite")
    OnNetworkDisconnect("ID_INVALID_PASSWORD", true)
    T.eq(tela().name, "InputDialogScreen", "senha errada")
    botao(tela(), STRINGS.UI.SERVERLISTINGSCREEN.CANCEL).onclick()
    T.eq(avisos[2], "ID_INVALID_PASSWORD", "desistiu")
    base.ww_try = nil
    avisos = recomecar(base)
    OnNetworkDisconnect("ID_INVALID_PASSWORD", true)
    T.eq(avisos[1], "ID_INVALID_PASSWORD", "mexeu na troca de mundo do jogo")
end)

T.test("nenhum erro escondido", H.sem_erros)
