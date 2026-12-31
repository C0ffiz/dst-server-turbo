-- Prova da parte do servidor do painel (roda na superfície da bancada, com as cavernas ligadas). Cada linha "PROVA ok/FALHA".
-- Jogadores de mentira pedem; o que iria para o PC deles fica guardado em _P.saiu.
_P = { saiu = {}, res = {} }
local function anota(nome, certo, nota) _P.res[#_P.res + 1] = (certo and "ok    " or "FALHA ") .. nome .. (nota ~= nil and " (" .. tostring(nota) .. ")" or "") end
local mandar = SendModRPCToClient
SendModRPCToClient = function(rpc, quem, ...) _P.saiu[#_P.saiu + 1] = { rpc = rpc, quem = quem, ... } end
local tabela = getmetatable(TheNet).__index
local cliente = tabela.GetClientTableForUser
tabela.GetClientTableForUser = function(self, id) if id == "KU_dono" then return { admin = true } elseif id == "KU_amigo" then return { admin = false } end return cliente(self, id) end

local x, y, z = TheWorld.components.playerspawner:GetAnySpawnPoint()
local function pessoa(id, dx)
    local p = SpawnPrefab("wilson")
    p.userid, p.name = id, id
    p.Transform:SetPosition(x + dx, 0, z)
    p.components.health:SetInvincible(true)
    return p
end
local dono, amigo = pessoa("KU_dono", 0), pessoa("KU_amigo", 24)
local function pede(nome, quem, ...) GetModRPCHandler("painel_servidor", nome)(quem, ...) end
local ESTADO, MEDIDA = GetClientModRPC("painel_servidor", "estado"), GetClientModRPC("painel_servidor", "medida")
local function ultimo(rpc, quem)
    for i = #_P.saiu, 1, -1 do
        local s = _P.saiu[i]
        if s.rpc == rpc and (s.quem == quem or type(s.quem) == "table" and table.contains(s.quem, quem)) then return s, i end
    end
end
local json = require("json")
local function estado(quem) local s = ultimo(ESTADO, quem) return s ~= nil and json.decode(s[1]) or {} end
local function pilhas(p) local px, py, pz = p.Transform:GetWorldPosition() local n = 0
    for _, e in ipairs(TheSim:FindEntities(px, py, pz, 6, { "_inventoryitem" })) do if e.prefab == "log" and not e:IsInLimbo() then n = n + 1 end end return n end
local function larga(p, vezes) for _ = 1, vezes do local i = SpawnPrefab("log") i.entity:SetCanSleep(false) p.components.inventory:GiveItem(i) p.components.inventory:DropItem(i, true) end end
local function limpa(p) local px, py, pz = p.Transform:GetWorldPosition() for _, e in ipairs(TheSim:FindEntities(px, py, pz, 12, { "_inventoryitem" })) do if e.prefab == "log" then e:Remove() end end end

local passos = {
    { 0, function() pede("ola", dono, "0.1.0", 1, 1) pede("ola", amigo, "0.1.0", 0, 0) for _ = 1, 50 do pede("ola", amigo, "0.1.0", 0, 0) end end },
    { 1, function()
        local n = 0 for _, s in ipairs(_P.saiu) do if s.rpc == ESTADO and s.quem == "KU_amigo" then n = n + 1 end end
        anota("cinquenta pedidos seguidos viram uma resposta", n == 1, n)
        local d, a = estado("KU_dono"), estado("KU_amigo")
        anota("o dono é administrador e o amigo não", d.admin == true and a.admin == false)
        anota("opções", d.opcoes and d.opcoes.juntar_itens == true and d.opcoes.leve == true and d.opcoes.salvar_sem_travar == true, json.encode(d.opcoes or {}))
        anota("informações", d.info and d.info.motor:find("^%d") ~= nil and d.info.paginas == true and d.info.rede == 60, json.encode(d.info or {}))
        anota("superfície", d.caverna == false)
    end },
    { 5, function()
        local m = ultimo(MEDIDA, "KU_dono")
        anota("medida chega a quem pediu", m ~= nil and m[1] > 0 and m[1] < 1 and m[2] > 0 and m[3] >= m[2] and m[4] > .9 and m[5] > 300, m and string.format("uso %.3f, %.2f ms, pior %.1f, ritmo %.3f, %d MB, %d jogadores", m[1], m[2], m[3], m[4], m[5], m[6]) or "nada")
        anota("medida não chega a quem não pediu", ultimo(MEDIDA, "KU_amigo") == nil)
        larga(dono, 5) larga(amigo, 5)
    end },
    { 5, function()
        anota("o que o dono larga se junta", pilhas(dono) == 1, pilhas(dono)) anota("o que o amigo larga não se junta", pilhas(amigo) == 5, pilhas(amigo))
        limpa(dono) limpa(amigo) pede("ola", amigo, "0.1.0", 0, 1) larga(amigo, 5)
    end },
    { 5, function()
        anota("o amigo mudou de ideia e agora junta", pilhas(amigo) == 1, pilhas(amigo)) limpa(amigo)
        pede("todos", amigo, "juntar_itens", 0)
        anota("quem não é administrador não muda nada", OTIMIZADOR.estado().juntar_itens == true)
        pede("todos", dono, "juntar_itens", 0) pede("todos", dono, "leve", 0)
        anota("o administrador desliga", OTIMIZADOR.estado().juntar_itens == false and OTIMIZADOR.estado().camera == false, OTIMIZADOR.lista())
        larga(dono, 5)
    end },
    { 5, function()
        anota("desligado para todos, nada se junta", pilhas(dono) == 5, pilhas(dono)) limpa(dono)
        anota("todos ficam sabendo", estado("KU_amigo").opcoes.juntar_itens == false and estado("KU_dono").opcoes.leve == false)
        for _, lixo in ipairs({ { "todos", dono, "inexistente", 1 }, { "todos", dono, 5, 1 }, { "todos", dono, "leve", "sim" }, { "todos", dono, "leve", true }, { "todos", dono, "leve", 7 }, { "todos", dono }, { "ola", dono, {}, "x", 3 }, { "salvar", amigo }, { "ola", amigo } }) do
            pede(lixo[1], unpack(lixo, 2, 5))
        end
        anota("pedidos estragados não mudam nada", OTIMIZADOR.estado().juntar_itens == false and OTIMIZADOR.estado().camera == false)
        pede("todos", dono, "juntar_itens", 1) pede("todos", dono, "leve", 1)
        pede("todos", dono, "salvar_sem_travar", 0) pede("todos", dono, "salvar_sem_travar", 1)
        anota("volta a ligar", not OTIMIZADOR.lista():find("nao"), OTIMIZADOR.lista())
        _P.antes = TheNet:GetCurrentSnapshot() pede("salvar", dono) pede("salvar", dono)
    end },
    { 9, function()
        anota("salvar agora grava uma vez", TheNet:GetCurrentSnapshot() == _P.antes + 1, _P.antes .. " para " .. TheNet:GetCurrentSnapshot())
        pede("ola", dono, "0.1.0", 0, 1) _P.n = #_P.saiu
    end },
    { 5, function()
        local n = 0 for i = _P.n + 1, #_P.saiu do if _P.saiu[i].rpc == MEDIDA then n = n + 1 end end
        anota("sem ninguém pedindo, para de medir", n == 0, n)
        TheWorld:PushEvent("ms_playerleft", dono)
        SendModRPCToClient, tabela.GetClientTableForUser = mandar, cliente
        dono:Remove() amigo:Remove()
        for _, r in ipairs(_P.res) do print("PROVA " .. r) end
        print("PROVA FIM")
    end },
}
local function seguir(i)
    local p = passos[i]
    if p == nil then return end
    TheWorld:DoTaskInTime(p[1], function()
        local certo, erro = xpcall(p[2], debug.traceback)
        if not certo then print("PROVA FALHA passo " .. i .. ": " .. tostring(erro):gsub("\n", " / ")) print("PROVA FIM") return end
        seguir(i + 1)
    end)
end
seguir(1)
