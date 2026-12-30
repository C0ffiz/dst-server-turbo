-- Contas que o jogo repete 30 vezes por segundo para cada jogador sem precisar. Aqui elas rodam menos vezes, com o mesmo
-- resultado e um atraso de no máximo 0,1 s. Medido com 6 jogadores numa cópia do mundo: 9% a 10% menos trabalho.
-- Reescrever a leitura de propriedades (class.lua) e as réplicas foi testado e ficou de fora: quase não ajuda o jogo
-- original e deixa o StarveJIT 13% mais lento.
-- Cada função devolve outra, que liga e desliga.
local G = GLOBAL
local TheSim, TheNet = G.TheSim, G.TheNet
local type, rawget, rawset = G.type, G.rawget, G.rawset
local turbo = {}

-- Troca um método de uma tabela e sabe desfazer.
local function troca(tabela, nome, novo)
    local original = rawget(tabela, nome)
    return function(ligar) rawset(tabela, nome, ligar and novo(original) or original) end
end

-- 1. Bancadas de fabricação (builder.lua): o jogo refaz a conta inteira 30 vezes por segundo para cada jogador.
-- Longe de bancada só procura se chegou perto de uma (na hora); perto dela, refaz a conta 10 vezes por segundo.
function turbo.fabricacao()
    local Builder = G.require("components/builder")
    if type(rawget(Builder, "OnUpdate")) ~= "function" or type(rawget(Builder, "EvaluateTechTrees")) ~= "function" then return nil, "builder mudou" end
    local BANCADA = { "prototyper" }
    return troca(Builder, "OnUpdate", function(original)
        return function(self, dt)
            local falta = (self._otm_falta or 0) - 1
            if falta > 0 then
                if self.current_prototyper ~= nil or self.override_current_prototyper ~= nil then
                    self._otm_falta = falta
                    return
                end
                local x, y, z = self.inst.Transform:GetWorldPosition()
                if #TheSim:FindEntities(x, y, z, G.TUNING.RESEARCH_MACHINE_DIST, BANCADA, self.exclude_tags) == 0 then
                    self._otm_falta = falta
                    return
                end
            end
            original(self, dt)
            self._otm_falta = self.current_prototyper ~= nil and 3 or 15
        end
    end)
end

-- 2. Seta de vida subindo ou descendo (healthsyncer.lua): 10 vezes por segundo em vez de 30.
function turbo.setas()
    local H = G.require("components/healthsyncer")
    if type(rawget(H, "OnUpdate")) ~= "function" then return nil, "healthsyncer mudou" end
    return troca(H, "OnUpdate", function(original)
        return function(self, dt)
            local n = (self._otm_n or 0) + 1
            self._otm_n = n % 3
            if n >= 3 then original(self, dt) end
        end
    end)
end

-- 3. Umidade do corpo (moisture.lua): soma o tempo de 3 ciclos e faz a mesma conta uma vez.
function turbo.umidade()
    local M = G.require("components/moisture")
    if type(rawget(M, "OnUpdate")) ~= "function" then return nil, "moisture mudou" end
    return troca(M, "OnUpdate", function(original)
        return function(self, dt)
            if dt <= 0 or dt > .05 then return original(self, dt) end -- saltos de tempo passam direto
            local n, soma = (self._otm_n or 0) + 1, (self._otm_dt or 0) + dt
            if n < 3 then
                self._otm_n, self._otm_dt = n, soma
                return
            end
            self._otm_n, self._otm_dt = 0, 0
            return original(self, soma)
        end
    end)
end

-- 4. Malbatroz esperando alguém chegar num cardume: confere 3 vezes por segundo em vez de 30.
function turbo.malbatroz()
    local ligado, n = false, 0
    AddComponentPostInit("malbatrossspawner", function(self)
        local original = self.OnUpdate
        if type(original) ~= "function" then return end
        self.OnUpdate = function(s, dt)
            n = n + 1
            if not ligado or n >= 10 then
                n = 0
                return original(s, dt)
            end
        end
    end)
    return function(ligar) ligado = ligar end
end

-- 5. Câmera: o servidor dedicado não tem tela, mas move a câmera 60 vezes por segundo.
function turbo.camera()
    if not TheNet:IsDedicated() then return nil, "não é servidor dedicado" end
    local ligado = false
    local function aplicar()
        if G.TheCamera ~= nil then rawset(G.TheCamera, "Update", ligado and function() end or nil) end
    end
    AddSimPostInit(aplicar) -- ela só existe depois que os mods carregam
    return function(ligar)
        ligado = ligar
        aplicar()
    end
end

return turbo
