-- O medidor feito só com scripts (partes/medidor.lua) contra o programa que mede por fora, na mesma janela de tempo, com o
-- servidor parado e com trabalho extra de 5, 15 e 45 ms por ciclo. Imprime "MEDIDOR" e no fim "MEDIDOR FIM".
local f = kleiloadlua(MODS_ROOT .. OTIMIZADOR_MOD .. "/partes/medidor.lua")
setfenv(f, setmetatable({ GLOBAL = _G }, { __index = _G }))
local M = f()
M.instalar()

local extra = 0
local tarefa = TheWorld:DoStaticPeriodicTask(0, function()
    local fim = os.clock() + extra / 1000
    while os.clock() < fim do end
end)

local function uma(casos)
    local ms = table.remove(casos, 1)
    if ms == nil then
        tarefa:Cancel()
        print("MEDIDOR FIM")
        return
    end
    extra = ms
    TheWorld:DoStaticTaskInTime(2, function()
        M.ler() OTIMIZADOR.medida()
        local a, x, k = M.ler(), OTIMIZADOR.medida(), GetTick()
        TheWorld:DoStaticTaskInTime(7, function()
            local b, y, n = M.ler(), OTIMIZADOR.medida(), GetTick() - k
            local t, tx = b.quando - a.quando, y.quando - x.quando
            print(string.format("MEDIDOR extra=%d ms | scripts: carga %.1f%% ciclo %.2f ms pior %.0f ms ritmo %.0f%% | programa: carga %.1f%% ciclo %.2f ms pior %.0f ms ritmo %.0f%%", ms,
                (b.trabalho - a.trabalho) / t * 100, (b.trabalho - a.trabalho) * 1000 / (b.ciclo - a.ciclo), b.pior, (b.ciclo - a.ciclo) * FRAMES / t * 100,
                (y.trabalho - x.trabalho) / tx * 100, (y.trabalho - x.trabalho) * 1000 / n, y.pior, n * FRAMES / tx * 100))
            uma(casos)
        end)
    end)
end
uma({ 0, 5, 15, 45 })
