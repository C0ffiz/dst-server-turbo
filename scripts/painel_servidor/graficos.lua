-- Os gráficos de cada jogador, só na tela dele e só neste servidor. "Normal" é o jogo como está, com o que ele escolheu nas
-- opções do jogo: nada daqui é gravado lá, e ao sair do servidor tudo volta. A exceção são as texturas pequenas, que são a
-- própria opção do jogo; por isso os presets não mexem nelas.
local proteger = require("painel_servidor/proteger")

-- ligado ou desligado; ou quanto por cento das partículas
local NORMAL = { sombras = true, copas = true, copas_tela = true, folhas = true, bordas = true, brilho = true, distorcao = true,
    chuva = 100, neve = 100, polen = 100, particulas = 100, ondas = 100 }

local G = { opcoes = {}, QUANTIAS = { 100, 50, 25, 0 } }
local op = G.opcoes
for nome, valor in pairs(NORMAL) do op[nome] = valor end

-- só o que muda em relação ao normal
G.PRESETS = {
    { nome = "normal" },
    { nome = "leve", copas = false, distorcao = false, chuva = 50, neve = 50, polen = 50, ondas = 50 },
    { nome = "desempenho", copas = false, copas_tela = false, folhas = false, bordas = false, brilho = false, distorcao = false,
        chuva = 25, neve = 25, polen = 0, particulas = 50, ondas = 0 },
    -- o fogo não some: sem chama não dá para ver se a tocha está acesa
    { nome = "minimo", sombras = false, copas = false, copas_tela = false, folhas = false, bordas = false, brilho = false,
        distorcao = false, chuva = 0, neve = 0, polen = 0, particulas = 25, ondas = 0 },
}

local function do_preset(p, nome)
    if p[nome] ~= nil then return p[nome] end
    return NORMAL[nome]
end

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

-- Numa partida hospedada no próprio jogo, este programa é também o servidor: mudar a sombra aqui mudaria a de todos.
function G.tem_sombras()
    return mudar_tamanho ~= nil and not TheNet:GetIsServer()
end

local function escondidas()
    return not op.sombras and not TheNet:GetIsServer()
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

local function rever_sombras()
    local zero = escondidas()
    for _, e in pairs(Ents) do
        local sombra = e.DynamicShadow
        local t = sombra ~= nil and tamanhos[sombra] or nil
        if t ~= nil and e:IsValid() then mudar_tamanho(sombra, zero and 0 or t[1], zero and 0 or t[2]) end
    end
end

------------------------------------------------------------------
-- o que cada opção faz
------------------------------------------------------------------

local distorcao_do_jogo

local function ligar_efeitos()
    if distorcao_do_jogo ~= nil or PostProcessor == nil then return end
    local classe = getmetatable(PostProcessor).__index
    distorcao_do_jogo = PostProcessor:IsDistortionEnabled() == true

    -- O jogo segue achando que o brilho está como ele deixou: a tela de opções mostra e grava a escolha de sempre.
    local efeito = classe.EnablePostProcessEffect
    classe.EnablePostProcessEffect = function(self, qual, ligar, ...)
        if qual == PostProcessorEffects.Bloom and not op.brilho then ligar = false end
        return efeito(self, qual, ligar, ...)
    end
    local distorcer = classe.SetDistortionEnabled
    classe.SetDistortionEnabled = function(self, ligar, ...)
        distorcao_do_jogo = ligar == true
        return distorcer(self, distorcao_do_jogo and op.distorcao, ...)
    end
    local sombra_das_copas = EnableShadeRenderer
    rawset(_G, "EnableShadeRenderer", function(ligar, ...)
        return sombra_das_copas(ligar and op.copas, ...)
    end)
end

local alfas = {}
local nada = function() end
local bordas_nossas = false

local aplicar = {}

function aplicar.sombras()
    if G.tem_sombras() then rever_sombras() end
end

function aplicar.copas()
    EnableShadeRenderer(Profile:GetDynamicTreeShadowsEnabled())
end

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

-- agulhas e folhas que saltam ao cortar e que caem das árvores: ficam transparentes, e o som continua
function aplicar.folhas()
    for _, fx in pairs(require("fx")) do
        local nome = type(fx) == "table" and fx.name or nil
        if type(nome) == "string" and (nome:find("_lea[fv]") or nome:find("needles") or nome:find("_petal_")) then
            if alfas[fx] == nil then alfas[fx] = fx.tintalpha or false end
            if op.folhas then fx.tintalpha = alfas[fx] or nil else fx.tintalpha = 0 end
        end
    end
end

-- a chave é do próprio jogo
function aplicar.bordas()
    if op.bordas and bordas_nossas then
        TheConfig:Disable("hide_vignette")
        bordas_nossas = false
    elseif not op.bordas and not TheConfig:IsEnabled("hide_vignette") then
        TheConfig:Enable("hide_vignette")
        bordas_nossas = true
    end
end

function aplicar.brilho()
    PostProcessor:SetBloomEnabled(PostProcessor:IsBloomEnabled())
end

function aplicar.distorcao()
    PostProcessor:SetDistortionEnabled(distorcao_do_jogo)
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
function G.ler(salvas)
    if type(salvas) ~= "table" then return end
    for nome, normal in pairs(NORMAL) do
        local v = salvas[nome]
        if type(v) == type(normal) and (type(v) == "boolean" or table.contains(G.QUANTIAS, v)) then op[nome] = v end
    end
end

-- Chamada quando o servidor responde. O HUD e o mundo são novos a cada entrada.
function G.entrar(controles)
    ligar_efeitos()
    if ThePlayer ~= nil and ThePlayer.DynamicShadow ~= nil then ligar_sombras(getmetatable(ThePlayer.DynamicShadow).__index) end
    for nome, normal in pairs(NORMAL) do
        if op[nome] ~= normal and aplicar[nome] ~= nil then aplicar[nome]() end
    end
    -- o servidor pode mandar de novo o tamanho da sombra de um bicho que mudou
    controles.inst:DoPeriodicTask(2, function() if not op.sombras then aplicar.sombras() end end)
end

function G.mudar(nome, valor)
    if NORMAL[nome] == nil or op[nome] == valor then return end
    op[nome] = valor
    if aplicar[nome] ~= nil then aplicar[nome]() end
end

function G.escolher_preset(nome)
    for _, p in ipairs(G.PRESETS) do
        if p.nome == nome then
            for opcao in pairs(NORMAL) do G.mudar(opcao, do_preset(p, opcao)) end
        end
    end
end

-- o preset que está valendo; nil = o jogador escolheu do jeito dele
function G.preset()
    for _, p in ipairs(G.PRESETS) do
        local igual = true
        for opcao in pairs(NORMAL) do igual = igual and op[opcao] == do_preset(p, opcao) end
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
