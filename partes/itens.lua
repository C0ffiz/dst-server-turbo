-- Cada item solto é um objeto a mais para o servidor enviar e para o PC de cada jogador desenhar.
-- Quando um item cai, ele entra na pilha igual mais próxima, e a pilha recolhe os iguais soltos em volta. Bicho, isca de armadilha e item pegando fogo ficam de fora.
-- Também fica de fora o que largou quem pediu, no menu do jogo, para não juntar: item.nao_juntar é o número desse jogador.
-- Quem recolhe com o Action Queue pega assim que o item cai. Se ele some nessa hora para dentro de outra pilha, o personagem
-- pega o vazio e fica preso na pose. Por isso:
--   * o que nasce junto (os troncos de uma árvore) já cai como uma pilha só, no ciclo seguinte: o PC de quem está perto mal chega
--     a saber dos outros, com qualquer ping. O Action Queue pega com 0,3 s, antes de qualquer espera;
--   * com o que já havia em volta, junta meio segundo depois da queda. Os itens pousam em 0,40 a 0,47 s (medido), e o
--     ActionQueue Neo espera até 0,75 s quando percebe que o servidor junta;
--   * o item que alguém já foi pegar não some: são os outros que entram nele;
--   * com ping alto o servidor só fica sabendo tarde de quem foi pegar o quê. Por isso, do que acabou de cair, fica o mais perto
--     de um jogador, que é o que o Action Queue busca primeiro. Uma pilha que já estava ali não sai do lugar.
local G = GLOBAL
local RAIO, ESPERA = 4, .5
local REPETE, TENTATIVAS = .1, 15 -- ainda no ar: quem foi lançado longe demora mais
local BERCO, JUNTOS = 2, .1 -- o que nasce junto: a esta distância e com esta diferença de tempo, no máximo
local NOVO = 3 -- segundos em que um item ainda é "o que acabou de cair"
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

-- alguém já está pegando este, ou indo até ele
local function tem_dono(item)
    for _, jogador in ipairs(G.AllPlayers) do
        local acao = jogador:GetBufferedAction()
        if acao ~= nil and acao.target == item then return true end
    end
    return false
end

-- os iguais em volta, do mais perto para o mais longe: os já pousados, ou, com irmaos, os que nasceram junto
local function iguais(item, irmaos)
    local x, y, z = item.Transform:GetWorldPosition()
    local agora, r = G.GetTime(), {}
    for _, outro in ipairs(G.TheSim:FindEntities(x, y, z, irmaos and BERCO or RAIO, PRECISA, EVITA)) do
        local vale
        if irmaos then
            vale = outro.caiu_em ~= nil and agora - outro.caiu_em <= JUNTOS
        else
            vale = outro.components.inventoryitem ~= nil and outro.components.inventoryitem.is_landed
        end
        if outro ~= item and vale and serve(outro) and outro.components.stackable:CanStackWith(item) then
            r[#r + 1] = outro
        end
    end
    return r
end

local function ate_um_jogador(item)
    local x, y, z = item.Transform:GetWorldPosition()
    local menor = math.huge
    for _, jogador in ipairs(G.AllPlayers) do menor = math.min(menor, jogador:GetDistanceSqToPoint(x, y, z)) end
    return menor
end

-- qual fica, entre o item e os iguais em volta
local function escolher(item, volta)
    if tem_dono(item) then return item end
    for _, outra in ipairs(volta) do
        if tem_dono(outra) then return outra end
    end
    local agora = G.GetTime()
    for _, outra in ipairs(volta) do -- da mais perto para a mais longe
        if outra.caiu_em == nil or agora - outra.caiu_em > NOVO then return outra end
    end
    local fica, perto = item, ate_um_jogador(item)
    for _, outra in ipairs(volta) do
        local d = ate_um_jogador(outra)
        if d < perto then fica, perto = outra, d end
    end
    return fica
end

local function juntar(item, vez)
    if not ligado or not serve(item) then return end
    if not item.components.inventoryitem.is_landed then
        if vez < TENTATIVAS then item.tarefa_juntar = item:DoTaskInTime(REPETE, juntar, vez + 1) end
        return
    end
    local pilha = escolher(item, iguais(item))
    if pilha ~= item then
        pilha.components.stackable:Put(item)
        if item:IsValid() and vez < TENTATIVAS then juntar(item, vez + 1) end -- ela encheu: a sobra procura outra
    end
    for _, solto in ipairs(serve(pilha) and iguais(pilha) or {}) do
        if not serve(pilha) then break end -- encheu
        if not tem_dono(solto) then pilha.components.stackable:Put(solto) end
    end
    if pilha:IsValid() and pilha.components.stackable:IsStack() then pilha.caiu_em = nil end -- já é uma pilha: quem chegar depois entra nela
end

local function juntar_irmaos(item)
    if not ligado or not serve(item) then return end
    local irmaos = iguais(item, true)
    if #irmaos == 0 then return end
    local fica = escolher(item, irmaos)
    irmaos[#irmaos + 1] = item
    for _, outro in ipairs(irmaos) do
        if outro ~= fica and serve(fica) and not tem_dono(outro) then fica.components.stackable:Put(outro) end
    end
end

local function caiu(item)
    if not ligado then return end
    if item.tarefa_juntar ~= nil then item.tarefa_juntar:Cancel() end
    item.caiu_em = G.GetTime()
    item.tarefa_juntar = item:DoTaskInTime(ESPERA, juntar, 1)
    item:DoTaskInTime(0, juntar_irmaos) -- quem o criou ainda pode estar mexendo nele agora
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
