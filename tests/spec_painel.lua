-- O mod inteiro contra os scripts reais do jogo (bancada do Workshop Weaver), com um servidor de mentira do outro lado.
-- python tests/game/run.py --mod <esta pasta> [--render <pasta>]
local MOD = "painel_servidor"
local H = assert(loadstring(HOST.read("../mods/otimizador-servidor/tests/apoio.lua"), "apoio.lua"))()
local achar, textos, mostra, passar, responder, ultimo, pagina, linha, aba = H.achar, H.textos, H.mostra, H.passar, H.responder, H.ultimo, H.pagina, H.linha, H.aba

-- a bancada não desenha quadros de verdade: nas imagens, o FPS é um número fixo
local gravar = shot
local function shot(nome)
    H.cliente.fps = 60
    H.cliente.icone:Medidor()
    if pagina() ~= nil then pagina():Numeros() end
    gravar(nome)
end

local net = getmetatable(TheNet).__index

T.test("fala com o servidor um segundo depois de entrar, e só mostra o ícone quando ele responde", function()
    H.entrar()
    T.eq(#H.pedidos, 0, "pedidos antes da hora")
    passar(1.2)
    T.eq(ultimo()[1], MOD, "nome") T.eq(ultimo()[2], 1, "número do pedido ola")
    T.eq(ultimo()[4], 1, "quer medidas") T.eq(ultimo()[5], 1, "juntar")
    T.ok(H.cliente.icone == nil, "o ícone apareceu sem resposta")
    responder()
    T.ok(H.cliente.icone ~= nil, "o ícone não apareceu")
    passar()
    T.eq(H.cliente.icone:GetPosition().x, -130, "lugar")
end)

T.test("sem resposta tenta de novo, e desiste", function()
    H.pedidos = {}
    H.entrar()
    for _ = 1, 60 do passar(1) end
    T.eq(#H.pedidos, 4, "tentativas")
    responder()
end)

T.test("medidor de uma linha, completo e desligado", function()
    T.eq(#textos(H.cliente.icone), 0, "texto antes de o ícone ter lugar")
    passar()
    H.cliente.medida(.078, 2.61, 19, 1, 1536, 3)
    T.eq(H.cliente.icone.figura, "leve.tex", "ponteiro")
    T.ok(mostra(H.cliente.icone, "8%") and mostra(H.cliente.icone, "38 ms"), table.concat(textos(H.cliente.icone), "|"))
    shot("1-medidor-linha")
    H.cliente.mudar("medidor", 2)
    H.cliente.medida(.62, 20.4, 48, 1, 1536, 6)
    T.eq(H.cliente.icone.figura, "puxado.tex", "ponteiro")
    T.ok(mostra(H.cliente.icone, "20,4") or mostra(H.cliente.icone, "20.4"), "ms por ciclo")
    shot("2-medidor-completo")
    H.pedidos = {}
    H.cliente.mudar("medidor", 0)
    T.eq(ultimo()[4], 0, "avisou que não quer mais medidas")
    T.eq(#textos(H.cliente.icone), 0, "texto com o medidor desligado")
    T.eq(H.cliente.icone.figura, "apagado.tex", "ponteiro sem medida")
    H.cliente.mudar("medidor", 1)
end)

T.test("o menu abre pelo ícone, com as seis abas do administrador", function()
    H.cliente.icone.botao.onclick()
    T.ok(pagina() ~= nil, "não abriu")
    T.eq(#pagina().abas.menu.items, 6, "abas")
    H.cliente.medida(.078, 2.61, 19, 1, 1536, 3)
    shot("3-para-mim")
end)

T.test("cada opção do jogador guarda no PC e avisa o servidor", function()
    H.pedidos = {}
    linha("Juntar").giro:Prev()
    T.eq(H.cliente.opcoes.juntar, false, "juntar") T.eq(ultimo()[5], 0, "o servidor soube")
    T.ok(ENGINE.storage[MOD]:find('"juntar":false', 1, true), "não gravou: " .. tostring(ENGINE.storage[MOD]))
    linha("Juntar").giro:Next()
    linha("Avisar").giro:Next()
    T.eq(H.cliente.opcoes.avisar, true, "avisar")
    linha("Tamanho").giro:Next()
    T.eq(H.cliente.opcoes.tamanho, 3, "tamanho")
    linha("Tamanho").giro:Prev()
    local antes = Profile:GetMovementPredictionEnabled() == true
    local giro = linha((STRINGS.UI.OPTIONS.MOVEMENTPREDICTION:gsub("%s*:%s*$", ""))).giro
    if antes then giro:Prev() else giro:Next() end
    T.eq(H.previsao, not antes, "compensação de atraso no personagem")
    T.eq(Profile:GetMovementPredictionEnabled() == true, not antes, "compensação de atraso no perfil")
end)

T.test("a dica muda com a linha apontada", function()
    linha("Medidor"):SetFocus()
    T.ok(mostra(pagina().dica, "ping"), pagina().dica:GetString())
    linha("Avisar"):SetFocus()
    T.ok(mostra(pagina().dica, "chat"), "descendo: " .. pagina().dica:GetString())
    linha("Medidor"):SetFocus()
    T.ok(mostra(pagina().dica, "ping"), "subindo: " .. pagina().dica:GetString())
    pagina().fechar:SetFocus()
    T.eq(pagina().dica:GetString(), pagina().nota, "sem linha apontada")
    linha("Medidor"):SetFocus()
    shot("4-dica")
end)

T.test("aba do servidor com os números", function()
    aba(5)
    H.cliente.medida(.078, 2.61, 19, 1, 1536, 3)
    T.ok(mostra(pagina(), "8%, leve") or mostra(pagina(), "8%, light"), table.concat(textos(pagina()), " | "))
    T.ok(mostra(pagina(), "1,5 GB") or mostra(pagina(), "1.5 GB"), "memória")
    shot("5-servidor")
    H.cliente.medida(.97, 34, 210, .71, 2100, 6)
    shot("6-servidor-pesado")
    H.cliente.m = nil
    responder({ info = { motor = "", paginas = false, medidor = false } })
    aba(5)
    T.ok(mostra(pagina(), "sem medidor") or mostra(pagina(), "no meter"), "sem medidor")
    shot("7-servidor-sem-medidor")
    responder()
end)

T.test("aba para todos: pede ao servidor, e o menu segue o que ele responde", function()
    aba(6)
    H.pedidos = {}
    shot("8-para-todos")
    linha("Juntar itens").giro:Prev()
    T.eq(#H.pedidos, 1, "pedidos") T.eq(ultimo()[2], 2, "número do pedido todos")
    T.eq(ultimo()[3], "juntar_itens", "opção") T.eq(ultimo()[4], 0, "valor")
    H.pedidos = {}
    responder() -- o servidor recusou: continua ligado
    T.eq(linha("Juntar itens").giro:GetSelectedData(), true, "voltou")
    T.eq(#H.pedidos, 0, "seguir o servidor não pode gerar outro pedido")
    achar(pagina().pagina, function(w) return w.text ~= nil and w.onclick ~= nil and w.text:GetString():find("Salvar", 1, true) end).onclick()
    T.eq(ultimo()[2], 3, "número do pedido salvar")
end)

T.test("quem não é administrador não vê a aba, nem se perder o cargo com o menu aberto", function()
    responder({ admin = false })
    T.eq(#pagina().abas.menu.items, 5, "abas")
    T.eq(pagina().atual, "mim", "página")
    responder({ admin = false, opcoes = { juntar_itens = false, leve = true, salvar_sem_travar = true } })
    local l = linha("Juntar")
    T.eq(l.giro.enabled, false, "junção desligada para todos")
    T.ok(mostra(l.giro, "Desligado"), "mostra " .. table.concat(textos(l.giro), "|"))
    local pedidos = #H.pedidos
    l.giro:Prev() l.giro:Next()
    T.eq(#H.pedidos, pedidos, "mexeu com a opção travada")
    T.eq(H.cliente.opcoes.juntar, true, "perdeu a escolha do jogador")
    l:SetFocus()
    T.ok(mostra(pagina().dica, "Desligado para todos"), pagina().dica:GetString())
    shot("9-sem-admin")
    -- json não guarda nil: "salvar sem travar" some quando a parte nativa não foi carregada
    responder({ admin = true, opcoes = { juntar_itens = false, leve = false } })
    aba(6)
    T.eq(pagina().salvar_sem_travar, nil, "opção que o servidor não carregou")
    shot("12-sem-nativo")
    aba(1)
    responder()
    T.eq(linha("Juntar").giro.enabled, true, "voltou")
    T.ok(mostra(linha("Juntar").giro, "Sim"), "a escolha voltou")
    pagina():Fechar()
    T.ok(pagina() == nil, "não fechou")
end)

-- só o que o mod faz sozinho, num servidor deste sistema
local function so_o_mod(sistema, admin)
    responder({ admin = admin, info = { sistema = sistema, motor = "", paginas = false, medidor = true, memoria = false }, opcoes = { leve = true, juntar_itens = false } })
end
local function conferir_nomes(tem, falta)
    for _, nome in ipairs(tem) do T.ok(H.mostra(H.pagina(), H.cliente.textos[nome]), "faltou " .. nome) end
    for _, nome in ipairs(falta) do T.ok(not H.mostra(H.pagina(), H.cliente.textos[nome]), "mostrou " .. nome) end
end

T.test("quem administra vê o que falta no sistema dele, e o botão abre o guia só depois de avisar", function()
    H.cliente.abrir()
    so_o_mod("windows", true)
    H.cliente.medida(.21, 7.1, 41, 1, 0, 2)
    H.aba(5)
    T.ok(H.mostra(H.pagina(), "21%") and H.mostra(H.pagina(), "7,1 de 33 ms"), "medidas")
    conferir_nomes({ "motor", "inativo", "como_ativar", "leve", "juntar_todos" }, { "paginas", "salvar", "memoria", "rede" })
    shot("13-falta-windows")
    H.pagina().ativar.onclick()
    H.passar()
    local aviso = TheFrontEnd:GetActiveScreen()
    T.ok(aviso ~= H.pagina() and H.mostra(aviso, "Klei"), "a janela não avisou")
    T.eq(H.site, nil, "abriu o navegador sem perguntar")
    shot("13b-aviso")
    aviso.buttons[2].cb()
    T.eq(H.site, nil, "abriu o navegador no Agora não")
    H.pagina().ativar.onclick()
    TheFrontEnd:GetActiveScreen().buttons[1].cb()
    T.eq(H.site, "https://github.com/C0ffiz/dst-server-turbo/blob/main/docs/install/" .. H.cliente.textos.idioma .. ".md#windows", "endereço")
    T.eq(TheFrontEnd:GetActiveScreen(), H.pagina(), "voltou ao menu")
    so_o_mod("linux", true)
    H.aba(5)
    conferir_nomes({ "motor", "paginas", "salvar", "inativo", "como_ativar" }, { "memoria", "rede" })
    local n = 0
    for _, t in ipairs(H.textos(H.pagina())) do if t == H.cliente.textos.inativo then n = n + 1 end end
    T.eq(n, 3, "as três que faltam aparecem inativas")
    shot("13c-falta-linux")
end)

T.test("motor ligado no Windows, e quem não administra, ou servidor que não disse o sistema: nada falta", function()
    responder({ admin = true, info = { sistema = "windows", motor = "1.2.13", medidor = true }, opcoes = { leve = true, juntar_itens = false } })
    H.aba(5)
    conferir_nomes({ "motor" }, { "inativo", "como_ativar", "paginas", "salvar" })
    so_o_mod("linux", false)
    H.aba(5)
    conferir_nomes({ "leve" }, { "motor", "inativo", "como_ativar", "paginas", "salvar", "memoria", "rede" })
    so_o_mod(nil, true)
    H.aba(5)
    conferir_nomes({ "leve" }, { "motor", "inativo", "como_ativar", "paginas", "salvar" })
    so_o_mod("windows", true)
    H.aba(6)
    T.ok(H.pagina().leve ~= nil and H.pagina().salvar_sem_travar == nil, "Para todos")
    shot("14-sem-programa-todos")
    pagina().fechar.onclick()
    responder()
end)

T.test("o recado sobre o guia: uma vez na vida, e só para quem administra um servidor em que falta algo", function()
    local function entrar(sistema, admin, motor)
        H.chat = {}
        H.entrar()
        H.passar(1.2)
        responder({ admin = admin, info = { sistema = sistema, motor = motor or "", medidor = true }, opcoes = { leve = true } })
        H.passar()
        local n = 0
        for _, l in ipairs(H.chat) do if l:find(H.cliente.textos.como_ativar, 1, true) then n = n + 1 end end
        return n
    end
    H.cliente.opcoes.viu_guia = false
    T.eq(entrar("windows", false), 0, "jogador comum")
    T.eq(entrar("windows", true, "1.2.13"), 0, "nada falta")
    T.eq(entrar("windows", true), 1, "administrador")
    T.eq(entrar("windows", true), 0, "de novo")
    T.eq(entrar("linux", true), 0, "em outro servidor")
end)

T.test("arrastar muda de lugar, guarda e não abre o menu", function()
    responder()
    local i = H.cliente.icone
    local p = i:GetWorldPosition()
    H.mouse.x, H.mouse.y, H.mouse.down = p.x, p.y, true
    i.botao.ondown()
    H.mouse.x, H.mouse.y = 200, 600
    passar()
    H.mouse.down = false
    passar()
    i.botao.onclick()
    T.ok(pagina() == nil, "abriu o menu no fim do arrasto")
    local q = i:GetWorldPosition()
    T.ok(math.abs(q.x - 200) < 3 and math.abs(q.y - 600) < 3, "foi para " .. q.x .. "," .. q.y)
    T.ok(ENGINE.storage[MOD]:find('"x":', 1, true), "não guardou o lugar")
    H.cliente.medida(.078, 2.61, 19, 1, 1536, 3)
    shot("10-arrastado")
    H.mouse.x, H.mouse.y, H.mouse.down = 200, 600, true
    i.botao.ondown()
    H.mouse.x, H.mouse.y = -500, 5000
    passar()
    H.mouse.down = false
    passar()
    q = i:GetWorldPosition()
    T.ok(q.x > 0 and q.y < 720, "saiu da tela")
    H.cliente.opcoes.x, H.cliente.opcoes.y = nil, nil
end)

T.test("desvia do botão de outro mod", function()
    H.jogar(true)
    local p = H.cliente.icone:GetPosition()
    T.ok(not (p.x == -130 and p.y == 88), "ficou em cima do vizinho")
    H.cliente.medida(.078, 2.61, 19, 1, 1536, 3)
    shot("11-vizinho")
end)

T.test("desvia também de um botão feito só com figura", function()
    H.jogar("figura")
    local p = H.cliente.icone:GetPosition()
    T.eq(p.x .. "," .. p.y, "-60,140", "lugar")
    H.cliente.medida(.078, 2.61, 19, 1, 1536, 3)
    shot("13-vizinho-figura")
end)

T.test("aviso de servidor pesado: três medidas seguidas, uma vez, só para quem pediu", function()
    H.chat = {}
    H.cliente.opcoes.avisar = false
    for _ = 1, 5 do H.cliente.medida(.97, 34, 60, .95, 2100, 6) end
    T.eq(#H.chat, 0, "avisou quem não pediu")
    H.cliente.opcoes.avisar = true
    H.cliente.medida(.1, 3, 20, 1, 2100, 6)
    H.cliente.medida(.97, 34, 60, .95, 2100, 6)
    H.cliente.medida(.97, 34, 60, .95, 2100, 6)
    T.eq(#H.chat, 0, "avisou cedo")
    for _ = 1, 5 do H.cliente.medida(.97, 34, 60, .95, 2100, 6) end
    T.eq(#H.chat, 1, "avisos")
    T.ok(H.chat[1]:find("97%%"), H.chat[1])
end)

T.test("resposta estragada não derruba nada", function()
    H.cliente.estado("isto não é json")
    H.cliente.estado("[]")
    H.cliente.medida("x", nil)
    H.cliente.medida(.1, 3, 20, 1, 1536)
    responder()
end)

T.test("o direcional do controle passa por abas, linhas e fechar, nos dois sentidos", function()
    H.jogar()
    H.cliente.abrir()
    pagina():SetDefaultFocus()
    local vistos = {}
    local function onde()
        for i, l in ipairs(pagina().linhas) do if l.focus then return "linha" .. i end end
        return pagina().abas.focus and "abas" or pagina().fechar.focus and "fechar" or "nada"
    end
    vistos[1] = onde()
    for _ = 1, 5 do pagina():OnFocusMove(MOVE_DOWN, true) vistos[#vistos + 1] = onde() end
    T.eq(table.concat(vistos, " "), "linha1 linha2 linha3 linha4 linha5 fechar", "descendo")
    for _ = 1, 6 do pagina():OnFocusMove(MOVE_UP, true) end
    T.eq(onde(), "abas", "subindo")
    pagina():OnFocusMove(MOVE_RIGHT, true)
    T.ok(pagina().abas.menu.items[2].focus, "aba ao lado")
    pagina():OnControl(CONTROL_CANCEL, false)
    T.ok(pagina() == nil, "voltar fecha")
end)

T.test("HUD destruído com medida a caminho, e saída do mundo com o menu aberto", function()
    H.cliente.abrir()
    local jogador = ThePlayer
    H.cliente.icone:Kill()
    H.cliente.medida(.1, 3, 20, 1, 1536, 1)
    H.pedidos = {}
    ThePlayer = nil
    pagina():Fechar()
    T.eq(#H.pedidos, 0, "falou com o servidor depois de sair")
    ThePlayer = jogador
end)

T.test("neste PC, o mod e o motor são duas peças: cada uma com a sua linha e o seu botão; o dono pode calar", function()
    H.site = nil
    H.jogar()
    H.responder({ admin = false, info = { sistema = "windows", motor = "1.3.0", medidor = true, cliente = true } })
    H.cliente.abrir()
    H.aba(5)
    T.ok(H.mostra(H.pagina(), "Mod de cliente") and H.mostra(H.pagina(), "Inativo"), "não conta")
    T.ok(H.mostra(H.pagina(), "Abrir o mod na Oficina") and H.mostra(H.pagina(), "Baixar o motor no GitHub"), "faltam os dois botões")
    shot("19-duas-pecas")
    H.pagina().ativar_mod.onclick()
    T.ok(H.site:find("steamcommunity.com/sharedfiles/filedetails/?id=3867550758", 1, true), "Oficina: " .. tostring(H.site))
    H.site = nil
    H.pagina().ativar_motor.onclick()
    H.passar()
    T.ok(H.mostra(TheFrontEnd:GetActiveScreen(), "sem garantia") and H.site == nil, "o motor é de terceiros: avisa antes")
    TheFrontEnd:GetActiveScreen().buttons[1].cb()
    T.ok(H.site:find("dst-client-turbo#accelerated-engine", 1, true), "GitHub: " .. tostring(H.site))
    -- só o motor instalado: o caso de quem rodou o comando e esqueceu o mod
    rawset(_G, "starvejit", { version = "1.3.0", conflict_dlls = "" })
    H.aba(1) H.aba(5)
    T.ok(H.pagina().ativar_mod ~= nil and H.pagina().ativar_motor == nil, "só falta o mod")
    rawset(_G, "starvejit", { version = "1.3.0", conflict_dlls = "dinput8.dll" })
    H.aba(1) H.aba(5)
    T.ok(H.mostra(H.pagina(), "Só os scripts") and H.mostra(H.pagina(), "dinput8.dll"), "meio motor neste PC, e por quê")
    -- só o mod
    rawset(_G, "starvejit", nil)
    rawset(_G, "CLIENT_TURBO", {})
    H.aba(1) H.aba(5)
    T.ok(H.pagina().ativar_mod == nil and H.pagina().ativar_motor ~= nil, "só falta o motor")
    -- fora do Windows o motor do jogo não existe
    local plataforma = PLATFORM
    PLATFORM = "LINUX_STEAM"
    H.aba(1) H.aba(5)
    T.ok(H.pagina().ativar_motor == nil, "ofereceu o que não existe")
    PLATFORM = plataforma
    rawset(_G, "CLIENT_TURBO", nil)
    H.responder({ admin = false, info = { sistema = "windows", motor = "1.3.0", medidor = true, cliente = false } })
    H.aba(1) H.aba(5)
    T.ok(not H.mostra(H.pagina(), "Mod de cliente") and H.pagina().ativar_mod == nil and H.pagina().ativar_motor == nil, "o dono pediu para não contar")
    H.pagina():Fechar()
    H.passar()
end)

T.test("motor pela metade e salvar aos poucos aparecem como são", function()
    H.responder({ info = { sistema = "windows", motor = "1.3.0", metade = "dinput8.dll", medidor = true, aos_poucos = true, rede = 15 } })
    H.cliente.abrir()
    H.aba(5)
    T.ok(H.mostra(H.pagina(), "Só os scripts") and H.mostra(H.pagina(), "Aos poucos"), table.concat(H.textos(H.pagina()), " | "))
    T.ok(H.mostra(H.pagina(), "dinput8.dll"), "não diz por quê")
    H.pagina():Fechar()
    H.passar()
end)

T.test("nada do que foi feito até aqui deu erro escondido", H.sem_erros)

T.test("um erro nosso não fecha o jogo: vira uma linha no registro, e o resto continua", function()
    H.jogar()
    local i = H.cliente.icone
    local ping = net.GetAveragePing
    net.GetAveragePing = function() error("quebrou de propósito") end
    for _ = 1, 5 do passar(1) end
    H.cliente.medida(.1, 3, 20, 1, 1536, 1)
    H.cliente.abrir()
    aba(5)
    net.GetAveragePing = ping
    T.ok(T.logged("[Painel] ERRO em cliente.ping"), "não anotou")
    local n = 0
    for _, l in ipairs(T.log) do if l:find("ERRO em cliente.ping", 1, true) then n = n + 1 end end
    T.eq(n, 1, "vezes no registro")
    H.cliente.medida(.1, 3, 20, 1, 1536, 1)
    T.ok(mostra(pagina(), "38 ms"), "não voltou a funcionar")
    pagina():Fechar()
    T.ok(pagina() == nil and i.inst:IsValid(), "não fechou")
end)

T.test("o comando do chat abre o menu", function()
    H.jogar()
    local UserCommands = require("usercommands")
    local c = UserCommands.GetCommandFromName("painel")
    T.ok(c ~= nil and c.localfn ~= nil, "sem o comando")
    T.ok(UserCommands.GetCommandFromName("panel") ~= nil, "sem o apelido em inglês")
    c.localfn({}, ThePlayer)
    T.ok(pagina() ~= nil, "não abriu")
    pagina():Fechar()
end)
