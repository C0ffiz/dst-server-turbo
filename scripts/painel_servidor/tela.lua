-- O menu: "Para mim", "Servidor" e, só para o administrador, "Para todos". A partida continua com ele aberto.
local Screen = require("widgets/screen")
local Widget = require("widgets/widget")
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local Text = require("widgets/text")
local HeaderTabs = require("widgets/redux/headertabs")
local TEMPLATES = require("widgets/redux/templates")
local T = require("painel_servidor/textos")

local JANELA_W, JANELA_H = 620, 470
local LINHA_W, LINHA_H, PASSO = 590, 46, 50
local TOPO = 98                         -- centro da primeira linha
local COLUNA, LADO = 268, 160           -- na página do servidor: largura e centro das duas colunas
local CORES = { { .47, .8, .42, 1 }, { .96, .77, .3, 1 }, { .93, .36, .3, 1 } }

local Tela = Class(Screen, function(self, cliente)
    Screen._ctor(self, "PainelServidor")
    self.c = cliente

    -- clicar fora fecha
    local fora = self:AddChild(ImageButton("images/global.xml", "square.tex"))
    fora.image:SetVRegPoint(ANCHOR_MIDDLE)
    fora.image:SetHRegPoint(ANCHOR_MIDDLE)
    fora.image:SetVAnchor(ANCHOR_MIDDLE)
    fora.image:SetHAnchor(ANCHOR_MIDDLE)
    fora.image:SetScaleMode(SCALEMODE_FILLSCREEN)
    fora.image:SetTint(0, 0, 0, .5)
    fora:SetOnClick(function() self:Fechar() end)
    fora:SetHelpTextMessage("")

    self.raiz = self:AddChild(TEMPLATES.ScreenRoot("raiz"))
    self.janela = self.raiz:AddChild(TEMPLATES.RectangleWindow(JANELA_W, JANELA_H, T.titulo))
    self.janela:SetBackgroundTint(.09, .07, .05, .92)

    self.dica = self.raiz:AddChild(Text(CHATFONT, 21, "", UICOLOURS.IVORY))
    self.dica:SetRegionSize(LINHA_W - 20, 48)
    self.dica:SetPosition(0, -168)
    self.dica:EnableWordWrap(true)
    self.dica:SetHAlign(ANCHOR_MIDDLE)
    self.dica:SetVAlign(ANCHOR_MIDDLE)

    self.fechar = self.raiz:AddChild(TEMPLATES.StandardButton(function() self:Fechar() end, T.fechar, { 150, 42 }))
    self.fechar:SetPosition(0, -JANELA_H / 2 + 4)

    self:Montar("mim")
end)

------------------------------------------------------------------
-- peças
------------------------------------------------------------------

-- A explicação da linha apontada; sem nenhuma, a nota da página. Procura em vez de guardar: ao passar de uma linha para
-- outra, o jogo pode avisar que a primeira perdeu o foco depois de a segunda ter ganhado.
function Tela:Dica()
    local texto = self.nota
    for _, l in ipairs(self.linhas) do
        if l.focus then texto = l.dica end
    end
    self.dica:SetString(texto or "")
end

local function rotulo(pai, texto, x, y, w, lado, cor, letra)
    local t = pai:AddChild(Text(CHATFONT, letra or 25, texto, cor or UICOLOURS.GOLD))
    t:SetRegionSize(w, 34)
    t:SetHAlign(lado or ANCHOR_LEFT)
    t:SetPosition(x, y)
    t:SetClickable(false)
    return t
end

-- Muda a escolha sem avisar. O SetSelected do jogo conta como se o jogador tivesse mexido.
local function escolher(giro, valor)
    for i, o in ipairs(giro.options) do
        if o.data == valor then giro:SetSelectedIndex(i) end
    end
end

-- Uma opção: nome à esquerda, escolha à direita. opcoes = { { text, data }, ... }
function Tela:Opcao(n, nome, dica, opcoes, valor, mudou)
    local l = self.pagina:AddChild(Widget("opcao"))
    l:SetPosition(0, TOPO - (n - 1) * PASSO)
    l:AddChild(TEMPLATES.ListItemBackground(LINHA_W, LINHA_H))
    l.nome = rotulo(l, nome, -LINHA_W / 2 + 170, 0, 310)
    l.giro = l:AddChild(TEMPLATES.StandardSpinner(opcoes, 250, 38, CHATFONT, 25, mudou, UICOLOURS.GOLD_SELECTED))
    l.giro:SetPosition(LINHA_W / 2 - 135, 0)
    escolher(l.giro, valor)
    l.focus_forward = l.giro
    l:SetOnGainFocus(function() self:Dica() end)
    l:SetOnLoseFocus(function() self:Dica() end)
    l.dica = dica
    self.linhas[#self.linhas + 1] = l
    return l
end

function Tela:Botao(n, texto, dica, fn)
    local b = self.pagina:AddChild(TEMPLATES.StandardButton(fn, texto, { 330, 44 }))
    b:SetPosition(0, TOPO - (n - 1) * PASSO)
    b:SetOnGainFocus(function() self:Dica() end)
    b:SetOnLoseFocus(function() self:Dica() end)
    b.dica = dica
    self.linhas[#self.linhas + 1] = b
    return b
end

local function sim_nao(sim, nao)
    return { { text = nao, data = false }, { text = sim, data = true } }
end

local function lista(textos, primeiro)
    local r = {}
    for i, t in ipairs(textos) do r[i] = { text = t, data = primeiro + i - 1 } end
    return r
end

------------------------------------------------------------------
-- páginas
------------------------------------------------------------------

function Tela:Mim()
    local c = self.c
    self.nota = T.nota_mim
    local o = c.opcoes
    self:Opcao(1, T.medidor, T.medidor_dica, lista(T.medidor_opcoes, 0), o.medidor, function(v) c.mudar("medidor", v) end)
    self:Opcao(2, T.avisar, T.avisar_dica, sim_nao(T.sim, T.nao), o.avisar, function(v) c.mudar("avisar", v) end)
    self.juntar = self:Opcao(3, T.juntar, T.juntar_dica, sim_nao(T.sim, T.nao), o.juntar, function(v) c.mudar("juntar", v) end)

    -- a mesma opção do menu do jogo, com os nomes que o jogo dá
    local O = STRINGS.UI.OPTIONS
    self:Opcao(4, (O.MOVEMENTPREDICTION:gsub("%s*:%s*$", ""):gsub("：$", "")), T.previsao_dica,
        sim_nao(O.MOVEMENTPREDICTION_ENABLED, O.MOVEMENTPREDICTION_DISABLED), Profile:GetMovementPredictionEnabled() == true,
        function(v) c.compensar_atraso(v) end)
    self:Opcao(5, T.tamanho, T.tamanho_dica, lista(T.tamanho_opcoes, 1), o.tamanho, function(v) c.mudar("tamanho", v) end)
end

local function barra(pai, cor)
    local b = pai:AddChild(Image("images/global.xml", "square.tex"))
    b:SetTint(unpack(cor))
    b:SetClickable(false)
    return b
end

function Tela:Servidor()
    self.numeros = {}
    -- lado: -1 a coluna da esquerda, 1 a da direita
    local function linha(chave, texto, lado, n)
        local x, y = lado * LADO, TOPO + 6 - (n - 1) * 32
        rotulo(self.pagina, texto, x - (COLUNA - 190) / 2, y, 190, nil, nil, 23)
        local v = rotulo(self.pagina, "-", x + (COLUNA - 140) / 2, y, 140, ANCHOR_RIGHT, UICOLOURS.IVORY, 23)
        if chave ~= nil then self.numeros[chave] = v end
        return v
    end
    local info, op = self.c.srv.info or {}, self.c.srv.opcoes
    linha("carga", T.carga, -1, 1)
    local fundo = barra(self.pagina, { 1, 1, 1, .12 })
    fundo:SetSize(COLUNA, 8)
    fundo:SetPosition(-LADO, TOPO - 14)
    self.barra = barra(self.pagina, CORES[1])
    self.barra:Hide()
    linha("ciclo", T.ciclo, -1, 2.3)
    linha("pior", T.pior, -1, 3.3)
    linha("ritmo", T.ritmo, -1, 4.3)
    linha("memoria", T.memoria, -1, 5.3)
    linha("jogadores", T.jogadores, -1, 6.3)
    linha(nil, T.rede, -1, 7.3):SetString(info.rede ~= nil and tostring(info.rede) or "-")
    linha(nil, T.parte, -1, 8.3):SetString(self.c.srv.caverna and T.caverna or T.superficie)

    rotulo(self.pagina, T.otimizacoes, LADO, TOPO + 6, COLUNA, nil, UICOLOURS.GOLD_SELECTED, 25)
    for i, l in ipairs({ { T.motor, (info.motor or "") ~= "" }, { T.paginas, info.paginas == true }, { T.salvar, op.salvar_sem_travar == true },
        { T.leve, op.leve == true }, { T.juntar_todos, op.juntar_itens == true } }) do
        local v = linha(nil, l[1], 1, i + 1)
        v:SetString(l[2] and T.ligado or T.desligado)
        v:SetColour(unpack(l[2] and CORES[1] or UICOLOURS.IVORY_70))
    end
    linha("ping", T.ping, 1, 7.3)
    linha("fps", T.fps, 1, 8.3)
    self:Numeros()
end

function Tela:Todos()
    local c, op = self.c, self.c.srv.opcoes
    self.nota = T.nota_todos
    local n = 0
    for _, l in ipairs({ { "juntar_itens", T.juntar_todos, T.juntar_todos_dica }, { "leve", T.leve, T.leve_dica },
        { "salvar_sem_travar", T.salvar, T.salvar_dica } }) do
        n = n + 1
        local nome = l[1]
        self[nome] = self:Opcao(n, l[2], op[nome] ~= nil and l[3] or T.indisponivel, sim_nao(T.ligado, T.desligado), op[nome] == true, function(v)
            c.pedir_para_todos(nome, v)
        end)
        if op[nome] == nil then self[nome].giro:Disable() end
    end
    self:Botao(4.3, T.salvar_agora, T.salvar_agora_dica, function() c.salvar_agora() end)
end

local PAGINAS = { mim = "Mim", servidor = "Servidor", todos = "Todos" }

function Tela:Montar(qual)
    local abas = { "mim", "servidor", self.c.srv.admin and "todos" or nil }
    if qual == "todos" and #abas < 3 then qual = "mim" end
    if self.abas == nil or #self.nomes ~= #abas then
        if self.abas ~= nil then self.abas:Kill() end
        local itens = {}
        for i, nome in ipairs(abas) do
            itens[i] = { text = T["aba_" .. nome], cb = function() self:Montar(nome) end }
        end
        self.nomes = abas
        self.abas = self.raiz:AddChild(HeaderTabs(itens))
        self.abas:SetPosition(0, JANELA_H / 2 - 88)
    end

    if self.pagina ~= nil then self.pagina:Kill() end
    self.atual, self.linhas, self.nota = qual, {}, nil
    self.numeros, self.barra, self.juntar = nil, nil, nil
    self.pagina = self.raiz:AddChild(Widget("pagina"))
    self[PAGINAS[qual]](self)
    self:Dica()
    self:Atualizar()

    -- caminho do direcional do controle: abas, linhas, fechar
    local ordem = { self.abas }
    for _, l in ipairs(self.linhas) do ordem[#ordem + 1] = l end
    ordem[#ordem + 1] = self.fechar
    for i, w in ipairs(ordem) do
        w:SetFocusChangeDir(MOVE_UP, ordem[i - 1])
        w:SetFocusChangeDir(MOVE_DOWN, ordem[i + 1])
    end
    self.default_focus = self.linhas[1] or self.abas
end

------------------------------------------------------------------
-- o que chega do servidor com o menu aberto
------------------------------------------------------------------

function Tela:Atualizar()
    local srv = self.c.srv
    if (srv.admin and 3 or 2) ~= #self.nomes then return self:Montar(self.atual) end
    local op = srv.opcoes
    if self.atual == "mim" then
        -- depende da opção para todos: sem ela, mostra Desligado e guarda a escolha do jogador para quando voltar
        local l, vale = self.juntar, op.juntar_itens == true
        l.dica = vale and T.juntar_dica or string.format(T.juntar_fora, T.juntar_todos)
        l.nome:SetColour(unpack(vale and UICOLOURS.GOLD or UICOLOURS.IVORY_70))
        if vale then
            escolher(l.giro, self.c.opcoes.juntar)
            l.giro:Enable()
        else
            l.giro:UpdateText(T.desligado)
            l.giro:Disable()
        end
        self:Dica()
    elseif self.atual == "todos" then
        for _, nome in ipairs({ "juntar_itens", "leve", "salvar_sem_travar" }) do
            if op[nome] ~= nil then escolher(self[nome].giro, op[nome]) end
        end
    end
end

function Tela:Numeros()
    local n, m = self.numeros, self.c.m
    if n == nil then return end
    n.ping:SetString(self.c.ping())
    n.fps:SetString(self.c.fps ~= nil and T.numero(self.c.fps) or "-")
    if m == nil then
        n.carga:SetString((self.c.srv.info or {}).medidor and T.esperando or T.sem_medidor)
        return
    end
    local nivel = self.c.nivel()
    local estado = ({ T.leve_estado, T.puxado_estado, T.pesado_estado })[nivel]
    n.carga:SetString(T.porcento(m.uso) .. ", " .. estado)
    n.carga:SetColour(unpack(CORES[nivel]))
    n.ciclo:SetString(string.format(T.de_limite, T.numero(m.ms, 1)))
    n.pior:SetString(T.numero(m.pior) .. " ms")
    n.ritmo:SetString(T.porcento(m.ritmo))
    n.memoria:SetString(T.numero(m.memoria / 1024, 1) .. " GB")
    n.jogadores:SetString(tostring(m.jogadores))
    local w = math.max(2, COLUNA * m.uso)
    self.barra:SetSize(w, 8)
    self.barra:SetPosition(-LADO - COLUNA / 2 + w / 2, TOPO - 14)
    self.barra:SetTint(unpack(CORES[nivel]))
    self.barra:Show()
end

------------------------------------------------------------------

function Tela:Fechar()
    TheFrontEnd:PopScreen(self)
end

function Tela:OnDestroy()
    self.c.fechou()
    self._base.OnDestroy(self)
end

function Tela:OnControl(control, down)
    if self._base.OnControl(self, control, down) then return true end
    if not down and (control == CONTROL_CANCEL or control == CONTROL_MENU_BACK) then
        TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
        self:Fechar()
        return true
    end
    return false
end

function Tela:GetHelpText()
    return TheInput:GetLocalizedControl(TheInput:GetControllerID(), CONTROL_CANCEL) .. " " .. STRINGS.UI.HELP.BACK
end

return require("painel_servidor/proteger")("tela", Tela, Screen)
