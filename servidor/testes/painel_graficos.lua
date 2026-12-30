-- As funções do programa em que os gráficos se apoiam existem de verdade? O servidor dedicado não desenha, mas tem o mesmo
-- programa por dentro: aqui se vê o que a bancada das telas inventaria. Imprime "GRAF". Uso no console da bancada.
local falhas = 0
local function ve(nome, ok, mais) if not ok then falhas = falhas + 1 end print("GRAF " .. (ok and "ok      " or "FALHOU  ") .. nome .. (mais ~= nil and " (" .. tostring(mais) .. ")" or "")) end
local function tenta(nome, f) local ok, r = pcall(f) ve(nome, ok and r ~= false, not ok and r or nil) end

tenta("a classe da sombra é global e tem SetSize", function() return type(DynamicShadow) == "table" and type(DynamicShadow.SetSize) == "function" end)
local antes = DynamicShadow.SetSize
local G = require("painel_servidor/graficos")
ve("o mod se ligou à sombra", DynamicShadow.SetSize ~= antes)

-- a mesma sombra tem de ser reconhecida depois: anota o que chega ao programa
local bicho = SpawnPrefab("beefalo")
bicho.Transform:SetPosition(0, 0, 0)
tenta("a classe é a mesma do objeto", function() return getmetatable(bicho.DynamicShadow).__index == DynamicShadow or bicho.DynamicShadow.SetSize == DynamicShadow.SetSize end)
tenta("o objeto da sombra é sempre o mesmo", function() local t = {} t[bicho.DynamicShadow] = 1 return t[bicho.DynamicShadow] == 1 end)
local rede = getmetatable(TheNet).__index
local servidor = rede.GetIsServer
tenta("esconder e devolver as sombras de tudo", function()
    rede.GetIsServer = function() return false end -- como no PC de um jogador; só durante estas linhas
    local ok, erro = pcall(function()
        assert(G.pode("sombras"), "sem sombras")
        G.mudar("sombras", false)
        G.mudar("sombras", true)
    end)
    rede.GetIsServer = servidor
    assert(ok, erro)
end)
bicho:Remove()

tenta("opções gráficas do jogo", function()
    local g = getmetatable(TheFrontEnd:GetGraphicsOptions()).__index
    return type(g.SetSmallTexturesMode) == "function" and type(g.GetSmallTexturesModeSettingValue) == "function"
end)
tenta("efeitos de tela", function()
    local p = getmetatable(PostProcessor).__index
    return type(p.EnablePostProcessEffect) == "function" and type(p.SetBloomEnabled) == "function" and type(p.IsDistortionEnabled) == "function"
end)
tenta("chão, luz e animação", function()
    local s, a = getmetatable(TheSim).__index, getmetatable(SpawnPrefab("evergreen").AnimState).__index
    for _, n in ipairs({ "Pause", "Resume", "GetCurrentAnimationHash", "Hide", "Show" }) do assert(type(a[n]) == "function", n) end
    return type(Map.SetOverlayLerp) == "function" and type(Map.SetOverlayTexture) == "function" and type(s.SetVisualAmbientColour) == "function"
end)
tenta("sombra das copas", function() return type(EnableShadeRenderer) == "function" and type(getmetatable(ShadeRenderer).__index.Enable) == "function" end)
tenta("chave das bordas", function() return type(TheConfig.Enable) == "function" and type(TheConfig.Disable) == "function" end)

-- um emissor de verdade do jogo, passo a passo
tenta("a chuva do jogo respeita a quantia", function()
    local n, chuva = 0, SpawnPrefab("rain")
    if chuva == nil then return false end
    local inst = CreateEntity()
    inst.prefab = "rain"
    EmitterManager:AddEmitter(inst, nil, function() n = n + 1 end)
    G.mudar("chuva", 25)
    for _ = 1, 40 do for i, d in pairs(EmitterManager.awakeEmitters.infiniteLifetimes) do if i == inst then d.updateFunc() end end end
    for _ = 1, 40 do for i, d in pairs(EmitterManager.sleepingEmitters.infiniteLifetimes) do if i == inst then d.updateFunc() end end end
    G.mudar("chuva", 100)
    inst:Remove()
    chuva:Remove()
    assert(n == 10, n .. " de 10")
end)
G.preparar(TheWorld) -- no jogo de cada um isto acontece com o mundo nascendo
for _, p in ipairs(G.PRESETS) do G.escolher_preset(p.nome) ve("preset " .. p.nome, G.preset() == p.nome) end
G.escolher_preset("normal")
print("GRAF FIM, falhas: " .. falhas)
