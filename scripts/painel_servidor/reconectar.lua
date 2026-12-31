-- Sair do servidor e voltar a ele sem passar pelo menu, para trocar mods no meio da partida. É o mesmo do Workshop Weaver
-- (ww_reconnect.lua), com o mesmo arquivo e a mesma marca: com os dois ligados, só um põe os ganchos.
--
-- A cada recomeço dos scripts o jogo relê a lista de mods e as configurações do disco. Medido em 30/12/2026:
-- * Sem sair antes, o pedido novo chega enquanto o servidor ainda guarda o personagem, e ele recusa. Por isso: sair, esperar,
--   conectar, e insistir se recusar.
-- * As cavernas têm uma senha interna, mesmo que o servidor não tenha nenhuma: quem chama direto nelas é recusado. Entra-se
--   sempre pela superfície, que manda cada um para onde está o personagem.
-- * O endereço da superfície só se vê de lá, e some depois de uma reconexão. Por isso ele fica guardado pela sessão da
--   superfície, que o jogo informa também nas cavernas. A senha nunca: ela só passa do teclado para o jogo, como na janela dele.
-- * No mundo que o próprio jogador hospeda: com cavernas, os dois servidores continuam ligados enquanto o jogo dele estiver
--   aberto, e sair e entrar funciona igual, pelo endereço do PC e com a senha que ele pôs ao criar o mundo, a mesma que o
--   jogo usa sozinho ao hospedar; sem cavernas, o jogo salva e recomeça do ponto salvo.
-- O Weaver também anota o endereço usado no menu ("pending"); este mod não está lá, então só o aproveita.
local json = require("json")

local R = { ESPERA = 1.5, REPETE = 2, VEZES = 5 }

local ARQUIVO, MARCA = "reconnect_address", "DST_RECONNECT_HOOKED"
local RECENTE = 600             -- por quanto tempo um endereço usado no menu ainda pode ser o deste mundo
local GUARDAR = 20              -- quantos servidores lembrar

-- conhecidos[sessão da superfície] = { ip, port, net, pass = tem senha, at }; menu = o último usado no menu
local conhecidos, menu = {}, nil

local function vale(a) return type(a) == "table" and type(a.ip) == "string" and a.ip ~= "" and type(a.port) == "number" and a.port > 0 end

local function ler()
    TheSim:GetPersistentString(ARQUIVO, function(ok, texto)
        local certo, t = pcall(json.decode, ok and texto or "")
        if not certo or type(t) ~= "table" or type(t.known) ~= "table" then return end
        conhecidos, menu = {}, vale(t.pending) and t.pending or nil
        for sessao, a in pairs(t.known) do
            if type(sessao) == "string" and vale(a) then conhecidos[sessao] = a end
        end
    end)
end

local function gravar()
    local ordem = {}
    for sessao in pairs(conhecidos) do ordem[#ordem + 1] = sessao end
    table.sort(ordem, function(a, b) return (conhecidos[a].at or 0) > (conhecidos[b].at or 0) end)
    for i = GUARDAR + 1, #ordem do conhecidos[ordem[i]] = nil end
    TheSim:SetPersistentString(ARQUIVO, json.encode({ known = conhecidos, pending = menu }), false)
end

local function depois(segundos, fn)
    staticScheduler:ExecuteInTime(segundos, function()
        local ok, erro = pcall(fn)
        if not ok then print("[Painel] ERRO em reconectar: " .. tostring(erro)) end
    end)
end

-- a sessão da superfície, que é a do servidor inteiro, e se o jogador está nela
local function sessao()
    local mundo = rawget(_G, "TheWorld")
    local estado = mundo ~= nil and mundo.net ~= nil and mundo.net.components.shardstate or nil
    local id = estado ~= nil and estado:GetMasterSessionId() or nil
    if type(id) == "string" and id ~= "" then return id, id == TheNet:GetSessionIdentifier() end
    -- um servidor de uma parte só não diz qual é a superfície: é onde se está
    if mundo ~= nil and not mundo:HasTag("cave") then
        id = TheNet:GetSessionIdentifier()
        if type(id) == "string" and id ~= "" then return id, true end
    end
end

-- o jogo dele é o servidor: um mundo hospedado sem cavernas
function R.mundo_proprio()
    local mundo = rawget(_G, "TheWorld")
    return mundo ~= nil and mundo.ismastersim == true and not TheNet:IsDedicated()
end

-- o servidor em que o jogador está; nil se não dá para saber, ou se o jogo dele é o servidor
function R.endereco()
    if not TheNet:GetIsClient() then return nil end
    local id, superficie = sessao()
    if id == nil then return nil end
    ler() -- o Workshop Weaver também anota
    local l, novo = TheNet:GetServerListing(), nil
    if TheNet:GetIsHosting() then -- a porta é a que o jogo usa em servercreationscreen.lua
        novo = { ip = DEFAULT_JOIN_IP, port = 10999, net = "", pass = conhecidos[id] ~= nil and conhecidos[id].pass == true }
    elseif superficie and vale(l) then
        novo = { ip = l.ip, port = l.port, net = l.steamnat == true and l.steamnatstr or "" }
    elseif menu ~= nil and os.time() - (menu.at or 0) < RECENTE and (not vale(l) or l.ip == menu.ip) then
        novo = { ip = menu.ip, port = menu.port, net = menu.net or "", pass = menu.pass }
    end
    if novo ~= nil then
        if superficie then novo.pass = TheNet:GetServerHasPassword() == true end
        local a = conhecidos[id]
        if menu ~= nil or a == nil or a.ip ~= novo.ip or a.port ~= novo.port or a.net ~= novo.net or a.pass ~= novo.pass then
            novo.at, menu = os.time(), nil
            conhecidos[id] = novo
            gravar()
        end
    end
    return conhecidos[id]
end

-- nas cavernas, e sem saber por onde se entra: basta passar uma vez pela superfície
function R.falta_superficie()
    local id, superficie = sessao()
    return id ~= nil and not superficie and TheNet:GetIsClient() and R.endereco() == nil
end

function R.pode() return R.mundo_proprio() or R.endereco() ~= nil end

-- a senha do mundo que ele hospeda, lida de onde o jogo a guarda; nil se o mundo não é dele ou não foi achado
local function senha_propria()
    if not TheNet:GetIsHosting() then return nil end
    local id, achada = sessao(), nil
    pcall(function()
        for vaga in pairs(TheSim:GetSaveFiles()) do -- num mundo, a lista de mundos do jogo (ShardSaveGameIndex.slots) vem vazia
            local parte = ShardSaveGameIndex:GetShardIndex(vaga, "Master")
            if parte ~= nil and parte:GetSession() == id then achada = parte:GetServerData().password or "" end
        end
    end)
    return achada
end

-- nas cavernas o jogo sempre diz que tem senha (a interna delas): vale o que se viu na superfície
function R.tem_senha()
    if R.mundo_proprio() or senha_propria() ~= nil then return false end
    local _, superficie = sessao()
    if superficie then return TheNet:GetServerHasPassword() == true end
    local a = R.endereco()
    return a == nil or a.pass ~= false
end

-- ww_try marca que a entrada é nossa: a troca de mundo do próprio jogo fica como sempre foi
local function entrar(para, senha, vez)
    StartNextInstance({ reset_action = RESET_ACTION.JOIN_SERVER, serverIp = para.ip, serverPort = para.port, serverPassword = senha or "",
        serverNetId = para.net or "", ww_try = vez })
end

------------------------------------------------------------------
-- Entrar sem recomeçar o jogo antes. O entrar acima faz como o jogo ao trocar de mundo: recomeça os scripts, conecta, e recomeça
-- de novo para abrir o mundo. O menu conecta direto, e de dentro de um mundo também funciona, desde que já desconectado: uns 12 s
-- em vez de 20. Se for recusado, vai pelo entrar.
-- Do clique até o mundo fica acesa a tela de carregamento do próprio jogo. Sozinha ela se esconde no primeiro quadro, porque a
-- tela não está escurecida (LoadingWidget:KeepAlive), e a pessoa ficava olhando o mundo antigo parado.
------------------------------------------------------------------

local espera, tentando, com_ganchos, conectar

local function acesa(w) w:KeepAlive() end
local function carregando(sim)
    local g = rawget(_G, "global_loading_widget")
    if g == nil then return end
    if sim then
        g.OnUpdate = acesa
        g:SetEnabled(true)
    elseif rawget(g, "OnUpdate") == acesa then -- pode ser a de outro mod
        g.OnUpdate = nil
        g:SetEnabled(false)
    end
end

local function esperando() return espera ~= nil and espera.inst:IsValid() end

-- Fica à frente e não deixa passar clique nem tecla. Se o jogo abrir um aviso por cima, o carregamento sai da frente dele.
local function esperar()
    if esperando() then return false end
    local Screen = require("widgets/screen")
    local Espera = Class(Screen, function(self)
        Screen._ctor(self, "PainelEspera")
        self.preto = self:AddChild(require("widgets/redux/templates").BackgroundTint(1))
    end)
    function Espera:OnBecomeActive() self._base.OnBecomeActive(self) pcall(carregando, true) end
    function Espera:OnBecomeInactive() self._base.OnBecomeInactive(self) pcall(carregando, false) end
    function Espera:OnControl() return true end
    function Espera:OnRawKey() return true end
    espera = Espera()
    TheFrontEnd:PushScreen(espera)
    return true
end

local function ganchos()
    if com_ganchos then return end
    com_ganchos = true
    local janela = ShowConnectingToGamePopup
    rawset(_G, "ShowConnectingToGamePopup", function(...)
        if not esperando() then return janela(...) end -- a tela de carregamento já diz isso
    end)
    local avisar = OnNetworkDisconnect
    rawset(_G, "OnNetworkDisconnect", function(motivo, ...)
        local t, args, n = tentando, { ... }, select("#", ...)
        tentando = nil
        local function desistir() return avisar(motivo, unpack(args, 1, n)) end
        if t == nil then return desistir() end
        if motivo == "ID_INVALID_PASSWORD" then
            if pcall(R.pedir_senha, function(senha) conectar(t.para, senha, t.vez) end, desistir) then return end
            return desistir()
        elseif motivo == "ID_DST_INCOMING_CONNECTIONS_DISABLED" and t.vez < R.VEZES then
            return depois(R.REPETE, function() conectar(t.para, t.senha, t.vez + 1) end)
        end
        print("[Painel] a entrada direta falhou (" .. tostring(motivo) .. "); tentando como o jogo faz")
        depois(0, function() entrar(t.para, t.senha, 1) end)
    end)
end

function conectar(para, senha, vez)
    ganchos()
    tentando = { para = para, senha = senha or "", vez = vez or 1 }
    if not TheNet:StartClient(para.ip, para.port, nil, senha or "", para.net or "") then
        tentando = nil
        entrar(para, senha, 1)
    end
end

-- a janela de senha do próprio jogo
function R.pedir_senha(pronto, desistiu)
    local S = STRINGS.UI.SERVERLISTINGSCREEN
    local tela
    local function ok()
        local senha = tela:GetActualString()
        TheFrontEnd:PopScreen(tela)
        pronto(senha)
    end
    tela = require("screens/redux/inputdialog")(S.PASSWORDREQUIRED, { { text = S.JOIN, cb = ok }, { text = S.CANCEL, cb = function()
        TheFrontEnd:PopScreen(tela)
        if desistiu ~= nil then desistiu() end
    end } }, true)
    tela.edit_text.OnTextEntered = function()
        if tela:GetActualString() ~= "" then ok() else tela.edit_text:SetEditing(true) end
    end
    if not Profile:GetShowPasswordEnabled() then tela.edit_text:SetPassword(true) end
    TheFrontEnd:PushScreen(tela)
    tela.edit_text:SetForceEdit(true)
    tela.edit_text:OnControl(CONTROL_ACCEPT, false)
end

-- A senha é pedida antes de sair: quem cancelar continua no mundo.
function R.reconectar()
    if R.mundo_proprio() then
        KnownModIndex:Save(function()
            ShardGameIndex:SaveCurrent(function() TheNet:SendWorldRollbackRequestToServer(0) end) -- 0 = o que acabou de ser salvo
        end)
        return
    end
    local para = R.endereco()
    if para == nil then return end
    local function ir(senha)
        KnownModIndex:Save(function()
            if not esperar() then return end -- já está indo
            depois(.1, function() -- a tela aparece antes de o jogo parar para salvar
                if ThePlayer ~= nil then SerializeUserSession(ThePlayer) end -- o mapa já visto, como ao trocar de mundo
                TheNet:Disconnect(true)
                depois(R.ESPERA, function() conectar(para, senha, 1) end)
            end)
        end)
    end
    if R.tem_senha() then R.pedir_senha(ir) else ir(senha_propria() or "") end
end

-- Chamada ao carregar o mod.
function R.ligar()
    if rawget(_G, MARCA) then return end
    rawset(_G, MARCA, true)
    depois(5, R.endereco) -- já no mundo, anota de quem é o endereço

    local S = Settings
    if type(S) ~= "table" or S.reset_action ~= RESET_ACTION.JOIN_SERVER or S.ww_try == nil then return end
    local para, avisar = { ip = S.serverIp, port = S.serverPort, net = S.serverNetId }, OnNetworkDisconnect
    rawset(_G, "OnNetworkDisconnect", function(motivo, ...)
        local args, n = { ... }, select("#", ...)
        local function desistir() return avisar(motivo, unpack(args, 1, n)) end
        if motivo == "ID_DST_INCOMING_CONNECTIONS_DISABLED" and S.ww_try < R.VEZES then
            return depois(R.REPETE, function() entrar(para, S.serverPassword, S.ww_try + 1) end)
        elseif motivo == "ID_INVALID_PASSWORD" and pcall(R.pedir_senha, function(senha) entrar(para, senha, S.ww_try) end, desistir) then
            return
        end
        return desistir()
    end)
end

return R
