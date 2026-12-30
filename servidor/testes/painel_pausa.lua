-- Jogo pausado não é servidor lento: na pausa nenhuma medida sai, e a primeira depois dela não acusa lentidão. Sem
-- ninguém conectado o jogo não aceita pausar, então só o painel recebe a resposta de que está pausado.
local saiu, mandar = {}, SendModRPCToClient
local MEDIDA = GetClientModRPC("painel_servidor", "medida")
SendModRPCToClient = function(rpc, quem, ...) if rpc == MEDIDA then saiu[#saiu + 1] = { GetStaticTime(), ... } end end
local x, y, z = TheWorld.components.playerspawner:GetAnySpawnPoint()
local p = SpawnPrefab("wilson") p.userid, p.name = "KU_pausa", "pausa" p.Transform:SetPosition(x, 0, z)
GetModRPCHandler("painel_servidor", "ola")(p, "0.1.0", 1, 1)
local viu = 0
local function em(t, fn) TheWorld:DoStaticTaskInTime(t, fn) end
em(7, function()
    local antes = #saiu
    local tabela = getmetatable(TheNet).__index
    local original = tabela.IsServerPaused
    tabela.IsServerPaused = function(...)
        if debug.getinfo(2, "S").source:find("painel_servidor/servidor", 1, true) then viu = viu + 1 return true end
        return original(...)
    end
    em(7, function()
        local na_pausa, pausado = #saiu - antes, viu >= 2
        tabela.IsServerPaused = original
        em(9, function()
            local menor = 1
            for i = antes + na_pausa + 1, #saiu do menor = math.min(menor, saiu[i][5]) end
            print(string.format("PAUSA %s antes=%d na_pausa=%d depois=%d pausado=%s menor_ritmo=%.2f", (antes >= 2 and na_pausa == 0 and pausado and #saiu - antes >= 2 and menor > .93) and "ok" or "FALHA",
                antes, na_pausa, #saiu - antes - na_pausa, tostring(pausado), menor))
            SendModRPCToClient = mandar
            TheWorld:PushEvent("ms_playerleft", p) p:Remove()
        end)
    end)
end)
