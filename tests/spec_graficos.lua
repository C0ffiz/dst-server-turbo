-- Os gráficos de cada jogador contra os scripts reais do jogo: o que cada opção muda, e se tudo volta ao normal.
-- Do programa em C++ só se confere o que foi pedido a ele; o resultado na tela, só no jogo de verdade.

-- a sombra: a bancada não tem a classe, e o mod a procura ao carregar
local sombras = {}
DynamicShadow = { SetSize = function(s, w, h) sombras[s] = w .. "x" .. h end, Enable = function() end }

local H = assert(loadstring(HOST.read("../mods/otimizador-servidor/tests/apoio.lua"), "apoio.lua"))()
local G = H.cliente.graficos
local pagina, linha = H.pagina, H.linha

local function bicho(w, h)
    local inst = CreateEntity("bicho")
    local s = newproxy(true)
    getmetatable(s).__index = DynamicShadow
    inst.DynamicShadow = s
    s:SetSize(w, h)
    return inst, s
end

local pedidos = {} -- o que foi pedido ao programa, por último
local classe = getmetatable(PostProcessor).__index
classe.EnablePostProcessEffect = function(_, qual, ligar) pedidos[qual] = ligar == true end
getmetatable(ShadeRenderer).__index.Enable = function(_, ligar) pedidos.copas = ligar == true end
local pequenas = false
local opcoes_graficas = getmetatable(TheFrontEnd:GetGraphicsOptions()).__index
opcoes_graficas.SetSmallTexturesMode = function(_, v) pequenas = v end
opcoes_graficas.GetSmallTexturesModeSettingValue = function() return pequenas end
package.loaded["config"] = nil
require("config") -- a do jogo, no lugar da de mentira

-- quem numera os efeitos é o programa
for _, n in ipairs({ "Bloom", "Distort", "ZoomBlur", "Lunacy" }) do PostProcessorEffects[n] = n end
local Bloom, Distort = PostProcessorEffects.Bloom, PostProcessorEffects.Distort
local json = require("json")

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

T.test("sem mexer em nada, o mod não pede nada ao jogo", function()
    PostProcessor:SetBloomEnabled(true)
    PostProcessor:SetDistortionEnabled(true)
    pedidos = {}
    H.jogar()
    T.ok(next(pedidos) == nil, "pediu algo ao entrar")
    T.eq(G.preset(), "normal", "preset")
    PostProcessor:SetBloomEnabled(false)
    T.eq(pedidos[Bloom], false, "o jogo desligou") PostProcessor:SetBloomEnabled(true)
    T.eq(pedidos[Bloom], true, "o jogo ligou")
end)

T.test("brilho: desliga sem o jogo perceber, e volta ao que o jogador tinha", function()
    H.cliente.mudar_grafico("brilho", false)
    T.eq(pedidos[Bloom], false, "desligou")
    T.eq(PostProcessor:IsBloomEnabled(), true, "a tela de opções do jogo gravaria a nossa escolha")
    PostProcessor:SetBloomEnabled(true) -- aplicou as opções do jogo com o nosso desligado
    T.eq(pedidos[Bloom], false, "o jogo religou")
    H.cliente.mudar_grafico("brilho", true)
    T.eq(pedidos[Bloom], true, "voltou")
    PostProcessor:SetBloomEnabled(false) -- quem já joga sem brilho
    H.cliente.mudar_grafico("brilho", false)
    H.cliente.mudar_grafico("brilho", true)
    T.eq(pedidos[Bloom], false, "ligou o que o jogador tinha desligado no jogo")
    PostProcessor:SetBloomEnabled(true)
end)

T.test("distorção e sombra das copas: a mesma coisa", function()
    H.cliente.mudar_grafico("distorcao", false)
    T.eq(pedidos[Distort], false, "distorção desligada")
    PostProcessor:SetDistortionEnabled(true)
    T.eq(pedidos[Distort], false, "o jogo religou")
    H.cliente.mudar_grafico("distorcao", true)
    T.eq(pedidos[Distort], true, "distorção de volta")
    H.cliente.mudar_grafico("copas", false)
    T.eq(pedidos.copas, false, "copas desligadas")
    EnableShadeRenderer(true)
    T.eq(pedidos.copas, false, "o jogo religou as copas")
    H.cliente.mudar_grafico("copas", true)
    T.eq(pedidos.copas, Profile:GetDynamicTreeShadowsEnabled(), "copas de volta")
end)

T.test("partículas: cada grupo na sua quantia, e o que avisa de perigo não some", function()
    local chuva, acida, granizo, neve, polen = emissor("rain"), emissor("caveacidrain"), emissor("lunarhail"), emissor("snow"), emissor("pollen")
    local tocha, sem_nome, miasma = emissor("torchfire"), emissor(nil), emissor("miasma_cloud_fx")
    T.eq(chuva(), 100, "chuva normal")
    for _, q in ipairs({ 50, 25, 0 }) do
        H.cliente.mudar_grafico("chuva", q)
        T.eq(chuva(), q, "chuva")
        T.eq(acida(), math.max(q, 25), "chuva ácida")
        T.eq(granizo(), math.max(q, 25), "granizo")
        T.eq(neve(), 100, "a neve não é da chuva")
    end
    H.cliente.mudar_grafico("neve", 25)
    H.cliente.mudar_grafico("polen", 0)
    H.cliente.mudar_grafico("particulas", 0)
    T.eq(neve() .. " " .. polen() .. " " .. tocha() .. " " .. sem_nome() .. " " .. miasma(), "25 0 0 0 100", "neve, pólen, tocha, sem nome, miasma")
    H.cliente.escolher_preset("normal")
    T.eq(chuva() + neve() + polen() + tocha() + sem_nome(), 500, "tudo de volta")
end)

T.test("sombras: somem, inclusive as novas, e voltam no tamanho certo", function()
    local a, sa = bicho(3, 1.5)
    H.cliente.mudar_grafico("sombras", false)
    T.eq(sombras[sa], "0x0", "a que já existia")
    local b, sb = bicho(1, .5)
    T.eq(sombras[sb], "0x0", "a nova")
    sa:SetSize(4, 2) -- o bicho cresceu
    T.eq(sombras[sa], "0x0", "a que mudou de tamanho")
    sombras[sa] = "4x2" -- o servidor mandou de novo
    H.passar(2.1)
    T.eq(sombras[sa], "0x0", "a que o servidor mandou")
    H.cliente.mudar_grafico("sombras", true)
    T.eq(sombras[sa] .. " " .. sombras[sb], "4x2 1x0.5", "tamanhos")
    b:Remove()
    local antes = sombras[sb]
    H.cliente.mudar_grafico("sombras", false)
    T.eq(sombras[sb], antes, "mexeu na sombra de um bicho que não existe mais")
    H.cliente.mudar_grafico("sombras", true)
    a:Remove()
end)

T.test("partida hospedada no próprio jogo: a sombra é de todos, então não muda", function()
    local net = getmetatable(TheNet).__index
    local antes = net.GetIsServer
    net.GetIsServer = function() return true end
    local a, sa = bicho(3, 1.5)
    H.cliente.mudar_grafico("sombras", false)
    T.eq(sombras[sa], "3x1.5", "mudou a de todos")
    H.cliente.abrir()
    H.aba(2)
    T.eq(linha("Sombras").giro.enabled, false, "travada")
    pagina():Fechar()
    H.cliente.mudar_grafico("sombras", true)
    net.GetIsServer = antes
    a:Remove()
end)

T.test("folhas na tela e folhas caindo", function()
    local copa = H.hud:AddChild(require("widgets/leafcanopy")(ThePlayer))
    H.hud.leafcanopy = copa
    H.cliente.mudar_grafico("copas_tela", false)
    T.eq(copa.shown, false, "ainda na tela")
    local onde = TheCamera.currentpos
    TheCamera.currentpos = nil -- se o jogo ainda a atualizasse, daria erro
    copa:OnUpdate(.1)
    TheCamera.currentpos = onde
    H.cliente.mudar_grafico("copas_tela", true)
    T.eq(copa.shown, true, "não voltou")
    T.eq(copa.OnUpdate, require("widgets/leafcanopy").OnUpdate, "a atualização do jogo não voltou")
    local por_nome = {}
    for _, fx in pairs(require("fx")) do por_nome[fx.name] = fx end
    H.cliente.mudar_grafico("folhas", false)
    for _, n in ipairs({ "pine_needles_chop", "red_leaves_chop", "green_leaves", "oceantree_leaf_fx_fall", "palmcone_leaf_fx_tall" }) do
        T.eq(por_nome[n].tintalpha, 0, n)
    end
    T.ok(por_nome.splash.tintalpha ~= 0, "mexeu em outro efeito")
    H.cliente.mudar_grafico("folhas", true)
    T.eq(por_nome.red_leaves_chop.tintalpha, nil, "não voltou")
end)

T.test("ondas: com o componente do jogo, para e volta a trabalhar", function()
    TheWorld:AddComponent("wavemanager")
    local ondas, mapa = TheWorld.components.wavemanager, rawget(TheWorld, "Map")
    TheWorld.Map = { GetTileAtPoint = function() return -1 end }
    H.cliente.mudar_grafico("ondas", 50)
    T.eq(ondas.shimmer_per_sec_mod, .5, "metade")
    H.cliente.mudar_grafico("ondas", 0)
    TheWorld:StopUpdatingComponent_Deferred(ondas) -- o jogo faz isto sozinho no passo seguinte
    T.ok(TheWorld.updatecomponents == nil or TheWorld.updatecomponents[ondas] == nil, "não parou")
    H.cliente.mudar_grafico("ondas", 100)
    T.ok(TheWorld.updatecomponents ~= nil and TheWorld.updatecomponents[ondas] ~= nil, "não voltou")
    T.eq(ondas.shimmer_per_sec_mod, 1, "inteira")
    TheWorld.Map = mapa
    TheWorld:RemoveComponent("wavemanager")
    H.cliente.mudar_grafico("ondas", 0) -- nas cavernas não há ondas
    H.cliente.mudar_grafico("ondas", 100)
end)

T.test("bordas escuras: a chave do próprio jogo, sem ligar o que já vinha desligado", function()
    H.cliente.mudar_grafico("bordas", false)
    T.eq(TheConfig:IsEnabled("hide_vignette"), true, "escondeu")
    H.cliente.mudar_grafico("bordas", true)
    T.ok(not TheConfig:IsEnabled("hide_vignette"), "voltou")
    TheConfig:Enable("hide_vignette")
    H.cliente.mudar_grafico("bordas", false)
    H.cliente.mudar_grafico("bordas", true)
    T.eq(TheConfig:IsEnabled("hide_vignette"), true, "ligou o que já vinha desligado")
    TheConfig:Disable("hide_vignette")
end)

T.test("a página: preset no topo, cada opção separada, e o FPS à vista", function()
    H.cliente.fps = 48
    H.cliente.abrir()
    H.aba(2)
    T.eq(#pagina().linhas, 14, "linhas")
    T.ok(H.mostra(pagina(), "FPS: 48"), "FPS")
    shot("20-graficos")
    local p = linha("Preset").giro
    T.eq(p:GetSelectedData(), "normal", "preset")
    p:Next()
    T.eq(G.preset(), "leve", "leve")
    T.eq(linha("Chuva").giro:GetSelectedData(), 50, "a chuva acompanhou")
    T.eq(#p.options, 4, "opções do preset")
    linha("Chuva").giro:Next()
    T.eq(G.opcoes.chuva, 25, "chuva")
    T.ok(G.preset() == nil, "ainda é o leve")
    T.ok(H.mostra(p, "Do meu jeito"), "mostra " .. table.concat(H.textos(p), "|"))
    linha("Bordas"):SetFocus()
    shot("21-graficos-meu-jeito")
    p:Next()
    T.eq(G.preset(), "normal", "saindo do meu jeito")
    for _ = 1, 3 do p:Next() end
    T.eq(G.preset(), "minimo", "mínimo")
    T.eq(#p.options, 4, "o meu jeito saiu da lista")
    linha("Fogo"):SetFocus()
    shot("22-graficos-minimo")
    local pequena = linha((STRINGS.UI.OPTIONS.SMALLTEXTURES:gsub("%s*:%s*$", ""))).giro
    T.eq(pequenas, false, "o preset mexeu na opção do jogo")
    pequena:Next()
    T.eq(pequenas, true, "texturas pequenas")
    pequena:Prev()
    T.eq(pequenas, false, "texturas de volta")
end)

T.test("o direcional do controle passa pelas duas colunas", function()
    pagina():Fechar()
    H.cliente.abrir()
    H.aba(2)
    local e, d = unpack(pagina().grade)
    e[1]:SetFocus()
    local function ir(dir) pagina():OnFocusMove(dir, true) end
    ir(MOVE_DOWN) T.ok(e[2].focus, "desceu")
    ir(MOVE_RIGHT) T.ok(d[2].focus, "direita")
    ir(MOVE_UP) T.ok(e[1].focus, "subiu para o preset")
    ir(MOVE_RIGHT) T.ok(d[2].focus, "do preset para a direita")
    for _ = 1, 5 do ir(MOVE_DOWN) end
    T.ok(d[7].focus, "fim da direita")
    ir(MOVE_DOWN) T.ok(pagina().fechar.focus, "fechar")
    ir(MOVE_UP) T.ok(e[8].focus, "fim da esquerda")
    ir(MOVE_RIGHT) T.ok(d[7].focus, "linha sem vizinha vai para a mais perto")
    e[1]:SetFocus()
    ir(MOVE_UP) T.ok(pagina().abas.focus, "abas")
    pagina():Fechar()
end)

T.test("as escolhas ficam no PC, valem ao entrar de novo, e um arquivo estragado não atrapalha", function()
    local salvas = json.decode(ENGINE.storage.painel_servidor).graficos
    T.eq(salvas.ondas, 0, "guardou") T.eq(salvas.sombras, false, "guardou")
    pedidos = {}
    H.jogar()
    T.eq(pedidos[Bloom], false, "valeu ao entrar") T.eq(pedidos.copas, false, "valeu ao entrar")
    G.ler({ chuva = 33, neve = "50", brilho = 1, polen = 25, inventada = true })
    T.eq(G.opcoes.chuva .. " " .. G.opcoes.neve .. " " .. tostring(G.opcoes.brilho) .. " " .. G.opcoes.polen, "0 0 false 25", "leu o que não devia")
    T.eq(G.opcoes.inventada, nil, "inventou opção")
    G.ler("estragado")
    H.cliente.escolher_preset("normal")
    T.eq(G.preset(), "normal", "normal")
end)

T.test("com o menu desligado pelo dono, nada muda na tela do jogador", function()
    H.cliente.escolher_preset("minimo")
    pedidos = {}
    H.entrar() -- o servidor nunca responde
    H.passar(30)
    T.ok(next(pedidos) == nil, "mudou os gráficos sem dar como voltar")
    H.responder()
    H.cliente.escolher_preset("normal")
end)

T.test("nenhum erro escondido", H.sem_erros)
