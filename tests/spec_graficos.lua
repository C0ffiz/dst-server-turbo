-- O que cada jogador vê, contra os scripts reais do jogo: o que cada opção muda, e se tudo volta ao normal.
-- Do programa em C++ só se confere o que foi pedido a ele; o resultado na tela, só no jogo de verdade.

-- o que o mod procura no programa ao carregar: a sombra, o chão e a luz
local sombras = {}
DynamicShadow = { SetSize = function(s, w, h) sombras[s] = w .. "x" .. h end, Enable = function() end }
local chao, luz, por_perto
Map = Map or {}
Map.SetOverlayLerp = function(_, q) chao = q end
Map.SetOverlayTexture = function() end
local sim = getmetatable(TheSim).__index
sim.SetVisualAmbientColour = function(_, r, g, b) luz = string.format("%.2f %.2f %.2f", r, g, b) end

local H = assert(loadstring(HOST.read("../mods/otimizador-servidor/tests/apoio.lua"), "apoio.lua"))()
local G, C = H.cliente.graficos, H.cliente
local pagina, linha, mudar, preset = H.pagina, H.linha, H.cliente.mudar_grafico, H.cliente.escolher_preset
local json = require("json")

local pedidos = H.efeitos -- o que foi pedido ao programa, por último
local function esquecer() for k in pairs(pedidos) do pedidos[k] = nil end end
getmetatable(ShadeRenderer).__index.Enable = function(_, ligar) pedidos.copas = ligar == true end
local pequenas = false
local opcoes_graficas = getmetatable(TheFrontEnd:GetGraphicsOptions()).__index
opcoes_graficas.SetSmallTexturesMode = function(_, v) pequenas = v end
opcoes_graficas.GetSmallTexturesModeSettingValue = function() return pequenas end
package.loaded["config"] = nil
require("config") -- a do jogo, no lugar da de mentira

local net = getmetatable(TheNet).__index
local function hospedando(fn)
    local antes = net.GetIsServer
    net.GetIsServer = function() return true end
    local ok, erro = pcall(fn)
    net.GetIsServer = antes
    assert(ok, erro)
end

local function bicho(w, h)
    local inst = CreateEntity("bicho")
    local s = newproxy(true)
    getmetatable(s).__index = DynamicShadow
    inst.DynamicShadow = s
    s:SetSize(w, h)
    return inst, s
end

-- uma coisa do mundo com animação; as etiquetas são as que o jogo usa para procurar
local function coisa(nome, etiquetas, animacao)
    local inst = CreateEntity(nome)
    inst.prefab, inst.Network = nome, true
    for _, e in ipairs(etiquetas) do inst:AddTag(e) end
    local a = { nome = animacao, parada = false, neve = true }
    function a:GetCurrentAnimationHash() return "#" .. self.nome end
    function a:Pause() self.parada = true end
    function a:Resume() self.parada = false end
    function a:Hide(o) if o == "snow" then self.neve = false end end
    function a:Show(o) if o == "snow" then self.neve = true end end
    inst.AnimState = a
    local de_verdade = inst.entity
    inst.entity = setmetatable({ GetDebugString = function() return "bank: x build: x anim: " .. a.nome .. " anim/x.zip:" .. a.nome .. " Frame: 1/2" end },
        { __index = function(_, k) return function(_, ...) return de_verdade[k](de_verdade, ...) end end })
    por_perto[#por_perto + 1] = inst
    return inst, a
end
sim.FindEntities = function(_, _, _, _, _, tem, nao_tem)
    local r = {}
    for _, e in ipairs(por_perto or {}) do
        local serve = e:IsValid()
        for _, t in ipairs(tem or {}) do serve = serve and e:HasTag(t) end
        for _, t in ipairs(nao_tem or {}) do serve = serve and not e:HasTag(t) end
        if serve then r[#r + 1] = e end
    end
    return r
end

-- quantas vezes um emissor trabalha em 100 passos do jogo
local function emissor(prefab)
    local inst, n = CreateEntity("emissor"), 0
    inst.prefab = prefab
    EmitterManager:AddEmitter(inst, nil, function() n = n + 1 end)
    return function()
        n = 0
        for _ = 1, 100 do EmitterManager:PostUpdate() end
        return n
    end
end

T.test("os filtros de tela entram com o mundo nascendo, e ficam sabendo as cores dele", function()
    G.opcoes.sanidade, G.opcoes.cores = false, false
    TheWorld:AddComponent("colourcube") -- o do jogo, como quando o mundo nasce
    PostProcessor:SetColourCubeLerp(1, .5)
    local loucura, estacao = pedidos.forca1, pedidos.cubo0
    G.opcoes.sanidade = true
    mudar("cores", true)
    T.eq(loucura .. " " .. estacao, "0 identity_colourcube", "passou")
    T.eq(pedidos.cubo0, "day05_cc", "não soube a cor do mundo")
end)

T.test("sem mexer em nada, o mod não pede nada ao jogo", function()
    PostProcessor:SetBloomEnabled(true)
    PostProcessor:SetDistortionEnabled(true)
    esquecer()
    H.jogar()
    T.ok(next(pedidos) == nil, "pediu algo ao entrar")
    T.eq(G.preset(), "normal", "preset")
    PostProcessor:SetBloomEnabled(false)
    T.eq(pedidos.Bloom, false, "o jogo desligou")
    PostProcessor:SetBloomEnabled(true)
    T.eq(pedidos.Bloom, true, "o jogo ligou")
end)

T.test("brilho: desliga sem o jogo perceber, e volta ao que o jogador tinha", function()
    mudar("brilho", false)
    T.eq(pedidos.Bloom, false, "desligou")
    T.eq(PostProcessor:IsBloomEnabled(), true, "a tela de opções do jogo gravaria a nossa escolha")
    PostProcessor:SetBloomEnabled(true) -- aplicou as opções do jogo com o nosso desligado
    T.eq(pedidos.Bloom, false, "o jogo religou")
    mudar("brilho", true)
    T.eq(pedidos.Bloom, true, "voltou")
    PostProcessor:SetBloomEnabled(false) -- quem já joga sem brilho
    mudar("brilho", false)
    mudar("brilho", true)
    T.eq(pedidos.Bloom, false, "ligou o que o jogador tinha desligado no jogo")
    PostProcessor:SetBloomEnabled(true)
end)

T.test("distorção e sombra das copas: a mesma coisa", function()
    mudar("distorcao", false)
    T.eq(pedidos.Distort, false, "distorção desligada")
    PostProcessor:SetDistortionEnabled(true)
    T.eq(pedidos.Distort, false, "o jogo religou")
    mudar("distorcao", true)
    T.eq(pedidos.Distort, true, "distorção de volta")
    mudar("copas", false)
    T.eq(pedidos.copas, false, "copas desligadas")
    EnableShadeRenderer(true)
    T.eq(pedidos.copas, false, "o jogo religou as copas")
    mudar("copas", true)
    T.eq(pedidos.copas, Profile:GetDynamicTreeShadowsEnabled(), "copas de volta")
end)

T.test("cores da sanidade e da estação: some o filtro, e volta o último pedido do jogo", function()
    PostProcessor:SetColourCubeData(0, "images/colour_cubes/day05_cc.tex", "images/colour_cubes/snow_cc.tex")
    PostProcessor:SetColourCubeLerp(1, .8)
    PostProcessor:SetColourCubeLerp(2, .3)
    PostProcessor:SetOverlayBlend(.3)
    PostProcessor:SetLunacyEnabled(true)
    T.eq(pedidos.cubo0 .. " " .. pedidos.forca1 .. " " .. pedidos.forca2 .. " " .. tostring(pedidos.Lunacy), "snow_cc 0.8 0.3 true", "antes")
    mudar("sanidade", false)
    mudar("cores", false)
    T.eq(pedidos.cubo0 .. " " .. pedidos.forca1 .. " " .. pedidos.forca2 .. " " .. pedidos.veu .. " " .. tostring(pedidos.Lunacy), "identity_colourcube 0 0 0 false", "sem")
    PostProcessor:SetColourCubeLerp(1, 1) -- enlouqueceu com a opção desligada
    PostProcessor:SetColourCubeData(0, "images/colour_cubes/snow_cc.tex", "images/colour_cubes/night04_cc.tex")
    PostProcessor:SetColourCubeLerp(0, .5) -- a passagem de um filtro a outro não é nossa
    T.eq(pedidos.cubo0 .. " " .. pedidos.forca1 .. " " .. pedidos.forca0, "identity_colourcube 0 0.5", "passou")
    mudar("sanidade", true)
    mudar("cores", true)
    T.eq(pedidos.cubo0 .. " " .. pedidos.forca1 .. " " .. pedidos.forca2 .. " " .. tostring(pedidos.Lunacy), "night04_cc 1 0.3 true", "de volta")
    PostProcessor:SetLunacyEnabled(false)
end)

T.test("partículas: cada grupo na sua quantia, e o que avisa de perigo não some", function()
    local chuva, acida, granizo, neve, polen = emissor("rain"), emissor("caveacidrain"), emissor("lunarhail"), emissor("snow"), emissor("pollen")
    local tocha, sem_nome, miasma = emissor("torchfire"), emissor(nil), emissor("miasma_cloud_fx")
    T.eq(chuva(), 100, "chuva normal")
    for _, q in ipairs({ 50, 25, 0 }) do
        mudar("chuva", q)
        T.eq(chuva(), q, "chuva")
        T.eq(acida(), math.max(q, 25), "chuva ácida")
        T.eq(granizo(), math.max(q, 25), "granizo")
        T.eq(neve(), 100, "a neve não é da chuva")
    end
    mudar("neve", 25)
    mudar("polen", 0)
    mudar("particulas", 0)
    T.eq(neve() .. " " .. polen() .. " " .. tocha() .. " " .. sem_nome() .. " " .. miasma(), "25 0 0 0 100", "neve, pólen, tocha, sem nome, miasma")
    preset("normal")
    T.eq(chuva() + neve() + polen() + tocha() + sem_nome(), 500, "tudo de volta")
end)

T.test("sombras: somem, inclusive as novas, e voltam no tamanho certo", function()
    local a, sa = bicho(3, 1.5)
    mudar("sombras", false)
    T.eq(sombras[sa], "0x0", "a que já existia")
    local b, sb = bicho(1, .5)
    T.eq(sombras[sb], "0x0", "a nova")
    sa:SetSize(4, 2) -- o bicho cresceu
    T.eq(sombras[sa], "0x0", "a que mudou de tamanho")
    sombras[sa] = "4x2" -- o servidor mandou de novo
    H.passar(2.1)
    T.eq(sombras[sa], "0x0", "a que o servidor mandou")
    mudar("sombras", true)
    T.eq(sombras[sa] .. " " .. sombras[sb], "4x2 1x0.5", "tamanhos")
    b:Remove()
    local antes = sombras[sb]
    mudar("sombras", false)
    T.eq(sombras[sb], antes, "mexeu na sombra de um bicho que não existe mais")
    mudar("sombras", true)
    a:Remove()
end)

T.test("árvores e plantas: param de balançar, mostram o corte, e só param de novo quando voltam a balançar", function()
    por_perto = {}
    local arvore, a = coisa("evergreen", { "tree" }, "sway1_loop_tall")
    local capim, c = coisa("grass", { "plant" }, "idle")
    local _, aranha = coisa("spider", { "_combat", "_health" }, "idle")
    local _, fogueira = coisa("campfire", {}, "burning_loop")
    local _, esporo = coisa("spore_tall", {}, "idle_flight_loop")
    mudar("arvores", false)
    T.eq(tostring(a.parada) .. tostring(c.parada), "truefalse", "só a árvore")
    mudar("plantas", false)
    T.ok(c.parada, "o capim")
    T.ok(not aranha.parada and not fogueira.parada and not esporo.parada, "parou o que não devia")
    a.nome = "chop_tall"
    H.passar(.1)
    T.ok(not a.parada, "o corte ficou congelado")
    H.passar(.6)
    T.ok(not a.parada, "parou no meio do corte")
    a.nome = "sway2_loop_tall"
    H.passar(.6)
    T.ok(a.parada, "não parou de novo")
    a.nome = "sway1_loop_tall" -- de um balanço para outro continua parada
    H.passar(.1)
    T.ok(a.parada, "andou ao trocar de balanço")
    local _, nova = coisa("sapling", {}, "sway")
    H.passar(.6)
    T.ok(nova.parada, "a que acabou de aparecer")
    arvore:Remove()
    H.passar(.1)
    mudar("plantas", true)
    T.ok(not c.parada and not nova.parada, "não voltou")
    mudar("arvores", true)
    por_perto = {}
end)

T.test("neve no chão e nas coisas, e poças", function()
    por_perto = {}
    TheWorld.state = { issnowcovered = true, phase = "day" }
    local _, arvore = coisa("evergreen", { "tree", "SnowCovered" }, "x")
    TheWorld.Map = setmetatable({}, { __index = Map })
    TheWorld.Map:SetOverlayTexture("levels/textures/snow.tex")
    TheWorld.Map:SetOverlayLerp(2.5)
    T.eq(chao, 2.5, "normal")
    mudar("chuva", 0)
    T.eq(chao, 2.5, "a chuva mexeu na neve")
    mudar("neve_chao", false)
    T.eq(chao, 0, "chão") T.eq(arvore.neve, false, "árvore")
    TheWorld.Map:SetOverlayLerp(2.6)
    T.eq(chao, 0, "o jogo cobriu de novo")
    local _, pedra = coisa("rock1", { "SnowCovered" }, "x")
    H.passar(.6)
    T.eq(pedra.neve, false, "a que apareceu depois")
    mudar("neve_chao", true)
    T.eq(chao, 2.6, "chão de volta") T.ok(arvore.neve and pedra.neve, "coisas de volta")
    TheWorld.Map:SetOverlayTexture("levels/textures/mud.tex")
    TheWorld.Map:SetOverlayLerp(1)
    T.eq(chao, 0, "poça sem chuva")
    mudar("chuva", 25)
    T.eq(chao, 1, "poça")
    preset("normal")
    por_perto = {}
end)

T.test("luz: cada período com a sua, sem pulo na troca, e sem mexer na escuridão de verdade", function()
    TheWorld.state = { phase = "night" }
    local verdade = 0
    sim.SetAmbientColour = function() verdade = verdade + 1 end
    TheSim:SetVisualAmbientColour(0, 0, 0)
    T.eq(luz, "0.00 0.00 0.00", "noite normal")
    mudar("luz_noite", 50)
    T.eq(luz, "0.40 0.40 0.40", "noite mais clara")
    mudar("luz_noite", 100)
    T.eq(luz, "0.80 0.80 0.80", "noite clara")
    TheWorld.state.phase = "day"
    H.passar(1)
    TheSim:SetVisualAmbientColour(.2, .2, .2)
    local meio = tonumber(luz:match("^%S+"))
    T.ok(meio > .2 and meio < .8, "pulou de uma vez: " .. luz)
    H.passar(5)
    TheSim:SetVisualAmbientColour(1, .9, .6)
    T.eq(luz, "1.00 0.90 0.60", "o dia ficou como é")
    mudar("luz_dia", 30)
    T.eq(luz, "1.00 0.90 0.66", "clareou só o que estava abaixo")
    TheWorld:AddTag("cave")
    mudar("luz_noite", 50)
    TheSim:SetVisualAmbientColour(0, 0, 0)
    H.passar(5)
    TheSim:SetVisualAmbientColour(0, 0, 0)
    T.eq(luz, "0.40 0.40 0.40", "caverna")
    TheWorld:RemoveTag("cave")
    T.eq(verdade, 0, "mexeu na luz de verdade")
    preset("minimo")
    T.eq(G.opcoes.luz_noite .. " " .. G.opcoes.luz_dia, "50 30", "o preset mexeu na luz")
    preset("normal")
    mudar("luz_noite", 0) mudar("luz_dia", 0)
end)

T.test("giro da câmera em porcentagem, em qualquer FPS, sem estragar o giro contínuo do controle", function()
    local Camera = require("cameras/followcamera")
    local function quadros(como, fps)
        fps = fps or 60
        mudar("giro", como)
        local c = Camera()
        c:SetTarget(ThePlayer)
        c.heading, c.headingtarget = 45, 45
        c:SetHeadingTarget(90)
        local n = 0
        while math.abs(c.heading - c.headingtarget) > 1 and n < 900 do c:Update(1 / fps) n = n + 1 end
        T.eq(c.headinggain, 20, "deixou o ganho mudado")
        return n
    end
    local normal = quadros(100)
    for _, p in ipairs({ 110, 150, 200, 300, 400, 500 }) do
        for _, fps in ipairs({ 30, 60, 120, 240 }) do
            local s, certo = quadros(p, fps) / fps, normal / 60 * 100 / p
            T.ok(math.abs(s - certo) <= 1 / fps + 1 / 60, ("%d%% a %d FPS: %.3f s, esperado %.3f"):format(p, fps, s, certo))
        end
    end
    T.eq(quadros(0), 1, "direto")
    local c = Camera()
    c.heading = 350
    c:SetHeadingTarget(20)
    c:Update(1 / 60)
    T.eq(c.heading, 20, "passando do zero")
    c:SetContinuousHeadingTarget(90, 3)
    c:Update(1 / 60)
    T.eq(c.heading, 23, "giro contínuo")
    mudar("giro", 100)
end)

T.test("câmera junto do personagem: sem atraso, e o resto continua suave", function()
    local Camera = require("cameras/followcamera")
    local onde = { x = 0, z = 0 }
    local alvo = { components = {}, IsValid = function() return true end, Transform = { GetWorldPosition = function() return onde.x, 0, onde.z end } }
    local function correr(ligado, fps) -- a maior distância entre a câmera e o personagem, correndo 2 s a 6 passos por segundo
        mudar("seguir", ligado)
        onde.x, onde.z = 0, 0
        local c, pior = Camera(), 0
        c:SetTarget(alvo) c:Snap() c:Update(1 / fps)
        for _ = 1, fps * 2 do
            onde.x, onde.z = onde.x + 6 / fps, onde.z - 3 / fps
            c:Update(1 / fps)
            pior = math.max(pior, math.abs(c.currentpos.x - onde.x), math.abs(c.currentpos.z - onde.z))
        end
        return pior, c
    end
    T.ok(correr(false, 60) > 1.3, "o jogo mudou: a câmera já não atrasa")
    for _, fps in ipairs({ 30, 60, 144 }) do T.ok(correr(true, fps) < .001, "atrasou a " .. fps) end
    local _, c = correr(true, 60)
    onde.x = 500 -- teletransporte: o jogo chama Snap
    c:Snap()
    c:Update(1 / 60)
    T.ok(math.abs(c.currentpos.x - 500) < .001, "saiu do lugar depois do Snap: " .. c.currentpos.x)
    c:SetOffset(Vector3(10, 1.5, 0)) -- foco em outra coisa: vai devagar, como no jogo
    c:Update(1 / 60)
    local x = c.currentpos.x
    T.ok(x > 500.1 and x < 502, "o foco pulou: " .. x)
    c.cutscene = true
    onde.x = 600
    c:Update(1 / 60)
    T.ok(c.currentpos.x < 520, "mexeu numa cena")
    preset("minimo")
    T.eq(G.opcoes.seguir, true, "o preset mexeu na câmera")
    preset("normal")
    mudar("seguir", false)
end)

T.test("tremor e clarões", function()
    local Camera = require("cameras/followcamera")
    local vistos, tremeu = 0, Profile.IsScreenShakeEnabled
    Profile.IsScreenShakeEnabled = function() return true end
    TheWorld:ListenForEvent("screenflash", function() vistos = vistos + 1 end)
    local outro = 0
    TheWorld:ListenForEvent("outro", function() outro = outro + 1 end)
    mudar("claroes", false) mudar("tremor", false)
    TheWorld:PushEvent("screenflash", .5) TheWorld:PushEvent("outro")
    local c = Camera()
    c:Shake("FULL", 1, .1, 1)
    T.eq(vistos .. " " .. outro .. " " .. tostring(c.shake), "0 1 nil", "desligados")
    mudar("claroes", true) mudar("tremor", true)
    TheWorld:PushEvent("screenflash", .5)
    c:Shake("FULL", 1, .1, 1)
    T.ok(vistos == 1 and c.shake ~= nil, "não voltaram")
    Profile.IsScreenShakeEnabled = tremeu
end)

T.test("molduras: gotas, dano, frio e calor, nuvens", function()
    local Widget = require("widgets/widget")
    local nomes = { gotas_tela = { "drops_vig" }, dano = { "bloodover", "beefbloodover" }, frio_calor = { "iceover", "heatover" }, nuvens = { "clouds" } }
    for opcao, lista in pairs(nomes) do
        for _, n in ipairs(lista) do H.hud[n] = H.hud:AddChild(Widget(n)) end
        mudar(opcao, false)
        for _, n in ipairs(lista) do
            T.eq(H.hud[n].shown, false, n)
            H.hud[n]:Show() -- o jogo tenta mostrar
            T.eq(H.hud[n].shown, false, n .. " voltou")
        end
        H.hud.clouds_on = true
        mudar(opcao, true)
        for _, n in ipairs(lista) do
            if n == "clouds" then T.eq(H.hud[n].shown, true, "as nuvens estavam à vista") end
            H.hud[n]:Show()
            T.eq(H.hud[n].shown, true, n .. " não volta mais")
        end
    end
end)

T.test("partida hospedada no próprio jogo: o que é de todos não muda", function()
    hospedando(function()
        por_perto = {}
        local a, sa = bicho(3, 1.5)
        local _, arvore = coisa("evergreen", { "tree", "SnowCovered" }, "idle")
        mudar("sombras", false) mudar("arvores", false) mudar("neve_chao", false)
        H.passar(.6)
        T.eq(sombras[sa], "3x1.5", "sombra") T.ok(arvore.neve and not arvore.parada, "árvore")
        C.abrir()
        H.aba(2)
        for _, n in ipairs({ "Sombras", "Árvores", "Plantas", "Neve nas" }) do T.eq(linha(n).giro.enabled, false, n) end
        T.eq(linha("Neve caindo").giro.enabled, true, "a que é só dele")
        pagina():Fechar()
        preset("normal")
        a:Remove()
        por_perto = {}
    end)
end)

T.test("folhas na tela e folhas caindo", function()
    local copa = H.hud:AddChild(require("widgets/leafcanopy")(ThePlayer))
    H.hud.leafcanopy = copa
    mudar("copas_tela", false)
    T.eq(copa.shown, false, "ainda na tela")
    local onde = TheCamera.currentpos
    TheCamera.currentpos = nil -- se o jogo ainda a atualizasse, daria erro
    copa:OnUpdate(.1)
    TheCamera.currentpos = onde
    mudar("copas_tela", true)
    T.eq(copa.shown, true, "não voltou")
    T.eq(copa.OnUpdate, require("widgets/leafcanopy").OnUpdate, "a atualização do jogo não voltou")
    local por_nome = {}
    for _, fx in pairs(require("fx")) do por_nome[fx.name] = fx end
    mudar("folhas", false)
    for _, n in ipairs({ "pine_needles_chop", "red_leaves_chop", "green_leaves", "oceantree_leaf_fx_fall", "palmcone_leaf_fx_tall" }) do
        T.eq(por_nome[n].tintalpha, 0, n)
    end
    T.ok(por_nome.splash.tintalpha ~= 0, "mexeu em outro efeito")
    mudar("folhas", true)
    T.eq(por_nome.red_leaves_chop.tintalpha, nil, "não voltou")
end)

T.test("ondas: com o componente do jogo, para e volta a trabalhar", function()
    TheWorld:AddComponent("wavemanager")
    local ondas = TheWorld.components.wavemanager
    TheWorld.Map = setmetatable({ GetTileAtPoint = function() return -1 end }, { __index = Map })
    mudar("ondas", 50)
    T.eq(ondas.shimmer_per_sec_mod, .5, "metade")
    mudar("ondas", 0)
    TheWorld:StopUpdatingComponent_Deferred(ondas) -- o jogo faz isto sozinho no passo seguinte
    T.ok(TheWorld.updatecomponents == nil or TheWorld.updatecomponents[ondas] == nil, "não parou")
    mudar("ondas", 100)
    T.ok(TheWorld.updatecomponents ~= nil and TheWorld.updatecomponents[ondas] ~= nil, "não voltou")
    T.eq(ondas.shimmer_per_sec_mod, 1, "inteira")
    TheWorld:RemoveComponent("wavemanager")
    mudar("ondas", 0) -- nas cavernas não há ondas
    mudar("ondas", 100)
end)

T.test("bordas escuras: a chave do próprio jogo, sem ligar o que já vinha desligado", function()
    mudar("bordas", false)
    T.eq(TheConfig:IsEnabled("hide_vignette"), true, "escondeu")
    mudar("bordas", true)
    T.ok(not TheConfig:IsEnabled("hide_vignette"), "voltou")
    TheConfig:Enable("hide_vignette")
    mudar("bordas", false)
    mudar("bordas", true)
    T.eq(TheConfig:IsEnabled("hide_vignette"), true, "ligou o que já vinha desligado")
    TheConfig:Disable("hide_vignette")
end)

T.test("as duas páginas: preset no topo, cada opção separada, e o FPS à vista", function()
    C.fps = 48
    C.abrir()
    H.aba(2)
    T.eq(#pagina().linhas, 15, "linhas do mundo")
    T.ok(H.mostra(pagina(), "FPS: 48"), "FPS")
    shot("20-mundo")
    local p = linha("Preset").giro
    T.eq(p:GetSelectedData(), "normal", "preset")
    p:Next()
    T.eq(G.preset(), "leve", "leve")
    T.eq(linha("Chuva").giro:GetSelectedData(), 50, "a chuva acompanhou")
    linha("Chuva").giro:Next()
    T.eq(G.opcoes.chuva, 25, "chuva")
    T.ok(G.preset() == nil, "ainda é o leve")
    T.ok(H.mostra(p, "Do meu jeito"), "mostra " .. table.concat(H.textos(p), "|"))
    linha("Luz da noite").giro:Next()
    T.eq(G.opcoes.luz_noite, 1, "luz da noite")
    T.ok(H.mostra(linha("Luz da noite").giro, "+1%"), "texto da luz")
    local vistas = {}
    for _, e in ipairs(linha("Luz do dia").giro.options) do vistas[#vistas + 1] = e.text end
    T.eq(table.concat(vistas, " "), "Normal +1% +5% +10% +20% +30% +40% +50% +60% +70% +80% +90% +100%", "as escolhas da luz")
    linha("Luz da noite"):SetFocus()
    shot("21-mundo-meu-jeito")
    H.aba(3)
    T.eq(#pagina().linhas, 16, "linhas da tela")
    p = linha("Preset").giro
    T.ok(H.mostra(p, "Do meu jeito"), "a outra página não soube")
    p:Next()
    T.eq(G.preset(), "normal", "saindo do meu jeito")
    linha("Giro da").giro:Next()
    T.eq(G.opcoes.giro, 110, "giro")
    T.ok(H.mostra(linha("Giro da").giro, "+10%"), "texto do giro")
    linha("Giro da").giro:Prev()
    T.ok(H.mostra(linha("Giro da").giro, "Desligado"), "a primeira escolha é a velocidade do jogo")
    local nomes = {}
    for _, o in ipairs(linha("Giro da").giro.options) do nomes[#nomes + 1] = o.text end
    T.eq(table.concat(nomes, " ", 1, 3) .. " ... " .. table.concat(nomes, " ", #nomes - 1), "Desligado +10% +20% ... +400% Direto")
    linha("Giro da").giro:Next()
    linha("Giro da"):SetFocus()
    shot("22-tela")
    p:Next()
    for _ = 1, 3 do p:Next() end
    T.eq(G.preset(), "minimo", "mínimo")
    T.eq(#p.options, 4, "o meu jeito saiu da lista")
    T.ok(H.mostra(linha("Giro da").giro, "Direto"), "giro no mínimo")
    shot("23-tela-minimo")
    local pequena = linha((STRINGS.UI.OPTIONS.SMALLTEXTURES:gsub("%s*:%s*$", ""))).giro
    T.eq(pequenas, false, "o preset mexeu na opção do jogo")
    pequena:Next()
    T.eq(pequenas, true, "texturas pequenas")
    pequena:Prev()
    T.eq(pequenas, false, "texturas de volta")
end)

T.test("o direcional do controle passa pelas duas colunas", function()
    pagina():Fechar()
    C.abrir()
    H.aba(2)
    local e, d = unpack(pagina().grade)
    e[1]:SetFocus()
    local function ir(dir) pagina():OnFocusMove(dir, true) end
    ir(MOVE_DOWN) T.ok(e[2].focus, "desceu")
    ir(MOVE_RIGHT) T.ok(d[2].focus, "direita")
    ir(MOVE_UP) T.ok(e[1].focus, "subiu para o preset")
    ir(MOVE_RIGHT) T.ok(d[2].focus, "do preset para a direita")
    for _ = 1, 6 do ir(MOVE_DOWN) end
    T.ok(d[8].focus, "fim da direita")
    ir(MOVE_DOWN) T.ok(pagina().fechar.focus, "fechar")
    ir(MOVE_UP) T.ok(e[8].focus, "fim da esquerda")
    e[1]:SetFocus()
    ir(MOVE_UP) T.ok(pagina().abas.focus, "abas")
    pagina():Fechar()
end)

T.test("as escolhas ficam no PC, valem ao entrar de novo, e um arquivo estragado não atrapalha", function()
    local salvas = json.decode(ENGINE.storage.painel_servidor).graficos
    T.eq(salvas.ondas, 0, "guardou") T.eq(salvas.sombras, false, "guardou") T.eq(salvas.giro, 0, "guardou")
    esquecer()
    H.jogar()
    T.eq(pedidos.Bloom, false, "valeu ao entrar") T.eq(pedidos.copas, false, "valeu ao entrar")
    G.ler({ chuva = 33, neve = "50", brilho = 1, polen = 25, luz_noite = 75, giro = "torto", inventada = true })
    T.eq(G.opcoes.chuva .. " " .. G.opcoes.neve .. " " .. tostring(G.opcoes.brilho) .. " " .. G.opcoes.polen .. " " .. G.opcoes.luz_noite .. " " .. G.opcoes.giro,
        "0 0 false 25 80 0", "leu o que não devia") -- 75% era da 1.5.2: a mais próxima agora é 80%
    G.ler({ giro = "rapido" })
    T.eq(G.opcoes.giro, 300, "a escolha da 1.4.0")
    T.eq(G.opcoes.inventada, nil, "inventou opção")
    G.ler("estragado")
    preset("normal")
    T.eq(G.preset(), "normal", "normal")
end)

T.test("o que o próprio jogo tem desligado aparece desligado, e o painel diz onde ligar", function()
    local tremor, brilho = Profile.IsScreenShakeEnabled, Profile.GetBloomEnabled
    Profile.IsScreenShakeEnabled = function() return false end
    Profile.GetBloomEnabled = function() return true end
    C.abrir()
    H.aba(3)
    local nome = STRINGS.UI.OPTIONS.SCREENSHAKE:gsub("%s*:%s*$", "")
    local l = linha(nome)
    T.ok(H.mostra(l.giro, "Desligado"), "não diz Ligado: " .. table.concat(H.textos(l.giro), "|"))
    T.eq(l.giro.enabled, false, "não promete o que não faz")
    T.ok(l.dica:find("opções do próprio jogo", 1, true) ~= nil, "diz onde ligar")
    l = linha((STRINGS.UI.OPTIONS.BLOOM:gsub("%s*:%s*$", "")))
    T.eq(l.giro.enabled, true, "a que o jogo tem ligada continua")
    linha("Preset").giro:Next() -- um preset não mexe na linha apagada
    T.ok(H.mostra(linha(nome).giro, "Desligado"), "depois do preset")
    pagina():Fechar()
    Profile.IsScreenShakeEnabled, Profile.GetBloomEnabled = tremor, brilho
    preset("normal")
end)

T.test("com o menu desligado pelo dono, nada muda na tela do jogador", function()
    preset("minimo")
    esquecer()
    H.entrar() -- o servidor nunca responde
    H.passar(30)
    T.ok(next(pedidos) == nil, "mudou os gráficos sem dar como voltar")
    H.responder()
    preset("normal")
end)

T.test("nenhum erro escondido", H.sem_erros)
