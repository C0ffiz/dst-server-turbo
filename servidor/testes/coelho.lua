-- Prova da ideia "esperar 0,5 s depois de uma busca por comida sem resultado" no coelho: liga e desliga no mesmo servidor.
-- Imprime "COELHO". Uso no console da bancada.
TheWorld:PushEvent("ms_setphase", "day")
local clk, x, _, z = os.clock, AllPlayers[1].Transform:GetWorldPosition()
local L = {} for i = 1, 60 do local a = i / 60 * 2 * PI local c = SpawnPrefab("rabbit") c.Transform:SetPosition(x + math.cos(a) * 16, 0, z + math.sin(a) * 16) c.entity:SetCanSleep(false) c.persists = false L[i] = c end
TheWorld:DoTaskInTime(2, function()
    local lim, t, busca, nb, com, sem = false, 0, 0, 0, 0, 0
    for _, c in ipairs(L) do
        local nos = c:IsValid() and c.brain and c.brain.bt and c.brain.bt.root.children local no = nos and #nos == 9 and nos[8]
        if no and no.name == "DoAction" and type(no.getactionfn) == "function" then com = com + 1
            local f, prox = no.getactionfn, 0
            no.getactionfn = function(i) local ag = GetTime() if lim and ag < prox then return nil end local a = clk() local r = f(i) busca = busca + clk() - a nb = nb + 1 if not r then prox = ag + .5 end return r end
        else sem = sem + 1 end
    end
    print("COELHO com o ponto esperado: " .. com .. ", sem: " .. sem)
    local oB, n = BrainManager.Update, 0
    BrainManager.Update = function(s, k) local a = clk() oB(s, k) t = t + clk() - a n = n + 1 end
    local S, ordem = { [true] = { 0, 0, 0, 0 }, [false] = { 0, 0, 0, 0 } }, { false, true, true, false, false, true, true, false }
    local function vez(k)
        if k > 1 then local s = S[ordem[k - 1]] s[1] = s[1] + t s[2] = s[2] + busca s[3] = s[3] + nb s[4] = s[4] + n end
        if k > #ordem then BrainManager.Update = oB local v = 0 for _, c in ipairs(L) do if c:IsValid() then v = v + 1 end end
            for _, m in ipairs({ false, true }) do local s = S[m] print(string.format("COELHO %s: criaturas pensando %.3f ms/ciclo, busca por comida %.3f ms/ciclo, %.2f buscas/ciclo, %d ciclos", m and "com espera" or "original", s[1] * 1000 / s[4], s[2] * 1000 / s[4], s[3] / s[4], s[4])) end
            for _, c in ipairs(L) do if c:IsValid() then c:Remove() end end print("COELHO FIM, vivos " .. v) return end
        lim, t, busca, nb, n = ordem[k], 0, 0, 0, 0 TheWorld:DoTaskInTime(3, function() vez(k + 1) end)
    end
    vez(1)
end)
