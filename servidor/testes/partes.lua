-- Quanto de cada ciclo vai para tarefas, componentes, animação de estados, criaturas pensando e o resto do programa.
-- Depois, quais criaturas e componentes pesam mais. Imprime "PARTES". Uso no console da bancada; espera _MARCA e _SEG.
-- O programa guarda a função Update na partida, então o ciclo é marcado por RunScheduler (começo) e BrainManager.Update (fim).
local clk, seg, marca = os.clock, _SEG or 15, _MARCA or "?"
local T, n, ini = { tar = 0, sg = 0, cer = 0, lua = 0 }, 0, nil
local oR, oS, oB = RunScheduler, SGManager.Update, BrainManager.Update
local function medida() local m = rawget(_G, "OTIMIZADOR") and OTIMIZADOR.medida and OTIMIZADOR.medida() return m end
rawset(_G, "RunScheduler", function(t) local a = clk() ini = ini or a oR(t) T.tar = T.tar + clk() - a end)
SGManager.Update = function(s, t) local a = clk() oS(s, t) T.sg = T.sg + clk() - a end
BrainManager.Update = function(s, t) local a = clk() oB(s, t) local b = clk() T.cer = T.cer + b - a if ini then T.lua = T.lua + b - ini n = n + 1 ini = nil end end
local m0 = medida()
local function ordena(t, titulo, q) local a = {} for k, v in pairs(t) do a[#a + 1] = { k, v[1], v[2] } end table.sort(a, function(x, y) return x[2] > y[2] end)
    local s = {} for i = 1, math.min(q, #a) do s[i] = string.format("%s %.3f ms (%.1fx)", tostring(a[i][1]), a[i][2] * 1000 / n, a[i][3] / n) end print("PARTES " .. marca .. " " .. titulo .. ": " .. table.concat(s, ", ")) end
TheWorld:DoTaskInTime(seg, function()
    rawset(_G, "RunScheduler", oR) SGManager.Update = oS BrainManager.Update = oB
    local m1, f = medida(), 1000 / math.max(n, 1)
    local acordadas, cer = 0, 0 for _, e in pairs(Ents) do if not e:IsAsleep() then acordadas = acordadas + 1 end end for b in pairs(BrainManager.instances) do if not b.inst:IsAsleep() then cer = cer + 1 end end
    local campos = {} for k, v in pairs(m1 or {}) do if type(v) == "number" then campos[#campos + 1] = string.format("%s=%.4f>%.4f", k, m0[k] or 0, v) end end print("PARTES " .. marca .. " medidor " .. table.concat(campos, " "))
    print(string.format("PARTES %s lua=%.3f tarefas=%.3f componentes=%.3f estados=%.3f criaturas=%.3f ms/ciclo | %d ciclos, %d acordadas, %d criaturas pensando", marca,
        T.lua * f, T.tar * f, (T.lua - T.tar - T.sg - T.cer) * f, T.sg * f, T.cer * f, n, acordadas, cer))
    -- segunda passada: quem pesa em cada parte (os valores somam o custo do próprio cronômetro)
    n = 0 local cr, co = {}, {}
    local function soma(t, k, d) local v = t[k] if v == nil then v = { 0, 0 } t[k] = v end v[1] = v[1] + d v[2] = v[2] + 1 end
    BrainManager.Update = function(s, t) oB(s, t) n = n + 1 end
    local bo = Brain.OnUpdate Brain.OnUpdate = function(s) local a = clk() bo(s) soma(cr, s.inst.prefab, clk() - a) end
    local cb = {} for b in pairs(BrainManager.instances) do local mt = getmetatable(b) if mt and mt.OnUpdate == bo and not cb[mt] then cb[mt] = true mt.OnUpdate = Brain.OnUpdate end end
    local feitas = {} for _, e in pairs(UpdatingEnts) do for c in pairs(e.updatecomponents or {}) do local mt = getmetatable(c) if mt and mt.OnUpdate and not feitas[mt] and rawget(c, "OnUpdate") == nil then
        local nome, fo = e:GetComponentName(c), mt.OnUpdate feitas[mt] = fo mt.OnUpdate = function(s, dt) local a = clk() fo(s, dt) soma(co, nome, clk() - a) end end end end
    TheWorld:DoTaskInTime(seg, function()
        BrainManager.Update = oB Brain.OnUpdate = bo for mt in pairs(cb) do mt.OnUpdate = bo end for mt, fo in pairs(feitas) do mt.OnUpdate = fo end
        n = math.max(n, 1) ordena(cr, "criaturas", 9) ordena(co, "componentes", 12) print("PARTES " .. marca .. " FIM")
    end)
end)
