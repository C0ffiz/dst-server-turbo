-- Mundo, HUD, mouse e servidor de mentira para os testes do painel.
local json
local MOD = "painel_servidor"

local H = { mouse = { x = 640, y = 300, down = false }, pedidos = {}, chat = {} }

function H.achar(raiz, serve)
    if serve(raiz) then return raiz end
    for _, c in pairs(raiz.children or {}) do
        local r = H.achar(c, serve)
        if r ~= nil then return r end
    end
end

function H.textos(raiz, out)
    out = out or {}
    if raiz.shown == false then return out end
    if raiz.GetString ~= nil and raiz:GetString() ~= "" then out[#out + 1] = raiz:GetString() end
    for _, c in pairs(raiz.children or {}) do H.textos(c, out) end
    return out
end

function H.mostra(raiz, trecho)
    for _, t in ipairs(H.textos(raiz)) do
        if t:find(trecho, 1, true) then return true end
    end
    return false
end

local function ent(prefab, tags)
    local inst = CreateEntity(prefab)
    inst.entity:AddTransform()
    inst.prefab = prefab
    for _, t in ipairs(tags or {}) do inst:AddTag(t) end
    return inst
end

-- HUD com os cantos do jogo e um botão de outro mod onde o ícone ficaria
function H.novo_hud(com_vizinho)
    local Screen, Widget = require("widgets/screen"), require("widgets/widget")
    local MapControls = require("widgets/mapcontrols")
    if H.hud ~= nil then TheFrontEnd:PopScreen(H.hud) end
    H.hud = Screen("HUD")
    TheFrontEnd:PushScreen(H.hud)
    ThePlayer.HUD = H.hud
    H.hud.HasInputFocus = function() return TheFrontEnd:GetActiveScreen() ~= H.hud end
    local controles = H.hud:AddChild(Widget("Controls"))
    H.hud.controls, controles.owner = controles, ThePlayer
    local canto = controles:AddChild(Widget("bottomright"))
    canto:SetHAnchor(ANCHOR_RIGHT)
    canto:SetVAnchor(ANCHOR_BOTTOM)
    controles.bottomright_root = canto:AddChild(Widget("br_scale_root"))
    controles.mapcontrols = controles.bottomright_root:AddChild(MapControls())
    controles.mapcontrols:SetPosition(-60, 70, 0)
    if com_vizinho == "figura" then -- botão feito por outro mod sem o ImageButton, como o do projeto azul na tela do dono
        local f = controles.bottomright_root:AddChild(require("widgets/image")(HUD_ATLAS, "tab_book.tex"))
        f:SetScale(.36)
        f:SetPosition(-113, 68)
    elseif com_vizinho then
        local b = controles.bottomright_root:AddChild(require("widgets/imagebutton")(HUD_ATLAS, "tab_book.tex"))
        b:SetScale(.35)
        b:SetPosition(-130, 88)
        b:SetOnClick(function() end)
    end
    H.controles = controles
    return controles
end

-- o mod acabou de ver o HUD nascer
local function postfn(package)
    local ctor = require(package)._ctor
    while ctor ~= nil do
        local up = {}
        for i = 1, 10 do
            local nome, v = debug.getupvalue(ctor, i)
            if nome ~= nil then up[nome] = v end
        end
        if up.postfn == nil then break end
        if debug.getinfo(up.postfn, "S").source:find("otimizador-servidor", 1, true) then return up.postfn end
        ctor = up.constructor
    end
    error("o mod não se ligou a " .. package)
end

function H.passar(t) ENGINE.advance(t or .1) end

local ESTADO = { versao = "0.1.0", admin = true, caverna = false,
    opcoes = { juntar_itens = true, leve = true, salvar_sem_travar = true },
    info = { sistema = "linux", motor = "1.2.13", paginas = true, medidor = true, memoria = true, rede = 60 } }

function H.responder(muda)
    local e = json.decode(json.encode(ESTADO))
    for k, v in pairs(muda or {}) do e[k] = v end
    H.cliente.estado(json.encode(e))
end

-- a bancada não tem a classe da sombra, e o mod a procura ao carregar
DynamicShadow = DynamicShadow ~= nil and DynamicShadow.SetSize ~= nil and DynamicShadow or { SetSize = function() end, Enable = function() end }
ENGINE.is_client = true
-- Os efeitos de tela são numerados e desenhados pelo programa. Aqui, cada um atende pelo nome, e H.efeitos guarda o último pedido.
H.efeitos = {}
local carregar = require
function require(nome, ...)
    local r = carregar(nome, ...)
    if nome == "postprocesseffects" and H.numerado == nil then
        H.numerado = true
        local classe = getmetatable(PostProcessor).__index
        classe.EnablePostProcessEffect = function(_, qual, ligar) H.efeitos[qual or "?"] = ligar == true end
        classe.SetColourCubeData = function(_, canal, de, para) H.efeitos["cubo" .. canal] = tostring(para):match("([%w_]+)%.tex") end
        classe.SetColourCubeLerp = function(_, canal, quanto) H.efeitos["forca" .. canal] = quanto end
        classe.SetOverlayBlend = function(_, quanto) H.efeitos.veu = quanto end
    end
    return r
end
boot_game({ enabled = { ["otimizador-servidor"] = true } }) -- a bancada só abre o menu do jogo, que carrega mods de cliente: a cópia do teste se declara um
for _, n in ipairs({ "Bloom", "Distort", "ZoomBlur", "Lunacy" }) do PostProcessorEffects[n] = n end
json = require("json")
-- A bancada inventa um método que o programa do jogo não tem; usá-lo derrubou uma partida de verdade.
require("widgets/widget").GetWorldScale = function() error("O JOGO FECHARIA: o programa não tem GetWorldScale") end
open_menu()

local sim, net = getmetatable(TheSim).__index, getmetatable(TheNet).__index
sim.GetPosition = function() return H.mouse.x, H.mouse.y end
sim.GetDigitalControl = function(_, c) return c == CONTROL_PRIMARY and H.mouse.down end
net.GetAveragePing = function() return 38 end
net.GetServerModNames = function() return H.mods or { MOD } end
net.SendModRPCToServer = function(_, ns, id, ...)
    -- medido no servidor de verdade: o jogo perde o "false" no caminho, e quem recebe vê nil
    for i = 1, select("#", ...) do assert(type(select(i, ...)) ~= "boolean", "sim e não têm de ir como 1 e 0") end
    H.pedidos[#H.pedidos + 1] = { ns, id, ... }
end
H.cliente = require("painel_servidor/cliente")

function H.ultimo() return H.pedidos[#H.pedidos] or {} end
function H.pagina() return H.cliente.tela end
function H.linha(nome)
    for _, l in ipairs(H.pagina().linhas) do
        if l.nome ~= nil and l.nome:GetString():find(nome, 1, true) then return l end
    end
    error("sem a linha " .. nome .. "; há: " .. table.concat(H.textos(H.pagina()), " | "), 2)
end
function H.aba(i) H.pagina().abas.menu.items[i].onclick() end

TheWorld = ent("world")
ThePlayer = ent("wilson", { "player" })
ThePlayer.userid = "KU_teste"
ThePlayer.EnableMovementPrediction = function(_, v) H.previsao = v end
require("widgets/mapcontrols").RefreshTooltips = function() end -- a bancada não sabe o nome das teclas
VisitURL = function(url) H.site = url end
ChatHistory.SendCommandResponse = function(_, t) H.chat[#H.chat + 1] = t end

-- O mod engole os próprios erros para não fechar o jogo de ninguém; aqui eles têm de aparecer.
function H.sem_erros()
    for _, l in ipairs(T.log) do
        if l:find("[Painel] ERRO", 1, true) then error(l, 2) end
    end
end

function H.entrar(...) postfn("widgets/controls")(H.novo_hud(...)) end

-- entra e já recebe a resposta do servidor
function H.jogar(...)
    H.entrar(...)
    H.passar(1.2)
    H.responder()
    H.passar()
end

return H
