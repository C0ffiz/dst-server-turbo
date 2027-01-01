-- O que cada jogador vê, só na tela dele e só neste servidor. O primeiro valor de cada opção é o jogo como está, com o que ele
-- escolheu nas opções do jogo: nada daqui é gravado lá, e ao sair do servidor tudo volta. A exceção são as texturas pequenas, que
-- são a própria opção do jogo; por isso os presets não mexem nelas.
local easing = require("easing")
local Camera = require("cameras/followcamera")
local proteger = require("painel_servidor/proteger")

local LIGA, QUANTO = { true, false }, { 100, 50, 25, 0 }
local LUZ = { 0, 1, 5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100 } -- na tela: Normal, +1%... +100%
-- % da velocidade do jogo: 100 = como o jogo, 500 = 5 vezes; 0 = direto para o novo ângulo. Na tela: Desligado, +10%... +400%, Direto
local GIRO = { 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200, 250, 300, 350, 400, 500, 0 }
local VALORES = {
    -- o mundo
    sombras = LIGA, copas = LIGA, arvores = LIGA, plantas = LIGA, folhas = LIGA, ondas = QUANTO, particulas = QUANTO,
    chuva = QUANTO, neve = QUANTO, neve_chao = LIGA, polen = QUANTO, luz_dia = LUZ, luz_tarde = LUZ, luz_noite = LUZ,
    -- a tela
    copas_tela = LIGA, gotas_tela = LIGA, bordas = LIGA, dano = LIGA, frio_calor = LIGA, nuvens = LIGA, tremor = LIGA,
    sanidade = LIGA, cores = LIGA, brilho = LIGA, distorcao = LIGA, claroes = LIGA, giro = GIRO, seguir = { false, true },
}
local NORMAL, op = {}, {}
for nome, valores in pairs(VALORES) do NORMAL[nome], op[nome] = valores[1], valores[1] end

local G = { opcoes = op, VALORES = VALORES }

-- Os presets não mexem na luz, que é gosto e muda a dificuldade da noite, nem em como a câmera acompanha.
local FORA = { luz_dia = true, luz_tarde = true, luz_noite = true, seguir = true }

-- só o que muda em relação ao normal
G.PRESETS = {
    { nome = "normal" },
    { nome = "leve", copas = false, gotas_tela = false, distorcao = false, giro = 300, chuva = 50, neve = 50, polen = 50, ondas = 50 },
    { nome = "desempenho", copas = false, arvores = false, plantas = false, folhas = false, copas_tela = false, gotas_tela = false,
        bordas = false, nuvens = false, tremor = false, brilho = false, distorcao = false, claroes = false, giro = 0,
        chuva = 25, neve = 25, polen = 0, particulas = 50, ondas = 0 },
    -- o fogo não some: sem chama não dá para ver se a tocha está acesa
    { nome = "minimo", sombras = false, copas = false, arvores = false, plantas = false, folhas = false, copas_tela = false,
        gotas_tela = false, bordas = false, dano = false, frio_calor = false, nuvens = false, tremor = false, sanidade = false, cores = false,
        brilho = false, distorcao = false, claroes = false, giro = 0, chuva = 0, neve = 0, neve_chao = false, polen = 0,
        particulas = 25, ondas = 0 },
}

local function do_preset(p, nome)
    if p[nome] ~= nil then return p[nome] end
    return NORMAL[nome]
end

local aplicar = {} -- o que fazer quando uma opção muda
local nada = function() end

------------------------------------------------------------------
-- partículas: cada emissor do jogo é chamado menos vezes. Vale na hora, também para os que já existem.
------------------------------------------------------------------

local GRUPO = { rain = "chuva", caverain = "chuva", caveacidrain = "chuva", lunarhail = "chuva", snow = "neve", pollen = "polen" }
-- machucam: nunca somem de todo
local PERIGO = { caveacidrain = true, lunarhail = true }
-- mostram um perigo ou um inimigo: ficam sempre inteiras
local AVISO = { miasma_cloud_fx = true, miasma_cloud_fx_thin = true, miasma_cloud_fx_border = true, miasma_ember_fx = true,
    lunar_goop_cloud_fx = true, itemmimic_revealed = true, itemmimic_revealed_shadow = true, charlie_boss_trial = true,
    vault_decon_mister_fx = true }

local conta = setmetatable({}, { __mode = "k" })

local function emite(inst)
    local prefab = inst.prefab
    if prefab ~= nil and AVISO[prefab] then return true end
    local quanto = op[prefab ~= nil and GRUPO[prefab] or "particulas"]
    if quanto < 25 and prefab ~= nil and PERIGO[prefab] then quanto = 25 end
    if quanto >= 100 then return true end
    local soma = (conta[inst] or 0) + quanto
    conta[inst] = soma >= 100 and soma - 100 or soma
    return soma >= 100
end

local adicionar = EmitterManager.AddEmitter
EmitterManager.AddEmitter = function(self, inst, vida, emitir, ...)
    return adicionar(self, inst, vida, function(...)
        if emite(inst) then return emitir(...) end
    end, ...)
end

------------------------------------------------------------------
-- sombras: o tamanho vira zero, e o tamanho pedido pelo jogo fica guardado para voltar
------------------------------------------------------------------

local tamanhos = setmetatable({}, { __mode = "k" })
local mudar_tamanho

-- Numa partida hospedada no próprio jogo, este programa é também o servidor: o que se muda num bicho ou numa árvore muda para todos.
local function so_meu() return not TheNet:GetIsServer() end

-- quais opções este jogador pode usar
function G.pode(nome)
    if nome == "sombras" then return mudar_tamanho ~= nil and so_meu() end
    return nome ~= "arvores" and nome ~= "plantas" and nome ~= "neve_chao" or so_meu()
end

-- O que o próprio jogo já tem desligado nas opções dele. Aqui só se tira: ligar é lá.
local LIGADO_NO_JOGO = {
    copas = function() return Profile:GetDynamicTreeShadowsEnabled() end,
    brilho = function() return Profile:GetBloomEnabled() end,
    distorcao = function() return Profile:GetDistortionEnabled() end,
    tremor = function() return Profile:IsScreenShakeEnabled() end,
}
function G.no_jogo(nome)
    return LIGADO_NO_JOGO[nome] == nil or LIGADO_NO_JOGO[nome]() ~= false
end

local function escondidas()
    return not op.sombras and so_meu()
end

local function ligar_sombras(classe)
    if mudar_tamanho ~= nil or type(classe) ~= "table" or classe.SetSize == nil then return end
    mudar_tamanho = classe.SetSize
    classe.SetSize = function(sombra, w, h, ...)
        local t = tamanhos[sombra]
        if t == nil then
            t = {}
            tamanhos[sombra] = t
        end
        t[1], t[2] = w, h
        if escondidas() then w, h = 0, 0 end
        return mudar_tamanho(sombra, w, h, ...)
    end
end

ligar_sombras(rawget(_G, "DynamicShadow")) -- antes de o mundo carregar, para saber o tamanho de todas

function aplicar.sombras()
    if not G.pode("sombras") then return end
    local zero = escondidas()
    for _, e in pairs(Ents) do
        local sombra = e.DynamicShadow
        local t = sombra ~= nil and tamanhos[sombra] or nil
        if t ~= nil and e:IsValid() then mudar_tamanho(sombra, zero and 0 or t[1], zero and 0 or t[2]) end
    end
end

------------------------------------------------------------------
-- árvores e plantas: param enquanto só balançam. Ao tocar outra animação (corte, queda, colheita) a animação volta a andar, e a
-- procura seguinte para de novo o que voltou a balançar.
------------------------------------------------------------------

local LONGE = 64                        -- um pouco além do que a câmera mostra
local NAO_PARAM = { "INLIMBO", "_health", "_combat", "player", "FX", "NOCLICK" }
local parados = {}                      -- [inst] = animação em que parou
local balanco = {}                      -- [animação] = é só balanço?

local function so_balanca(inst, animacao)
    local b = balanco[animacao]
    if b == nil then
        local nome = tostring(inst.entity:GetDebugString()):match("anim: (%S+)") or ""
        -- o que voa sai do lugar: parado no ar ficaria estranho (os esporos da caverna, por exemplo)
        b = (nome:find("^idle") ~= nil or nome:find("sway", 1, true) ~= nil) and nome:find("fl[iy]") == nil
        balanco[animacao] = b
    end
    return b
end

local function deve_parar(inst)
    if inst:HasTag("tree") then return not op.arvores end
    return not op.plantas
end

local function procurar()
    if op.arvores and op.plantas or ThePlayer == nil or not so_meu() then return end
    local x, y, z = ThePlayer.Transform:GetWorldPosition()
    for _, e in ipairs(TheSim:FindEntities(x, y, z, LONGE, nil, NAO_PARAM)) do
        if parados[e] == nil and e.AnimState ~= nil and e.Network ~= nil and deve_parar(e) then
            local animacao = e.AnimState:GetCurrentAnimationHash()
            if so_balanca(e, animacao) then
                e.AnimState:Pause()
                parados[e] = animacao
            end
        end
    end
end

local function vigiar_parados()
    for e, animacao in pairs(parados) do
        if not e:IsValid() then
            parados[e] = nil
        else
            local agora = e.AnimState:GetCurrentAnimationHash()
            if agora ~= animacao then
                if so_balanca(e, agora) then
                    parados[e] = agora
                else
                    parados[e] = nil
                    e.AnimState:Resume()
                end
            end
        end
    end
end

function aplicar.arvores()
    for e in pairs(parados) do
        if not e:IsValid() then
            parados[e] = nil
        elseif not deve_parar(e) then
            parados[e] = nil
            e.AnimState:Resume()
        end
    end
    procurar()
end
aplicar.plantas = aplicar.arvores

------------------------------------------------------------------
-- neve e poças no chão, e a neve em cima das coisas. As funções do jogo que mudam todas as coisas de uma vez
-- (HandleAllSnowSymbols, HideAnimOnEntitiesWithTag) não fazem efeito no programa do jogador: vai uma por uma.
------------------------------------------------------------------

local cobertura, camada, cobrir -- quanto cobre o chão, e com que textura

local function ligar_chao(classe)
    if cobrir ~= nil or type(classe) ~= "table" or classe.SetOverlayLerp == nil or classe.SetOverlayTexture == nil then return end
    cobrir = classe.SetOverlayLerp
    local textura = classe.SetOverlayTexture
    classe.SetOverlayTexture = function(mapa, arquivo, ...)
        camada = arquivo
        return textura(mapa, arquivo, ...)
    end
    classe.SetOverlayLerp = function(mapa, quanto, ...)
        cobertura = quanto
        local neve = tostring(camada):find("snow", 1, true) ~= nil
        if neve and not op.neve_chao or not neve and op.chuva == 0 then quanto = 0 end
        return cobrir(mapa, quanto, ...)
    end
end

ligar_chao(rawget(_G, "Map")) -- antes de o mundo carregar, para saber o que cobre o chão

local function rever_chao()
    if cobertura ~= nil and TheWorld ~= nil then TheWorld.Map:SetOverlayLerp(cobertura) end
end
aplicar.chuva = rever_chao

local limpos = setmetatable({}, { __mode = "k" }) -- coisas de que tiramos a neve

local function tirar_neve()
    if op.neve_chao or ThePlayer == nil or not so_meu() then return end
    local x, y, z = ThePlayer.Transform:GetWorldPosition()
    for _, e in ipairs(TheSim:FindEntities(x, y, z, LONGE, { "SnowCovered" })) do
        if e.AnimState ~= nil then
            e.AnimState:Hide("snow")
            limpos[e] = true
        end
    end
end

function aplicar.neve_chao()
    rever_chao()
    if op.neve_chao then
        for e in pairs(limpos) do
            if e:IsValid() and TheWorld.state.issnowcovered then e.AnimState:Show("snow") end
        end
        limpos = setmetatable({}, { __mode = "k" })
    end
    tirar_neve()
end

------------------------------------------------------------------
-- luz: clareia só o que se vê. A escuridão de verdade continua, e a Charlie também.
------------------------------------------------------------------

local CLARO = .8                        -- a luz que 100% alcança
local TROCA = 3                         -- segundos para passar da luz de um período para a do outro
local luz_pedida, nivel, quando

local function luz_de_agora()
    local estado = TheWorld ~= nil and TheWorld.state or nil
    if estado == nil then return 0 end
    local fase = TheWorld:HasTag("cave") and "night" or estado.phase
    return (fase == "night" and op.luz_noite or fase == "dusk" and op.luz_tarde or op.luz_dia) / 100
end

local sim = getmetatable(TheSim).__index
local iluminar = sim.SetVisualAmbientColour
sim.SetVisualAmbientColour = function(self, r, g, b, ...)
    luz_pedida = { r, g, b }
    local agora, alvo = GetTime(), luz_de_agora()
    if nivel == nil or quando == nil then
        nivel = alvo
    elseif nivel ~= alvo then
        local passo = math.max(0, agora - quando) / TROCA
        nivel = nivel < alvo and math.min(alvo, nivel + passo) or math.max(alvo, nivel - passo)
    end
    quando = agora
    if nivel > 0 then
        r, g, b = math.max(r, r + (CLARO - r) * nivel), math.max(g, g + (CLARO - g) * nivel), math.max(b, b + (CLARO - b) * nivel)
    end
    return iluminar(self, r, g, b, ...)
end

function aplicar.luz_dia()
    nivel = nil -- mudou de opção: sem transição
    if luz_pedida ~= nil then TheSim:SetVisualAmbientColour(unpack(luz_pedida)) end
end
aplicar.luz_tarde, aplicar.luz_noite = aplicar.luz_dia, aplicar.luz_dia

------------------------------------------------------------------
-- câmera. Medido no jogo do dono, com 460 coisas na tela: enquanto a vista gira, cada quadro leva quase o dobro do tempo, e não é
-- por causa do que está na tela. O giro do jogo leva 0,54 s, e a maior parte é o fim, que mal se vê. Girando sem parar: 61 FPS no
-- normal, 93 com o giro em um terço do tempo e 105 no direto.
------------------------------------------------------------------

local mover, tremer = Camera.Update, Camera.Shake

-- A câmera do jogo anda, a cada segundo, umas 4 vezes o que falta até o personagem: correndo, fica 1,5 passo atrás e só chega
-- quando ele para. Aqui ela anda antes o mesmo tanto que ele andou; o que sobra para o jogo suavizar é o resto, como o foco num
-- chefe e o tremor. Na altura não mexemos. Se alguém a pôs em outro lugar (Snap, num teletransporte), recomeça de lá.
local function acompanhar(self)
    local alvo, antes = self.target, self.junto
    if antes == nil or alvo == nil or antes.alvo ~= alvo or self.cutscene or self.paused then return end
    local onde = self.currentpos
    if onde.x ~= antes.cx or onde.z ~= antes.cz then return end
    local x, _, z = alvo.Transform:GetWorldPosition()
    onde.x, onde.z = onde.x + x - antes.x, onde.z + z - antes.z
end

local function lembrar(self)
    local alvo = self.target
    if alvo == nil or not alvo:IsValid() then self.junto = nil return end
    local a = self.junto or {}
    local x, _, z = alvo.Transform:GetWorldPosition()
    a.alvo, a.x, a.z, a.cx, a.cz = alvo, x, z, self.currentpos.x, self.currentpos.z
    self.junto = a
end

local function girar(self, dt, ...)
    if op.giro == 100 or self.headingdelta ~= nil or self.lastheadingdelta ~= nil or not (dt > 0) then return mover(self, dt, ...) end
    local falta = math.abs(self.heading - self.headingtarget)
    if falta > 180 then falta = 360 - falta end
    if op.giro == 0 or falta < 1 and op.giro > 100 then self.heading = self.headingtarget end
    -- a 60 quadros por segundo, sobra a cada quadro 1 - ganho/60 do giro; 200% = a metade do tempo, em qualquer FPS
    local ganho = self.headinggain
    self.headinggain = (1 - math.max(1 - ganho / 60, .05) ^ (dt * 60 * op.giro / 100)) / dt
    local r = mover(self, dt, ...)
    self.headinggain = ganho
    return r
end

Camera.Update = function(self, dt, ...)
    if not op.seguir then
        self.junto = nil
        return girar(self, dt, ...)
    end
    acompanhar(self)
    local r = girar(self, dt, ...)
    lembrar(self)
    return r
end

Camera.Shake = function(...)
    if op.tremor then return tremer(...) end
end

------------------------------------------------------------------
-- efeitos de tela. O jogo pede o que quer, e o filtro decide o que passa; o último pedido fica guardado para voltar.
------------------------------------------------------------------

local SEM_FILTRO = "images/colour_cubes/identity_colourcube.tex"
local SANIDADE, LUCIDEZ = 1, 2          -- os canais de cor da loucura e da ilha lunar; o 0 é o da estação e da hora
local pedido
local clarao

-- Com uma troca de ida e volta do filtro, o jogo pede de novo as cores todas, e ficamos sabendo quais são.
local function perguntar_cores(mundo)
    mundo:PushEvent("overridecolourcube", SEM_FILTRO)
    mundo:PushEvent("overridecolourcube", nil)
end

function G.preparar(mundo)
    if pedido ~= nil or PostProcessor == nil then return end
    local classe = getmetatable(PostProcessor).__index
    pedido = { distorcao = PostProcessor:IsDistortionEnabled() == true, cubos = {}, forca = {} }

    -- O jogo segue achando que o brilho está como ele deixou: a tela de opções mostra e grava a escolha de sempre.
    local efeito = classe.EnablePostProcessEffect
    classe.EnablePostProcessEffect = function(self, qual, ligar, ...)
        if qual == PostProcessorEffects.Bloom and not op.brilho then ligar = false end
        return efeito(self, qual, ligar, ...)
    end
    local distorcer = classe.SetDistortionEnabled
    classe.SetDistortionEnabled = function(self, ligar, ...)
        pedido.distorcao = ligar == true
        return distorcer(self, pedido.distorcao and op.distorcao, ...)
    end
    local sombra_das_copas = EnableShadeRenderer
    rawset(_G, "EnableShadeRenderer", function(ligar, ...)
        return sombra_das_copas(ligar and op.copas, ...)
    end)

    local cubo, forca, veu, lucidez = classe.SetColourCubeData, classe.SetColourCubeLerp, classe.SetOverlayBlend, classe.SetLunacyEnabled
    classe.SetColourCubeData = function(self, canal, de, para, ...)
        pedido.cubos[canal] = { de, para }
        if canal == 0 and not op.cores then de, para = SEM_FILTRO, SEM_FILTRO end
        return cubo(self, canal, de, para, ...)
    end
    classe.SetColourCubeLerp = function(self, canal, quanto, ...)
        pedido.forca[canal] = quanto
        if (canal == SANIDADE or canal == LUCIDEZ) and not op.sanidade then quanto = 0 end
        return forca(self, canal, quanto, ...)
    end
    classe.SetOverlayBlend = function(self, quanto, ...)
        pedido.veu = quanto
        return veu(self, op.sanidade and quanto or 0, ...)
    end
    classe.SetLunacyEnabled = function(self, ligar, ...)
        pedido.lucidez = ligar == true
        return lucidez(self, pedido.lucidez and op.sanidade, ...)
    end
    if mundo ~= nil then perguntar_cores(mundo) end
end

function aplicar.copas()
    EnableShadeRenderer(Profile:GetDynamicTreeShadowsEnabled())
end

function aplicar.brilho()
    PostProcessor:SetBloomEnabled(PostProcessor:IsBloomEnabled())
end

function aplicar.distorcao()
    PostProcessor:SetDistortionEnabled(pedido.distorcao)
end

function aplicar.cores()
    if pedido.cubos[0] == nil then
        perguntar_cores(TheWorld)
        pedido.forca[SANIDADE] = nil
        aplicar.sanidade()
    end
    local c = pedido.cubos[0]
    if c ~= nil then PostProcessor:SetColourCubeData(0, c[1], c[2]) end
end

function aplicar.sanidade()
    local s = ThePlayer ~= nil and ThePlayer.replica.sanity or nil
    if pedido.forca[SANIDADE] == nil and s ~= nil and not s:IsLunacyMode() then -- a conta é a do jogo
        pedido.forca[SANIDADE] = 1 - easing.outQuad(s:GetPercent(), 0, 1, 1)
    end
    for _, canal in ipairs({ SANIDADE, LUCIDEZ }) do PostProcessor:SetColourCubeLerp(canal, pedido.forca[canal] or 0) end
    PostProcessor:SetOverlayBlend(pedido.veu or 0)
    PostProcessor:SetLunacyEnabled(pedido.lucidez)
end

-- raios e pulsos da lua: o jogo clareia a tela inteira por um instante
function aplicar.claroes()
    if op.claroes or clarao == TheWorld then return end
    clarao = TheWorld
    local avisar = TheWorld.PushEvent
    rawset(TheWorld, "PushEvent", function(self, evento, ...)
        if evento == "screenflash" and not op.claroes then return end
        return avisar(self, evento, ...)
    end)
end

-- a chave é do próprio jogo
local bordas_nossas = false
function aplicar.bordas()
    if op.bordas and bordas_nossas then
        TheConfig:Disable("hide_vignette")
        bordas_nossas = false
    elseif not op.bordas and not TheConfig:IsEnabled("hide_vignette") then
        TheConfig:Enable("hide_vignette")
        bordas_nossas = true
    end
end

-- As molduras que o jogo põe por cima da tela. Escondida, o Show dela não faz nada; ao voltar, ela reaparece quando for a hora.
local function moldura(...)
    local nomes = { ... }
    return function(opcao)
        local hud = ThePlayer ~= nil and ThePlayer.HUD or nil
        for _, nome in ipairs(nomes) do
            local w = hud ~= nil and hud[nome] or nil
            if w ~= nil and not op[opcao] then
                w.Show = nada
                w:Hide()
            elseif w ~= nil and rawget(w, "Show") == nada then
                w.Show = nil
                if nome == "clouds" and hud.clouds_on then w:Show() end
            end
        end
    end
end
aplicar.gotas_tela = moldura("drops_vig")
aplicar.dano = moldura("bloodover", "beefbloodover")
aplicar.frio_calor = moldura("iceover", "heatover")
aplicar.nuvens = moldura("clouds")

function aplicar.copas_tela()
    local folhas = ThePlayer ~= nil and ThePlayer.HUD ~= nil and ThePlayer.HUD.leafcanopy or nil
    if folhas == nil or op.copas_tela == (rawget(folhas, "OnUpdate") ~= nada) then return end
    if op.copas_tela then
        folhas.OnUpdate = nil -- volta a do jogo
        folhas:Show()
    else
        folhas.OnUpdate = nada
        folhas:Hide()
    end
end

------------------------------------------------------------------
-- outros enfeites do mundo
------------------------------------------------------------------

-- agulhas e folhas que saltam ao cortar e que caem das árvores: ficam transparentes, e o som continua
local alfas = {}
function aplicar.folhas()
    for _, fx in pairs(require("fx")) do
        local nome = type(fx) == "table" and fx.name or nil
        if type(nome) == "string" and (nome:find("_lea[fv]") or nome:find("needles") or nome:find("_petal_")) then
            if alfas[fx] == nil then alfas[fx] = fx.tintalpha or false end
            if op.folhas then fx.tintalpha = alfas[fx] or nil else fx.tintalpha = 0 end
        end
    end
end

function aplicar.ondas()
    local ondas = TheWorld ~= nil and TheWorld.components.wavemanager or nil
    if ondas == nil then return end -- nas cavernas não há
    local paradas = ondas.shimmer_per_sec_mod <= 0
    ondas.shimmer_per_sec_mod = op.ondas / 100
    if paradas and op.ondas > 0 then TheWorld:StartUpdatingComponent(ondas) end -- com zero ele se desliga sozinho
end

proteger("graficos.aplicar", aplicar) -- uma opção com problema não impede as outras

------------------------------------------------------------------

-- as escolhas guardadas no PC do jogador
local GIRO_ANTIGO = { normal = 100, rapido = 300, direto = 0 } -- como era até a 1.4.0
local LUZ_ANTIGA = { [25] = 30, [75] = 80 } -- como era até a 1.5.2
function G.ler(salvas)
    if type(salvas) ~= "table" then return end
    for nome, valores in pairs(VALORES) do
        local v = salvas[nome]
        if nome == "giro" then v = GIRO_ANTIGO[v] or v elseif valores == LUZ then v = LUZ_ANTIGA[v] or v end
        if table.contains(valores, v) then op[nome] = v end
    end
end

-- Chamada quando o servidor responde. O HUD e o mundo são novos a cada entrada.
function G.entrar(controles)
    G.preparar()
    if ThePlayer ~= nil and ThePlayer.DynamicShadow ~= nil then ligar_sombras(getmetatable(ThePlayer.DynamicShadow).__index) end
    if cobrir == nil and TheWorld ~= nil and TheWorld.Map ~= nil and type(TheWorld.Map) == "userdata" then ligar_chao(getmetatable(TheWorld.Map).__index) end
    parados = {}
    for nome, normal in pairs(NORMAL) do
        if op[nome] ~= normal and aplicar[nome] ~= nil then aplicar[nome](nome) end
    end
    local inst = controles.inst
    inst:DoPeriodicTask(.5, G.procurar)
    inst:DoPeriodicTask(0, G.vigiar)
    inst:DoPeriodicTask(2, G.rever)
end

-- o que aparece de novo por perto
function G.procurar()
    procurar()
    tirar_neve()
end

G.vigiar = vigiar_parados

-- o servidor pode mandar de novo a sombra de um bicho que mudou
function G.rever()
    if not op.sombras then aplicar.sombras() end
end

function G.mudar(nome, valor)
    if NORMAL[nome] == nil or op[nome] == valor then return end
    op[nome] = valor
    if aplicar[nome] ~= nil and TheWorld ~= nil then aplicar[nome](nome) end -- no menu do jogo, só guarda
end

function G.escolher_preset(nome)
    for _, p in ipairs(G.PRESETS) do
        if p.nome == nome then
            for opcao in pairs(NORMAL) do
                if not FORA[opcao] then G.mudar(opcao, do_preset(p, opcao)) end
            end
        end
    end
end

-- o preset que está valendo; nil = o jogador escolheu do jeito dele
function G.preset()
    for _, p in ipairs(G.PRESETS) do
        local igual = true
        for opcao in pairs(NORMAL) do igual = igual and (FORA[opcao] or op[opcao] == do_preset(p, opcao)) end
        if igual then return p.nome end
    end
end

function G.texturas_pequenas(ligar)
    local graficos = TheFrontEnd:GetGraphicsOptions()
    if ligar ~= nil then
        graficos:SetSmallTexturesMode(ligar)
        Profile:Save()
    end
    return graficos:GetSmallTexturesModeSettingValue() == true
end

return proteger("graficos", G)
