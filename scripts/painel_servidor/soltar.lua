-- O item que o personagem ia pegar sumiu um instante antes: entrou numa pilha, ou outro jogador o levou. O servidor não tem
-- mais o que responder, e a tela espera 2 segundos na pose de pegar (o TIMEOUT de SGwilson_client) antes de soltar o personagem.
-- Aqui ele solta logo. Só no PC do jogador, e só quando o alvo não existe mais.
local ESPERA = .2 -- o servidor pode só não ter contado ainda que deu certo

local function soltar(estado)
    local antes = estado.onupdate
    estado.onupdate = function(inst, ...)
        antes(inst, ...)
        local acao = inst.bufferedaction
        if inst.sg.currentstate ~= estado or acao == nil or acao.action ~= ACTIONS.PICKUP or acao.target == nil or acao.target:IsValid() then return end
        local agora, memoria = GetTime(), inst.sg.statemem
        memoria.sumiu = memoria.sumiu or agora
        if agora - memoria.sumiu >= ESPERA then inst:ClearBufferedAction() end -- sem ação, o próprio jogo encerra a pose
    end
end

-- sg = o wilson_client, ao ser criado. Com os dois mods ligados, só o primeiro mexe.
return function(sg)
    local estado = sg.states.doshortaction
    if estado == nil or type(estado.onupdate) ~= "function" or sg.solta_a_mao then return end
    sg.solta_a_mao = true
    soltar(estado)
end
