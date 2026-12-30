-- Larga uma tora tirada de uma pilha da mochila pela mesma ação que o clique do jogador usa, a várias distâncias de uma pilha
-- que já está no chão, com a escolha em Sim e em Não.
local x, y, z = TheWorld.components.playerspawner:GetAnySpawnPoint()
local p = SpawnPrefab("wilson") p.userid, p.name = "KU_larga", "larga" p.Transform:SetPosition(x, 0, z) p.components.health:SetInvincible(true)
local function escolha(v) GetModRPCHandler("painel_servidor", "ola")(p, "1", 0, v) end
local casos, i = { { 1, .5 }, { 1, 2 }, { 1, 3.5 }, { 1, 6 }, { 0, .5 }, { 0, 2 } }, 0
local function limpa() for _, e in ipairs(TheSim:FindEntities(x, 0, z, 25, { "_inventoryitem" })) do if e.prefab == "log" and not e:IsInLimbo() then e:Remove() end end p.components.inventory:DestroyContents() end
local resto
local function proximo()
    i = i + 1
    local c = casos[i]
    limpa()
    if c == nil then return resto() end
    escolha(c[1])
    local chao = SpawnPrefab("log") chao.components.stackable:SetStackSize(4) chao.entity:SetCanSleep(false) chao.Transform:SetPosition(x + 3, 0, z + 3)
    local mao = SpawnPrefab("log") mao.components.stackable:SetStackSize(3) p.components.inventory:GiveItem(mao)
    p:DoTaskInTime(1, function()
        local b = BufferedAction(p, nil, ACTIONS.DROP, p.components.inventory:FindItem(function(e) return e.prefab == "log" end), Vector3(x + 3 + c[2], 0, z + 3)) b.options.wholestack = false
        ACTIONS.DROP.fn(b)
        for _, e in ipairs(TheSim:FindEntities(x, 0, z, 25, { "_inventoryitem" })) do e.entity:SetCanSleep(false) end
        p:DoTaskInTime(3.5, function()
            local n, s = 0, {}
            for _, e in ipairs(TheSim:FindEntities(x, 0, z, 25, { "_inventoryitem" })) do if e.prefab == "log" and not e:IsInLimbo() then n = n + 1 s[n] = e.components.stackable:StackSize() end end
            table.sort(s)
            local junta = c[1] == 1 and c[2] < 4
            print(string.format("LARGA %s escolha=%s distancia=%.1f pilhas no chao: %s", (junta and n == 1 and s[1] == 5 or not junta and n == 2) and "ok   " or "FALHA", c[1] == 1 and "sim" or "nao", c[2], table.concat(s, "+")))
            proximo()
        end)
    end)
end
local function pilhas()
    local s = {}
    for _, e in ipairs(TheSim:FindEntities(x, 0, z, 25, { "_inventoryitem" })) do if e.prefab == "log" and not e:IsInLimbo() then s[#s + 1] = e.components.stackable:StackSize() end end
    table.sort(s)
    return table.concat(s, "+")
end
local function diz(nome, esperado) local v = pilhas() print("LARGA " .. (v == esperado and "ok   " or "FALHA") .. " " .. nome .. ": " .. v) end
local function acorda() for _, e in ipairs(TheSim:FindEntities(x, 0, z, 25, { "_inventoryitem" })) do e.entity:SetCanSleep(false) end end
local function larga(n, dx) for k = 1, n do local i = SpawnPrefab("log") p.components.inventory:GiveItem(i) p.components.inventory:DropItem(p.components.inventory:FindItem(function(e) return e.prefab == "log" end), false, false, Vector3(x + dx + k * .6, 0, z)) end acorda() end
function resto()
    escolha(0) larga(4, 0)
    p:DoTaskInTime(3.5, function()
        diz("quatro toras largadas em Nao ficam soltas", "1+1+1+1")
        escolha(1)
        p:DoTaskInTime(3.5, function()
            diz("mudou para Sim: as que ja tinha largado se juntam", "4")
            limpa() OTIMIZADOR.ligar("juntar_itens", false) larga(3, 0)
            p:DoTaskInTime(3.5, function()
                diz("desligado para todos, ficam soltas", "1+1+1")
                OTIMIZADOR.ligar("juntar_itens", true)
                p:DoTaskInTime(3.5, function()
                    diz("ligou de novo: arruma o que ja esta no chao", "3")
                    limpa()
                    for k = 1, 3 do local e = SpawnPrefab("log") e.entity:SetCanSleep(false) e.Transform:SetPosition(x + k, 0, z) end
                    larga(1, 1)
                    p:DoTaskInTime(3.5, function()
                        diz("uma que cai recolhe as soltas em volta", "4")
                        limpa()
                        local a, b = SpawnPrefab("log"), SpawnPrefab("log") a.components.stackable:SetStackSize(19) b.components.stackable:SetStackSize(5)
                        for k, e in ipairs({ a, b }) do e.entity:SetCanSleep(false) e.Transform:SetPosition(x + k, 0, z) end
                        larga(1, 0)
                        p:DoTaskInTime(3.5, function() diz("pilha cheia nao perde nada", "5+20") limpa() p:Remove() print("LARGA FIM") end)
                    end)
                end)
            end)
        end)
    end)
end
proximo()
