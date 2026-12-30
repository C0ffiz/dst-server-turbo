-- As tarefas agendadas se acumulam num mesmo ciclo? Quanto custam as buscas por entidades e quanta memória cada ciclo gasta?
-- Imprime "TAREFAS". Uso no console da bancada; espera _SEG.
local clk, seg = os.clock, _SEG or 15
local oT, oB, mt = scheduler.OnTick, BrainManager.Update, getmetatable(TheSim).__index
local tar, qtd, ciclo, ini, bt, bn, mem, m0 = {}, {}, {}, nil, 0, 0, 0, 0
local oF = mt.FindEntities
mt.FindEntities = function(...) local a = clk() local r = oF(...) bt = bt + clk() - a bn = bn + 1 return r end
scheduler.OnTick = function(s, t) local q = 0 for _ in pairs(s.attime[t] or {}) do q = q + 1 end qtd[#qtd + 1] = q m0 = collectgarbage("count") ini = clk() oT(s, t) tar[#tar + 1] = (clk() - ini) * 1000 end
BrainManager.Update = function(s, t) oB(s, t) if ini then ciclo[#ciclo + 1] = (clk() - ini) * 1000 mem = mem + math.max(0, collectgarbage("count") - m0) end end
TheWorld:DoTaskInTime(seg, function()
    scheduler.OnTick = nil if scheduler.OnTick ~= oT then scheduler.OnTick = oT end BrainManager.Update = oB mt.FindEntities = oF
    local function f(t) table.sort(t) local s = 0 for _, v in ipairs(t) do s = s + v end return string.format("media %.2f meio %.2f p99 %.2f max %.2f", s / #t, t[math.ceil(#t * .5)], t[math.ceil(#t * .99)], t[#t]) end
    local n = #ciclo
    print("TAREFAS tempo (ms): " .. f(tar)) print("TAREFAS quantas por ciclo: " .. f(qtd)) print("TAREFAS ciclo Lua inteiro (ms): " .. f(ciclo))
    print(string.format("TAREFAS buscas: %.1f por ciclo, %.3f ms por ciclo | memoria nova: %.1f KB por ciclo | %d ciclos", bn / n, bt * 1000 / n, mem / n, n)) print("TAREFAS FIM")
end)
