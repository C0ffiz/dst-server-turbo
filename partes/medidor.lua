-- Mede o servidor só com os scripts do jogo, para quem não tem o programa que mede por fora (servidor/nativo.c, só Linux).
-- O motor guarda as funções principais ao ligar, mas a cada quadro elas chamam outras pelo nome: a primeira é o
-- TheFrontEnd:Update e a última o EmitterManager:PostUpdate. Fica de fora o que o motor faz depois, como mandar a rede.
--
-- No Linux o os.clock conta tempo de processador, e não de relógio. Por isso o tempo que passou vem do os.time, que só tem
-- segundos inteiros: guardamos uma foto dos números no instante em que o segundo vira.
--
-- No mundo que alguém hospeda sem cavernas, o jogo dele é o servidor, e estas funções rodam a cada quadro da tela. Só contam os
-- quadros em que o mundo andou um ciclo: senão, quanto mais FPS, mais "pesado" o servidor pareceria.
local G = GLOBAL
local clock, time, tick = G.os.clock, G.os.time, G.GetTick

local inicio, soma, pior = nil, 0, 0    -- em segundos
local foto                              -- { quando, trabalho, ciclo }
local com_tela, ciclo = not G.TheNet:IsDedicated(), nil

local function comecou()
    local s = time()
    if foto == nil or s ~= foto.quando then foto = { quando = s, trabalho = soma, ciclo = tick() } end
    inicio = clock()
end

local function acabou()
    if inicio == nil then return end
    local t = clock() - inicio
    inicio = nil
    local antes = ciclo
    ciclo = tick()
    if com_tela and ciclo == antes then return end
    if t > 0 then
        soma = soma + t
        if t > pior then pior = t end
    end
end

return {
    instalar = function()
        local frente, emissores = G.TheFrontEnd, G.EmitterManager
        local primeira, ultima = frente.Update, emissores.PostUpdate
        frente.Update = function(...)
            comecou()
            return primeira(...)
        end
        emissores.PostUpdate = function(...)
            ultima(...)
            acabou()
        end
    end,
    -- como a medida do programa: segundos, e o pior quadro em ms desde a última pergunta. Sem a memória, que daqui não se vê
    ler = function()
        if foto == nil then return nil end
        local p = pior
        pior = 0
        return { quando = foto.quando, trabalho = foto.trabalho, ciclo = foto.ciclo, pior = p * 1000 }
    end,
}
