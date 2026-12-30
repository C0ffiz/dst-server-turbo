-- O jogo fecha a partida do jogador por qualquer erro numa tela. Aqui, um erro nosso vira uma linha no registro, uma vez só,
-- e a partida segue: na pior das hipóteses o ícone ou o menu deixam de responder.
local avisados = {}

local function anotar(nome, erro)
    if not avisados[nome] then
        avisados[nome] = true
        print("[Painel] ERRO em " .. nome .. ": " .. tostring(erro))
    end
end

local function seguro(nome, fn)
    local function fim(ok, ...)
        if ok then return ... end
        anotar(nome, (...))
    end
    return function(...) return fim(pcall(fn, ...)) end
end

-- Protege todas as funções de uma tabela. Numa classe, base é a classe do jogo: o que veio dela fica como está.
return function(nome, tabela, base)
    for k, fn in pairs(tabela) do
        if type(fn) == "function" and k ~= "_ctor" and k ~= "is_a" and (base == nil or fn ~= base[k]) then
            tabela[k] = seguro(nome .. "." .. tostring(k), fn)
        end
    end
    return tabela
end
