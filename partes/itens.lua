-- Cada item solto é um objeto a mais para o servidor enviar e para o PC de cada jogador desenhar.
-- Quando um item cai, ele entra na pilha igual mais próxima, e a pilha recolhe os iguais soltos em volta. Bicho, isca de armadilha e item pegando fogo ficam de fora.
-- Também fica de fora o que largou quem pediu, no menu do jogo, para não juntar: item.nao_juntar é o número desse jogador.
local G = GLOBAL
local RAIO, ESPERA, TENTATIVAS = 4, 1, 3
local VISTA = 40 -- ao ligar, arruma o que já está no chão até onde os jogadores enxergam
local PRECISA, EVITA = { "_inventoryitem", "_stackable" }, { "INLIMBO", "fire", "smolder", "NOCLICK", "catchable" }
local ligado = false

local function serve(item)
    local c = item.components
    return item:IsValid() and not item.nao_juntar and c.stackable ~= nil and c.inventoryitem ~= nil and not c.stackable:IsFull()
        and not item:IsInLimbo() and not c.inventoryitem:IsHeld() and c.inventoryitem.canbepickedup
        and c.health == nil and c.locomotor == nil and c.workable == nil
        and not (c.bait ~= nil and c.bait.trap ~= nil)
        and not (c.burnable ~= nil and (c.burnable:IsBurning() or c.burnable:IsSmoldering()))
end

-- os iguais já pousados em volta, do mais perto para o mais longe
local function iguais(item)
    local x, y, z = item.Transform:GetWorldPosition()
    local r = {}
    for _, outro in ipairs(G.TheSim:FindEntities(x, y, z, RAIO, PRECISA, EVITA)) do
        if outro ~= item and serve(outro) and outro.components.inventoryitem.is_landed and outro.components.stackable:CanStackWith(item) then
            r[#r + 1] = outro
        end
    end
    return r
end

local function juntar(item, vez)
    if not ligado or not serve(item) then return end
    if not item.components.inventoryitem.is_landed then -- ainda quicando
        if vez < TENTATIVAS then item:DoTaskInTime(ESPERA, juntar, vez + 1) end
        return
    end
    local pilha = item
    for _, outra in ipairs(iguais(item)) do
        outra.components.stackable:Put(item)
        if not item:IsValid() then
            pilha = outra
            break
        end
    end
    for _, solto in ipairs(serve(pilha) and iguais(pilha) or {}) do
        if not serve(pilha) then break end -- encheu
        pilha.components.stackable:Put(solto)
    end
end

local function caiu(item)
    if not ligado then return end
    if item.tarefa_juntar ~= nil then item.tarefa_juntar:Cancel() end
    item.tarefa_juntar = item:DoTaskInTime(ESPERA, juntar, 1)
end

JUNTAR = caiu -- para o menu: quem mudou de ideia sobre o que largou

local function arrumar_a_vista()
    for _, jogador in ipairs(G.AllPlayers) do
        local x, y, z = jogador.Transform:GetWorldPosition()
        for _, item in ipairs(G.TheSim:FindEntities(x, y, z, VISTA, PRECISA, EVITA)) do caiu(item) end
    end
end

local itens = {}
function itens.juntar_itens()
    AddComponentPostInit("stackable", function(self)
        self.inst:ListenForEvent("ondropped", caiu)
        self.inst:ListenForEvent("on_loot_dropped", caiu)
    end)
    return function(ligar)
        ligado = ligar
        if ligar then arrumar_a_vista() end
    end
end
return itens
