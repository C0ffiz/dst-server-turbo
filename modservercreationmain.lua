-- Roda na tela de criar ou abrir um mundo, no PC de quem hospeda, com este mod ligado nele.
-- Quantas vezes por segundo o mundo manda novidades aos jogadores (tick_rate). O jogo usa 15 e reescreve o cluster.ini cada vez
-- que abre o mundo: mudar o arquivo não adianta. Mas ele copia para lá a opção "tick_rate" das configurações dele, que se muda
-- com a mesma função que o menu de Opções usa. Vale para todos os mundos abertos por este PC, até ser mudada de novo.
local G = GLOBAL
local servico = G.getmetatable(G.TheSystemService).__index
if type(servico) ~= "table" or type(servico.StartDedicatedServers) ~= "function" or G.rawget(G, "OTIMIZADOR_ABRIR") ~= nil then return end
G.rawset(G, "OTIMIZADOR_ABRIR", true)

local VALE = { [15] = true, [30] = true, [60] = true }
local abrir = servico.StartDedicatedServers
servico.StartDedicatedServers = function(self, vaga, cavernas, info, ...)
    local certo, erro = G.pcall(function()
        -- as escolhas dos mods deste mundo, como o jogo as manda para o servidor (servercreationscreen.lua)
        local mod = G.ShardSaveGameIndex:GetSlotEnabledServerMods(vaga)[modname]
        local quantas = mod ~= nil and mod.enabled and (mod.configuration_options or {}).REDE or nil
        if VALE[quantas] then
            G.TheSim:SetSetting("network", "tick_rate", tostring(quantas))
            print("[otimizador] atualizações por segundo nos mundos deste PC: " .. quantas)
        end
    end)
    if not certo then print("[otimizador] ERRO ao abrir o mundo: " .. tostring(erro)) end
    return abrir(self, vaga, cavernas, info, ...)
end
