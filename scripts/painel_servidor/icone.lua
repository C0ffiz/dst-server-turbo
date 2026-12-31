-- O ícone e o medidor ao lado dele. O ponteiro do ícone acompanha a carga do servidor: verde, amarelo, vermelho.
-- Clique abre o menu; segurar e arrastar muda de lugar.
-- Medidas na unidade do HUD, com o zero no canto de baixo à direita da tela.
local Widget = require("widgets/widget")
local ImageButton = require("widgets/imagebutton")
local Text = require("widgets/text")
local T = require("painel_servidor/textos")

local ATLAS = "images/painel_servidor.xml" -- o mod de cliente usa este arquivo com o desenho dele
local FIGURA = { "leve.tex", "puxado.tex", "pesado.tex" } -- por C.nivel(); sem medida, apagado.tex
local ESCALA = { .34, .45, .6 }         -- da figura, que tem 128 x 128
local LETRA = { 19, 22, 27 }
local MARFIM = { .95, .92, .84, 1 }
-- O primeiro lugar sem botão de outro mod em cima: ao lado do mapa, acima dele, e depois mais para dentro da tela.
local LUGARES = { { -130, 88 }, { -60, 140 }, { -182, 88 }, { -120, 142 }, { -182, 142 }, { -234, 88 } }
local PERTO = 42
local ARRASTOU = 7                      -- pixels; menos que isso é um clique tremido

local Icone = Class(Widget, function(self, cliente)
    Widget._ctor(self, "painel_servidor")
    self.c, self.atlas = cliente, cliente.atlas or ATLAS
    -- dois pontos para converter pixels em unidades, seja qual for o tamanho do HUD
    self.p0, self.p1 = self:AddChild(Widget("p0")), self:AddChild(Widget("p1"))
    self.p1:SetPosition(100, 0)

    self.texto = self:AddChild(Text(NEWFONT_OUTLINE, 20, ""))
    self.texto:SetClickable(false)
    self.texto:SetColour(unpack(MARFIM))
    self.texto:SetVAlign(ANCHOR_MIDDLE)
    self.texto:Hide() -- até saber de que lado ele fica

    self.botao = self:AddChild(ImageButton(self.atlas, "apagado.tex"))
    self.botao.clickoffset = Vector3(0, 0, 0)
    self.botao:SetTooltip(cliente.dica_icone or T.dica_icone)
    self.botao:SetOnDown(function() self:Segurar() end)
    self.botao:SetOnClick(function()
        if not self:Soltar() then cliente.abrir() end
    end)

    self:SetPosition(LUGARES[1][1], LUGARES[1][2])
    self.quadros, self.tempo = 0, 0
    self:StartUpdating()
end)

------------------------------------------------------------------
-- lugar
------------------------------------------------------------------

-- Pixels por unidade, e onde fica o zero. O motor só calcula a posição na tela ao fim de cada quadro: por isso isto é
-- lido antes de mexer no ícone, nunca logo depois.
function Icone:Medir()
    local a, b, p = self.p0:GetWorldPosition(), self.p1:GetWorldPosition(), self:GetPosition()
    local px = math.max(.01, (b.x - a.x) / 100)
    local largura, altura = TheSim:GetScreenSize()
    local mudou = px ~= self.px or largura ~= self.largura or altura ~= self.altura
    self.px, self.largura, self.altura = px, largura, altura
    self.zx, self.zy = a.x - p.x * px, a.y - p.y * px
    return mudou
end

function Icone:Raio()
    return 64 * ESCALA[self.c.opcoes.tamanho]
end

function Icone:Por(x, y)
    local r = self:Raio()
    self.x, self.y = math.clamp(x, r - self.largura / self.px, -r), math.clamp(y, r, self.altura / self.px - r)
    self:SetPosition(self.x, self.y)
    self:Lado()
end

-- Botão, ou figura do tamanho de um: há mods que fazem o próprio botão sem usar o do jogo.
-- O GetWorldScale dos widgets não serve: está no código do jogo, mas o programa não o tem, e a chamada derruba a partida.
local function parece_botao(w)
    if w.onclick ~= nil then return true end
    if w.inst.ImageWidget == nil then return false end
    local larg, alt = w.inst.ImageWidget:GetSize()
    local e = w:GetScale()
    larg, alt = math.abs((larg or 0) * e.x), math.abs((alt or 0) * e.y)
    return larg > PERTO * .3 and alt > PERTO * .3 and larg < PERTO * 4 and alt < PERTO * 4
end

-- Há algo assim à vista a menos de um ícone de distância?
local function ocupado(raiz, meu, x, y, perto)
    for _, w in pairs(raiz.children) do
        if w ~= meu and w.shown ~= false then
            if parece_botao(w) then
                local p = w:GetWorldPosition()
                if math.abs(p.x - x) < perto and math.abs(p.y - y) < perto then return true end
            end
            if ocupado(w, meu, x, y, perto) then return true end
        end
    end
    return false
end

function Icone:Lugar()
    local o = self.c.opcoes
    if o.x ~= nil then return self:Por(o.x, o.y) end
    for _, l in ipairs(LUGARES) do
        if not ocupado(self.c.controles, self, self.zx + l[1] * self.px, self.zy + l[2] * self.px, PERTO * self.px) then
            return self:Por(l[1], l[2])
        end
    end
    self:Por(LUGARES[1][1], LUGARES[1][2])
end

function Icone:Segurar()
    local m = TheInput:GetScreenPosition()
    self.arrasto = { mx = m.x, my = m.y, x = self.x, y = self.y }
end

function Icone:Arrastar()
    local a, m = self.arrasto, TheInput:GetScreenPosition()
    local dx, dy = m.x - a.mx, m.y - a.my
    if a.mexeu or dx * dx + dy * dy >= ARRASTOU * ARRASTOU then
        a.mexeu = true
        self:Por(a.x + dx / self.px, a.y + dy / self.px)
    end
end

-- Devolve true se foi um arrasto, e não um clique.
function Icone:Soltar()
    local mexeu = self.arrasto ~= nil and self.arrasto.mexeu
    self.arrasto = nil
    if mexeu then
        local o = self.c.opcoes
        o.x, o.y = math.floor(self.x + .5), math.floor(self.y + .5)
        self.c.guardar()
        self.soltou = GetStaticTime()
    end
    -- o jogo pode avisar o clique logo depois de o arrasto já ter terminado
    return mexeu or self.soltou ~= nil and GetStaticTime() - self.soltou < .2
end

------------------------------------------------------------------
-- medidor
------------------------------------------------------------------

-- O texto fica do lado de dentro da tela.
function Icone:Lado()
    local n = self.c.opcoes.tamanho
    local esquerda = self.zx + self.x * self.px > self.largura / 2
    local w, h = 320, LETRA[n] * 3 + 8
    self.texto:SetSize(LETRA[n])
    self.texto:SetRegionSize(w, h)
    self.texto:SetHAlign(esquerda and ANCHOR_RIGHT or ANCHOR_LEFT)
    self.texto:SetPosition((esquerda and -1 or 1) * (self:Raio() + 6 + w / 2), 0)
    self.texto:Show()
end

-- Mudou uma opção ou chegou uma medida.
function Icone:Atualizar()
    local c = self.c
    if self.tamanho ~= c.opcoes.tamanho then
        self.tamanho = c.opcoes.tamanho
        self.botao:SetNormalScale(ESCALA[self.tamanho])
        self.botao:SetFocusScale(ESCALA[self.tamanho] * 1.15)
        if self.x ~= nil then self:Por(self.x, self.y) end
    end
    local figura = FIGURA[c.nivel()] or "apagado.tex"
    if self.figura ~= figura then
        self.figura = figura
        self.botao:SetTextures(self.atlas, figura)
    end
    self:Medidor()
end

function Icone:Medidor()
    local c = self.c
    local modo, m = c.opcoes.medidor, c.m
    local texto = ""
    if modo == 1 then
        texto = m ~= nil and string.format(T.linha, T.porcento(m.uso), c.ping()) or string.format(T.linha_sem, c.ping())
    elseif modo == 2 then
        local linhas = { string.format(T.completo[3], c.ping(), c.fps ~= nil and T.numero(c.fps) or "-") }
        if m ~= nil then
            table.insert(linhas, 1, string.format(T.completo[2], T.numero(m.ms, 1), T.numero(m.pior)))
            table.insert(linhas, 1, string.format(T.completo[1], ({ T.leve_estado, T.puxado_estado, T.pesado_estado })[c.nivel()], T.porcento(m.uso)))
        end
        texto = table.concat(linhas, "\n")
    end
    self.texto:SetString(texto)
end

function Icone:OnUpdate(dt)
    self.quadros, self.tempo = self.quadros + 1, self.tempo + dt
    if self.x == nil then -- primeiro quadro na tela
        self:Medir()
        self:Lugar()
        if self.x == nil then self:Por(LUGARES[1][1], LUGARES[1][2]) end
    end
    if self.tempo >= 1 then
        self.c.fps = self.quadros / self.tempo
        self.quadros, self.tempo = 0, 0
        self:Medidor() -- o ping e o FPS mudam mesmo sem medida nova do servidor
        if self.arrasto == nil and self:Medir() then self:Lugar() end -- mudou a janela ou o tamanho do HUD
    end
    if self.arrasto ~= nil then
        if TheSim:GetDigitalControl(CONTROL_PRIMARY) then
            self:Arrastar()
        else
            self:Soltar() -- soltou fora do ícone
        end
    end
end

return require("painel_servidor/proteger")("icone", Icone, Widget)
