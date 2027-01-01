-- O menu: "Para mim", "Mundo", "Tela", "Mods", "Servidor" e, só para o administrador, "Para todos". Com o mod de cliente também
-- ligado, a página "Meu PC", que é dele. A partida continua com ele aberto.
-- O mod de cliente (dst-client-turbo) usa este mesmo arquivo: o que muda entre os dois vem do objeto cliente (abas, titulo, meu_pc).
local Screen = require("widgets/screen")
local Widget = require("widgets/widget")
local Image = require("widgets/image")
local ImageButton = require("widgets/imagebutton")
local Text = require("widgets/text")
local HeaderTabs = require("widgets/redux/headertabs")
local TEMPLATES = require("widgets/redux/templates")
local T = require("painel_servidor/textos")

local JANELA_W, JANELA_H = 1000, 470
local LINHA_W, LINHA_H, PASSO = 590, 46, 50
local TOPO = 98                         -- centro da primeira linha
local COLUNA, LADO = 288, 318           -- nas páginas em três colunas: a largura, e o centro das de fora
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
    self.janela = self.raiz:AddChild(TEMPLATES.RectangleWindow(JANELA_W, JANELA_H, cliente.titulo or T.titulo))
    self.janela:SetBackgroundTint(.09, .07, .05, .92)

    self.dica = self.raiz:AddChild(Text(CHATFONT, 21, "", UICOLOURS.IVORY))
    self.dica:SetRegionSize(JANELA_W - 70, 48)
    self.dica:SetPosition(0, -168)
    self.dica:EnableWordWrap(true)
    self.dica:SetHAlign(ANCHOR_MIDDLE)
    self.dica:SetVAlign(ANCHOR_MIDDLE)

    self.fechar = self.raiz:AddChild(TEMPLATES.StandardButton(function() self:Fechar() end, T.fechar, { 150, 42 }))
    self.fechar:SetPosition(0, -JANELA_H / 2 + 4)

    self:Montar(cliente.abas()[1])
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
    if self.lista ~= nil then
        for _, w in ipairs(self.lista:GetListWidgets()) do
            if w.fundo.focus and w.mod ~= nil then texto = w.mod.aviso or w.dica end
        end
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

function Tela:Botao(y, texto, dica, fn, x, w)
    local b = self.pagina:AddChild(TEMPLATES.StandardButton(fn, texto, { w or 330, 44 }))
    b:SetPosition(x or 0, y)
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

-- As duas páginas do que cada um vê: na primeira linha, o preset e o FPS; embaixo, as opções em duas colunas.
local PAGINA_DE = {
    mundo = { { "sombras", "copas", "arvores", "plantas", "folhas", "ondas", "particulas" },
        { "chuva", "neve", "neve_chao", "polen", "luz_dia", "luz_tarde", "luz_noite" } },
    tela = { { "copas_tela", "gotas_tela", "bordas", "dano", "frio_calor", "nuvens", "tremor", "seguir" },
        { "sanidade", "cores", "brilho", "distorcao", "claroes", "giro", "texturas" } },
}
-- as que o jogo também tem usam o nome e a explicação dele
local DO_JOGO = { copas = "DYNAMIC_TREE_SHADOWS", brilho = "BLOOM", distorcao = "DISTORTION", tremor = "SCREENSHAKE", claroes = "SCREEN_FLASH_INTENSITY",
    texturas = "SMALLTEXTURES" }

-- os valores de uma opção com os textos deles
local function escolhas(nome, valores)
    local r = {}
    for i, v in ipairs(valores) do
        local texto
        if type(v) == "boolean" then
            texto = v and T.ligado or T.desligado
        elseif nome == "giro" then
            texto = v == 0 and T.direto or v == 100 and T.desligado or string.format("+%d%%", v - 100)
        elseif nome:find("^luz_") then
            texto = v == 0 and T.quantias[1] or string.format("+%d%%", v)
        else
            texto = v > 0 and T.quantias[i] or T.desligado
        end
        r[i] = { text = texto, data = v }
    end
    return r
end

function Tela:Visual(qual)
    local c, G = self.c, self.c.graficos
    self.nota = c.nota_graficos or T.nota_graficos
    self.grade = { {}, {} }
    -- cabem 8 linhas de 33; com mais, ficam mais juntas
    local passo = math.min(33, 7 * 33 / math.max(#PAGINA_DE[qual][1], #PAGINA_DE[qual][2]))
    local medida = { w = METADE.w, h = math.min(METADE.h, passo - 1), giro = METADE.giro, giro_h = math.min(METADE.giro_h, passo - 1), letra = METADE.letra }
    local function linha(coluna, n, ...)
        local l = self:Linha((coluna * 2 - 3) * (METADE.w / 2 + 4), TOPO + 12 - (n - 1) * passo, medida, ...)
        self.grade[coluna][n] = l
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
    -- para ver o efeito de cada escolha na hora
    self.quadros = rotulo(self.pagina, "", METADE.w / 2 + 4, TOPO + 12, METADE.w - 30, nil, UICOLOURS.IVORY, 23)

    for coluna, nomes in ipairs(PAGINA_DE[qual]) do
        for i, nome in ipairs(nomes) do
            local jogo = DO_JOGO[nome]
            local titulo = jogo ~= nil and nome_do_jogo(jogo) or T[nome]
            local dica = T[nome .. "_dica"] or jogo ~= nil and STRINGS.UI.OPTIONS.TOOLTIPS[jogo] or T.luz_dica
            if nome == "texturas" then
                linha(coluna, i + 1, titulo, dica, escolhas(nome, { false, true }), G.texturas_pequenas(), function(v) G.texturas_pequenas(v) end)
            elseif not G.no_jogo(nome) then
                local l = linha(coluna, i + 1, titulo, T.no_jogo, { { text = T.desligado, data = false } }, false, function() end)
                l.giro:Disable()
            else
                local pode = G.pode(nome)
                local l = linha(coluna, i + 1, titulo, pode and dica or T.indisponivel, escolhas(nome, G.VALORES[nome]), G.opcoes[nome], function(v)
                    c.mudar_grafico(nome, v)
                    self:Preset()
                end)
                l.grafico = nome
                if not pode then l.giro:Disable() end
            end
        end
    end
    -- a que só existe com o mod de cliente: fica embaixo do giro, que é parecido
    local meu = qual == "tela" and c.meu_pc() or nil
    if meu ~= nil and meu.na_tela ~= nil then
        meu.na_tela(self, function(...) return linha(2, #PAGINA_DE[qual][2] + 2, ...) end)
    end
    self:Quadros()
    self:Preset()
end

local MOD_W, MOD_H = 460, 40

-- Os mods de cliente do próprio jogador. Clicar troca; vale quando ele reconectar.
function Tela:Mods()
    local M = require("painel_servidor/mods")
    local mods = M.lista() or {}
    self.nota = #mods > 0 and T.nota_mods or T.mods_nenhum

    local function pintar(w)
        local mod = w.mod
        local sim = M.ligado(mod)
        w.estado:SetString(sim and T.ligado or T.desligado)
        w.estado:SetColour(unpack(sim and CORES[1] or UICOLOURS.IVORY_70))
        w.nome:SetColour(unpack(M.mudou(mod) and UICOLOURS.GOLD_SELECTED or UICOLOURS.GOLD))
    end
    local function criar(_, i)
        local w = Widget("mod" .. i)
        w.fundo = w:AddChild(TEMPLATES.ListItemBackground(MOD_W - 10, MOD_H - 4, function()
            if w.mod == nil then return end
            local faltam = M.trocar(w.mod) or {}
            w.mod.aviso = #faltam > 0 and string.format(T.mods_faltam, #faltam) or nil
            for _, outra in ipairs(self.lista:GetListWidgets()) do if outra.mod ~= nil then pintar(outra) end end
            self:Aplicar(M.mudancas(mods))
            self:Dica()
        end))
        w.fundo.move_on_click = true
        w.nome = rotulo(w, "", -55, 0, MOD_W - 150, nil, nil, 22)
        w.estado = rotulo(w, "", MOD_W / 2 - 65, 0, 100, ANCHOR_RIGHT, UICOLOURS.IVORY, 22)
        w.fundo:SetOnGainFocus(function() self:Dica() end)
        w.fundo:SetOnLoseFocus(function() self:Dica() end)
        w.focus_forward = w.fundo
        return w
    end
    local function mostrar(_, w, mod)
        w.mod = mod
        if mod == nil then return w:Hide() end
        w.dica = mod.titulo .. (mod.versao ~= "" and "  " .. mod.versao or "") .. (mod.autor ~= "" and "  (" .. mod.autor .. ")" or "")
            .. (mod.barrado and "\n" .. T.mods_barrado or "")
        w.nome:ResetRegionSize() -- com a caixa posta, o jogo mede a caixa em vez do texto, e não corta
        w.nome:SetTruncatedString(mod.titulo, MOD_W - 160, nil, true)
        w.nome:SetRegionSize(MOD_W - 150, 34)
        w:Show()
        pintar(w)
        if w.fundo.focus and self.lista ~= nil then self:Dica() end -- rolou debaixo do mouse
    end
    self.lista = self.pagina:AddChild(TEMPLATES.ScrollingGrid(mods, { context = {}, widget_width = MOD_W, widget_height = MOD_H, num_visible_rows = 6,
        num_columns = 2, item_ctor_fn = criar, apply_fn = mostrar, scrollbar_offset = 12, scrollbar_height_offset = -50, peek_percent = 0 }))
    self.lista:SetPosition(-8, -4)

    self.aplicar = self.pagina:AddChild(TEMPLATES.StandardButton(function() self:Reconectar() end, T.reconectar_aplicar, { 300, 42 }))
    self.aplicar:SetPosition(290, -JANELA_H / 2 + 4)
    self:Aplicar(M.mudancas(mods))
end

function Tela:Aplicar(quantas)
    local pode = quantas > 0 and self.c.reconectar.pode()
    if quantas > 0 and not pode then self.nota = self.c.reconectar.falta_superficie() and T.mods_suba or T.mods_sem_volta end
    if pode then self.aplicar:Show() else self.aplicar:Hide() end
    self.fechar:SetFocusChangeDir(MOVE_RIGHT, pode and self.aplicar or nil)
end

function Tela:Reconectar()
    local R = self.c.reconectar
    local texto = R.mundo_proprio() and T.reconectar_mundo or T.reconectar_texto .. (R.tem_senha() and " " .. T.reconectar_senha or "")
    TheFrontEnd:PushScreen(require("screens/redux/popupdialog")(T.reconectar_aplicar, texto, {
        { text = T.reconectar, cb = function()
            TheFrontEnd:PopScreen()
            R.reconectar()
        end },
        { text = STRINGS.UI.SERVERLISTINGSCREEN.CANCEL, cb = function() TheFrontEnd:PopScreen() end },
    }))
end

function Tela:Mundo() self:Visual("mundo") end
function Tela:NaTela() self:Visual("tela") end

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

-- Uma linha de números: nome e valor. coluna: -1, 0 ou 1; n: a altura, em linhas. Devolve o valor.
function Tela:Numero(coluna, n, texto, valor, cor)
    local x, y = coluna * LADO, TOPO + 6 - (n - 1) * 32
    rotulo(self.pagina, texto, x - (COLUNA - 200) / 2, y, 200, nil, nil, 23)
    local v = rotulo(self.pagina, valor or "-", x + (COLUNA - 140) / 2, y, 140, ANCHOR_RIGHT, cor or UICOLOURS.IVORY, 23)
    return v
end

function Tela:Cabeca(coluna, n, texto)
    return rotulo(self.pagina, texto, coluna * LADO, TOPO + 6 - (n - 1) * 32, COLUNA, nil, UICOLOURS.GOLD_SELECTED, 25)
end

function Tela:Servidor()
    local c, n = self.c, {}
    local info = c.srv.info or {}
    self.numeros = n
    n.carga = self:Numero(-1, 1, T.carga)
    local fundo = barra(self.pagina, { 1, 1, 1, .12 })
    fundo:SetSize(COLUNA, 8)
    fundo:SetPosition(-LADO, TOPO - 14)
    self.barra = barra(self.pagina, CORES[1])
    self.barra:Hide()
    n.ciclo = self:Numero(-1, 2.3, T.ciclo)
    n.pior = self:Numero(-1, 3.3, T.pior)
    n.ritmo = self:Numero(-1, 4.3, T.ritmo)
    local i = 5.3
    if info.memoria then
        n.memoria = self:Numero(-1, i, T.memoria)
        i = i + 1
    end
    n.jogadores = self:Numero(-1, i, T.jogadores)
    if info.rede ~= nil then
        i = i + 1
        self:Numero(-1, i, T.rede, tostring(info.rede))
    end
    self:Numero(-1, i + 1, T.parte, c.srv.caverna and T.caverna or T.superficie)

    self:Cabeca(0, 1, T.otimizacoes)
    local otimizacoes = c.otimizacoes()
    for j, l in ipairs(otimizacoes) do
        self:Numero(0, j + 1, T[l.nome], l.valor or l.ligada and T.ligado or l.falta and T.inativo or T.desligado,
            l.ligada and CORES[l.meia and 2 or 1] or l.falta and CORES[2] or UICOLOURS.IVORY_70)
    end
    if info.metade ~= nil and c.srv.admin then self.nota = string.format(T.nota_scripts, info.metade) end
    if c.falta() then
        self.nota = T.nota_ativar
        self.ativar = self:Botao(TOPO - 6.4 * 32, T.como_ativar, T.nota_ativar, function() self:Ativar(T.ativar_texto, c.guia()) end, 0, COLUNA)
    end

    self:Cabeca(1, 1, T.no_seu_pc)
    n.ping = self:Numero(1, 2, T.ping)
    n.fps = self:Numero(1, 3, T.fps)
    -- O que falta neste PC são duas peças separadas: cada uma tem a sua linha, e o seu botão leva ao lugar dela.
    local mod, oferecer = c.mod_cliente() ~= nil, info.cliente == true -- o dono pode preferir não falar disto
    local motor, outras = c.meu_motor()
    local linha = 4
    if mod or oferecer then
        self:Numero(1, linha, T.mod_cliente, mod and T.ligado or T.inativo, CORES[mod and 1 or 2])
        linha = linha + 1
    end
    if motor == "inteiro" or motor == "metade" or motor == "nada" and oferecer then
        self:Numero(1, linha, T.motor, motor == "inteiro" and T.ligado or motor == "metade" and T.so_scripts or T.inativo, CORES[motor == "inteiro" and 1 or 2])
        linha = linha + 1
        if motor == "metade" and self.nota == nil then self.nota = string.format(T.nota_scripts, outras) end
    end
    if oferecer then
        local y = TOPO - (linha - .6) * 32
        if not mod then
            self.ativar_mod = self:Botao(y, T.mod_na_oficina, T.nota_cliente, function() VisitURL(c.pagina_do_mod) end, LADO, COLUNA)
            y = y - 46
        end
        if motor == "nada" then
            self.ativar_motor = self:Botao(y, T.motor_no_github, T.nota_ativar, function() self:Ativar(T.motor_texto, c.pagina_do_motor, T.motor) end, LADO, COLUNA)
        end
    end
    self:Numeros()
end

-- O que falta vem num programa à parte, que um mod não pode instalar: o jogo não deixa, e é o que impede um mod de pôr um
-- vírus no PC de alguém. Daqui só se abre o guia, no navegador de quem pediu.
function Tela:Ativar(texto, endereco, titulo)
    TheFrontEnd:PushScreen(require("screens/redux/popupdialog")(titulo or T.como_ativar, texto, {
        { text = T.abrir_guia, cb = function()
            TheFrontEnd:PopScreen()
            VisitURL(endereco)
        end },
        { text = T.agora_nao, cb = function() TheFrontEnd:PopScreen() end },
    }, nil, "big", "dark_wide"))
end

-- A página do mod de cliente: quem a desenha é ele, com as peças daqui.
function Tela:MeuPC()
    self.c.meu_pc().montar(self)
end

function Tela:Todos()
    local c, op = self.c, self.c.srv.opcoes
    self.nota = T.nota_todos
    local n = 0
    local todas = { { "juntar_itens", T.juntar_todos, T.juntar_todos_dica }, { "leve", T.leve, T.leve_dica } }
    if op.salvar_sem_travar ~= nil then todas[3] = { "salvar_sem_travar", T.salvar, T.salvar_dica } end
    for _, l in ipairs(todas) do
        n = n + 1
        local nome = l[1]
        self[nome] = self:Opcao(n, l[2], op[nome] ~= nil and l[3] or T.indisponivel, sim_nao(T.ligado, T.desligado), op[nome] == true, function(v)
            c.pedir_para_todos(nome, v)
        end)
        if op[nome] == nil then self[nome].giro:Disable() end
    end
    self:Botao(TOPO - 3.3 * PASSO, T.salvar_agora, T.salvar_agora_dica, function() c.salvar_agora() end)
end

local PAGINAS = { mim = "Mim", mundo = "Mundo", tela = "NaTela", mods = "Mods", servidor = "Servidor", todos = "Todos", meu_pc = "MeuPC" }

function Tela:Montar(qual)
    local abas = self.c.abas()
    if not table.contains(abas, qual) then qual = abas[1] end
    if self.abas == nil or #self.nomes ~= #abas then
        if self.abas ~= nil then self.abas:Kill() end
        local itens = {}
        for i, nome in ipairs(abas) do
            itens[i] = { text = T["aba_" .. nome], cb = function() self:Montar(nome) end }
        end
        self.nomes = abas
        self.abas = self.raiz:AddChild(HeaderTabs(itens))
        self.abas:SetPosition(0, JANELA_H / 2 - 88)
        if #abas > 6 then self.abas:SetScale(6 / #abas * 1.02) end -- o jogo dá sempre a mesma largura a cada uma
        for i, nome in ipairs(abas) do if nome == qual then self.abas:SelectButton(i) end end
    end

    if self.pagina ~= nil then self.pagina:Kill() end
    self.atual, self.linhas, self.nota = qual, {}, nil
    self.numeros, self.barra, self.juntar, self.grade, self.preset, self.quadros = nil, nil, nil, nil, nil, nil
    self.lista, self.aplicar, self.ativar, self.ativar_mod, self.ativar_motor = nil, nil, nil, nil, nil
    self.juntar_itens, self.leve, self.salvar_sem_travar = nil, nil, nil
    self.fechar:SetFocusChangeDir(MOVE_RIGHT, nil)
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
    if self.lista ~= nil then
        self.abas:SetFocusChangeDir(MOVE_DOWN, self.lista)
        self.lista:SetFocusChangeDir(MOVE_UP, self.abas)
        self.lista:SetFocusChangeDir(MOVE_DOWN, self.fechar)
        self.fechar:SetFocusChangeDir(MOVE_UP, self.lista)
        self.aplicar:SetFocusChangeDir(MOVE_LEFT, self.fechar)
        self.aplicar:SetFocusChangeDir(MOVE_UP, self.lista)
    end
    self.default_focus = self.linhas[1] or self.lista or self.abas
end

------------------------------------------------------------------
-- o que chega do servidor com o menu aberto
------------------------------------------------------------------

function Tela:Atualizar()
    local srv = self.c.srv
    if #self.c.abas() ~= #self.nomes then return self:Montar(self.atual) end
    local op = srv ~= nil and srv.opcoes or nil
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
            if op[nome] ~= nil and self[nome] ~= nil then escolher(self[nome].giro, op[nome]) end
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
    if n.memoria ~= nil then n.memoria:SetString(m.memoria > 0 and T.numero(m.memoria / 1024, 1) .. " GB" or "-") end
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

-- para a página do mod de cliente
Tela.PECAS = { rotulo = rotulo, escolher = escolher, barra = barra, lista = lista, sim_nao = sim_nao, CORES = CORES, METADE = METADE, TOPO = TOPO, COLUNA = COLUNA, LADO = LADO,
    na_tela = true } -- a página Tela tem lugar para a linha dele

return require("painel_servidor/proteger")("tela", Tela, Screen)
