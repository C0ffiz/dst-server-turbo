-- O menu: "Para mim", "Gráficos", "Servidor" e, só para o administrador, "Para todos". A partida continua com ele aberto.
local Screen = require("widgets/screen")
local Widget = require("widgets/widget")
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local Text = require("widgets/text")
local HeaderTabs = require("widgets/redux/headertabs")
local TEMPLATES = require("widgets/redux/templates")
local T = require("painel_servidor/textos")

local JANELA_W, JANELA_H = 680, 470
local LARGA_W = 830                     -- na página dos gráficos, que tem duas colunas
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
    self.dica:SetPosition(0, -168)
    self.dica:EnableWordWrap(true)
    self.dica:SetHAlign(ANCHOR_MIDDLE)
    self.dica:SetVAlign(ANCHOR_MIDDLE)

    self.fechar = self.raiz:AddChild(TEMPLATES.StandardButton(function() self:Fechar() end, T.fechar, { 150, 42 }))
    self.fechar:SetPosition(0, -JANELA_H / 2 + 4)

    self:Montar("mim")
    self.inst:DoPeriodicTask(1, function() self:Quadros() end)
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

-- Uma linha: nome à esquerda, escolha à direita. m = medidas: largura, altura, da escolha e da letra
local INTEIRA = { w = LINHA_W, h = LINHA_H, giro = 250, giro_h = 38, letra = 25 }
local METADE = { w = 390, h = 32, giro = 160, giro_h = 30, letra = 22 }

function Tela:Linha(x, y, m, nome, dica, opcoes, valor, mudou)
    local l = self.pagina:AddChild(Widget("opcao"))
    l:SetPosition(x, y)
    l:AddChild(TEMPLATES.ListItemBackground(m.w, m.h))
    local espaco = m.w - m.giro - 30
    l.nome = rotulo(l, nome, -m.w / 2 + 15 + espaco / 2, 0, espaco, nil, nil, m.letra)
    l.giro = l:AddChild(TEMPLATES.StandardSpinner(opcoes, m.giro, m.giro_h, CHATFONT, m.letra, mudou, UICOLOURS.GOLD_SELECTED))
    l.giro:SetPosition(m.w / 2 - 10 - m.giro / 2, 0)
    escolher(l.giro, valor)
    l.focus_forward = l.giro
    l:SetOnGainFocus(function() self:Dica() end)
    l:SetOnLoseFocus(function() self:Dica() end)
    l.dica = dica
    self.linhas[#self.linhas + 1] = l
    return l
end

-- opcoes = { { text, data }, ... }
function Tela:Opcao(n, ...)
    return self:Linha(0, TOPO - (n - 1) * PASSO, INTEIRA, ...)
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

-- o nome que o próprio jogo dá a uma opção, sem os dois-pontos
local function nome_do_jogo(chave)
    -- em francês há um espaço que não quebra a linha antes deles, e ele ocupa mais de um byte
    return (STRINGS.UI.OPTIONS[chave]:gsub(": *$", ""):gsub("：$", ""):gsub("\194\160$", ""):gsub("\226\128\175$", ""):gsub(" +$", ""))
end

function Tela:Mim()
    local c = self.c
    self.nota = T.nota_mim
    local o = c.opcoes
    self:Opcao(1, T.medidor, T.medidor_dica, lista(T.medidor_opcoes, 0), o.medidor, function(v) c.mudar("medidor", v) end)
    self:Opcao(2, T.avisar, T.avisar_dica, sim_nao(T.sim, T.nao), o.avisar, function(v) c.mudar("avisar", v) end)
    self.juntar = self:Opcao(3, T.juntar, T.juntar_dica, sim_nao(T.sim, T.nao), o.juntar, function(v) c.mudar("juntar", v) end)

    -- a mesma opção do menu do jogo, com os nomes que o jogo dá
    local O = STRINGS.UI.OPTIONS
    self:Opcao(4, nome_do_jogo("MOVEMENTPREDICTION"), T.previsao_dica,
        sim_nao(O.MOVEMENTPREDICTION_ENABLED, O.MOVEMENTPREDICTION_DISABLED), Profile:GetMovementPredictionEnabled() == true,
        function(v) c.compensar_atraso(v) end)
    self:Opcao(5, T.tamanho, T.tamanho_dica, lista(T.tamanho_opcoes, 1), o.tamanho, function(v) c.mudar("tamanho", v) end)
end

function Tela:Graficos()
    local c, G = self.c, self.c.graficos
    self.nota = T.nota_graficos
    self.grade = { {}, {} } -- na primeira linha, o preset e o FPS; embaixo, as opções em duas colunas
    local liga = sim_nao(T.ligado, T.desligado)
    local quanto = {}
    for i, v in ipairs(G.QUANTIAS) do quanto[i] = { text = v > 0 and T.quantias[i] or T.desligado, data = v } end

    local function linha(coluna, n, ...)
        local l = self:Linha((coluna * 2 - 3) * (METADE.w / 2 + 4), TOPO + 12 - (n - 1) * 33, METADE, ...)
        self.grade[coluna][n] = l
        return l
    end
    local function opcao(coluna, n, nome, texto, dica, opcoes)
        local l = linha(coluna, n, texto, dica, opcoes, G.opcoes[nome], function(v)
            c.mudar_grafico(nome, v)
            self:Preset()
        end)
        l.grafico = nome
        return l
    end

    self.presets = {}
    for i, p in ipairs(G.PRESETS) do self.presets[i] = { text = T.presets[i], data = p.nome } end
    self.preset = linha(1, 1, T.preset, T.preset_dica, self.presets, nil, function(nome)
        if nome == nil then return end
        c.escolher_preset(nome)
        for _, l in ipairs(self.linhas) do
            if l.grafico ~= nil then escolher(l.giro, G.opcoes[l.grafico]) end
        end
        self:Preset()
    end)
    self.preset.nome:SetColour(unpack(UICOLOURS.GOLD_SELECTED))

    local dicas = STRINGS.UI.OPTIONS.TOOLTIPS
    local sombras = opcao(1, 2, "sombras", T.sombras, G.tem_sombras() and T.sombras_dica or T.indisponivel, liga)
    if not G.tem_sombras() then sombras.giro:Disable() end
    opcao(1, 3, "copas", nome_do_jogo("DYNAMIC_TREE_SHADOWS"), dicas.DYNAMIC_TREE_SHADOWS, liga)
    opcao(1, 4, "copas_tela", T.copas_tela, T.copas_tela_dica, liga)
    opcao(1, 5, "folhas", T.folhas, T.folhas_dica, liga)
    opcao(1, 6, "bordas", T.bordas, T.bordas_dica, liga)
    opcao(1, 7, "brilho", nome_do_jogo("BLOOM"), dicas.BLOOM, liga)
    opcao(1, 8, "distorcao", nome_do_jogo("DISTORTION"), dicas.DISTORTION, liga)
    opcao(2, 2, "chuva", T.chuva, T.chuva_dica, quanto)
    opcao(2, 3, "neve", T.neve, T.neve_dica, quanto)
    opcao(2, 4, "polen", T.polen, T.polen_dica, quanto)
    opcao(2, 5, "particulas", T.particulas, T.particulas_dica, quanto)
    opcao(2, 6, "ondas", T.ondas, T.ondas_dica, quanto)
    linha(2, 7, nome_do_jogo("SMALLTEXTURES"), T.texturas_dica, liga, G.texturas_pequenas(), function(v) G.texturas_pequenas(v) end)

    -- para ver o efeito de cada escolha na hora
    self.quadros = rotulo(self.pagina, "", METADE.w / 2 + 4, TOPO + 12, METADE.w - 30, nil, UICOLOURS.IVORY, 23)
    self:Quadros()
    self:Preset()
end

-- "Do meu jeito" só aparece na lista enquanto as escolhas não são as de nenhum preset
function Tela:Preset()
    local atual = self.c.graficos.preset()
    local lista = atual ~= nil and self.presets or { { text = T.preset_meu }, unpack(self.presets) }
    local giro = self.preset.giro
    giro:SetOptions(lista)
    giro:SetSelectedIndex(1)
    if atual ~= nil then escolher(giro, atual) end
end

function Tela:Quadros()
    if self.quadros == nil then return end
    self.quadros:SetString(T.fps .. ": " .. (self.c.fps ~= nil and T.numero(self.c.fps) or "-"))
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

local PAGINAS = { mim = "Mim", graficos = "Graficos", servidor = "Servidor", todos = "Todos" }

function Tela:Montar(qual)
    local abas = { "mim", "graficos", "servidor", self.c.srv.admin and "todos" or nil }
    if qual == "todos" and #abas < 4 then qual = "mim" end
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
    self.numeros, self.barra, self.juntar, self.grade, self.preset, self.quadros = nil, nil, nil, nil, nil, nil
    local largura = qual == "graficos" and LARGA_W or JANELA_W
    self.janela:SetSize(largura, JANELA_H)
    self.dica:SetRegionSize(largura - 70, 48)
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
    if self.grade ~= nil then -- duas colunas embaixo do preset
        local e, d = unpack(self.grade)
        d[1] = e[1]
        for i, coluna in ipairs(self.grade) do
            local outra = self.grade[3 - i]
            for n = i, #coluna do
                coluna[n]:SetFocusChangeDir(MOVE_UP, coluna[n - 1] or self.abas)
                coluna[n]:SetFocusChangeDir(MOVE_DOWN, coluna[n + 1] or self.fechar)
                coluna[n]:SetFocusChangeDir(i == 1 and MOVE_RIGHT or MOVE_LEFT, outra[math.clamp(n, 2, #outra)])
            end
        end
        self.fechar:SetFocusChangeDir(MOVE_UP, e[#e])
    end
    self.default_focus = self.linhas[1] or self.abas
end

------------------------------------------------------------------
-- o que chega do servidor com o menu aberto
------------------------------------------------------------------

function Tela:Atualizar()
    local srv = self.c.srv
    if (srv.admin and 4 or 3) ~= #self.nomes then return self:Montar(self.atual) end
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
