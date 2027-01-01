-- Nenhum texto pode passar do espaço dele, em nenhum idioma. Roda uma vez por idioma do jogo.
local H = assert(loadstring(HOST.read("../mods/otimizador-servidor/tests/apoio.lua"), "apoio.lua"))()

local function conferir(raiz, onde)
    if raiz.shown == false then return end
    local r = ENGINE.rec_of(raiz)
    if r ~= nil and r.kind == "text" and r.rw ~= nil and r.text ~= "" then
        local w = 0
        for l in (r.text .. "\n"):gmatch("([^\n]*)\n") do w = math.max(w, HOST.text_width(tostring(r.font), r.tsize, l)) end
        if r.wrap then
            T.ok(math.ceil(w / r.rw) * r.tsize <= r.rh + 2, onde .. ": não cabe em " .. r.rh .. ": " .. r.text)
        else
            T.ok(w <= r.rw + 1, onde .. ": passa " .. math.floor(w - r.rw) .. ": " .. r.text)
        end
    end
    for _, c in pairs(raiz.children or {}) do conferir(c, onde) end
end

T.test("tudo cabe, com os números no maior tamanho", function()
    H.jogar()
    H.cliente.mudar("medidor", 2)
    H.cliente.mudar("tamanho", 3)
    H.cliente.fps = 144
    H.cliente.medida(1, 1234.5, 12345, .05, 15360, 64)
    conferir(H.cliente.icone, "medidor")
    H.cliente.abrir()
    H.cliente.medida(1, 134.5, 1234, .05, 15360, 64)
    for i = 1, 6 do
        H.aba(i)
        conferir(H.pagina(), "aba " .. i)
        for _, l in ipairs(H.pagina().linhas) do
            l:SetFocus()
            conferir(H.pagina(), "aba " .. i .. ", dica")
        end
        shot("idioma-" .. (LOC.GetLocaleCode() or "en") .. "-" .. i)
    end
    -- com tudo faltando, como num servidor Linux só com o mod
    H.responder({ info = { sistema = "linux", motor = "", medidor = true }, opcoes = { leve = true, juntar_itens = false } })
    H.aba(5)
    conferir(H.pagina(), "o que falta")
    H.pagina().ativar:SetFocus()
    conferir(H.pagina(), "o que falta, dica")
    shot("idioma-" .. (LOC.GetLocaleCode() or "en") .. "-falta")
    H.pagina().ativar.onclick()
    H.passar()
    conferir(TheFrontEnd:GetActiveScreen(), "aviso")
    shot("idioma-" .. (LOC.GetLocaleCode() or "en") .. "-aviso")
    TheFrontEnd:GetActiveScreen().buttons[2].cb()
    -- no Windows, com meio motor, salvando aos poucos, e sem o mod de cliente
    H.responder({ info = { sistema = "windows", motor = "1.3.0", metade = "dinput8.dll, version.dll", medidor = true, rede = 60, aos_poucos = true, cliente = true } })
    H.aba(5)
    conferir(H.pagina(), "Windows")
    H.pagina().ativar_mod:SetFocus()
    conferir(H.pagina(), "mod de cliente, dica")
    H.pagina().ativar_motor:SetFocus()
    conferir(H.pagina(), "motor neste PC, dica")
    shot("idioma-" .. (LOC.GetLocaleCode() or "en") .. "-windows")
    H.pagina().ativar_motor.onclick()
    H.passar()
    conferir(TheFrontEnd:GetActiveScreen(), "motor neste PC, aviso")
    shot("idioma-" .. (LOC.GetLocaleCode() or "en") .. "-cliente")
    TheFrontEnd:GetActiveScreen().buttons[2].cb()
    H.responder()
    for i, aba in ipairs(H.pagina().abas.menu.items) do
        local r = ENGINE.rec_of(aba.text)
        T.ok(HOST.text_width(tostring(r.font), r.tsize, r.text) <= 158, "aba " .. i .. " larga demais: " .. r.text)
    end
    H.aba(5)
    H.pagina().fechar:SetFocus()
    -- na página do servidor, nome e valor dividem a mesma linha
    local por_y = {}
    for w in pairs(H.pagina().pagina.children) do
        local r = ENGINE.rec_of(w)
        if r.kind == "text" and r.text ~= "" and not r.wrap then
            local k = (r.x < -160 and "e" or r.x > 160 and "d" or "m") .. math.floor(r.y + .5)
            por_y[k] = (por_y[k] or 0) + HOST.text_width(tostring(r.font), r.tsize, r.text)
        end
    end
    for k, w in pairs(por_y) do T.ok(w <= 288 - 6, "linha " .. k .. " tem " .. math.floor(w)) end
end)

-- as imagens da página da Oficina
T.test("vitrine", function()
    H.cliente.mudar("tamanho", 2)
    H.cliente.medida(.08, 2.6, 19, 1, 1536, 3)
    for i = 1, 6 do
        H.aba(i)
        H.cliente.fps = 60
        H.pagina():Numeros()
        shot("vitrine-" .. (LOC.GetLocaleCode() or "en") .. "-" .. i)
    end
end)

T.test("nenhum erro escondido", H.sem_erros)

T.test("cada idioma tem os mesmos textos do inglês, sem sobra nem falta", function()
    local en = require("painel_servidor/textos/en")
    for _, c in ipairs({ "pt", "es", "fr", "de", "it", "pl", "ru", "ko", "zh", "zht" }) do
        local t = require("painel_servidor/textos/" .. c)
        for k in pairs(en) do T.ok(t[k] ~= nil, c .. " sem " .. k) end
        for k in pairs(t) do T.ok(en[k] ~= nil, c .. " com " .. k .. " a mais") end
    end
end)
