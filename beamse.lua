-- ============================================================
-- BeamSe Panel | Blox Fruits + Rivals + Jailbird + RHD + Blox Strike + VBL
-- Gradientes: Preto -> Cinza -> Branco (esquerda para direita)
-- Fundo: gradiente animado Preto -> Cinza -> Branco
-- ============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local destino = player:WaitForChild("PlayerGui")

-- ============================================================
-- HTTP GET COM FALLBACK
-- ============================================================
local function httpGet(url)
    local ok, res = pcall(function()
        return game:HttpGet(url, true)
    end)
    if ok and res and #res > 0 then
        return res
    end

    local req = (getgenv and getgenv().request) or (syn and syn.request) or (http and http.request)
    if req then
        local ok2, res2 = pcall(function()
            return req({ Url = url, Method = "GET" })
        end)
        if ok2 and res2 and res2.Body and #res2.Body > 0 then
            return res2.Body
        end
    end

    return nil
end

-- ============================================================
-- JOGOS
-- ============================================================
local JOGOS = {
    {
        nome = "Blox Fruits",
        tag = "RPG",
        desc = "QuantumOnyx — auto farm, ESP e quests para Blox Fruits.",
        img = "rbxassetid://96197832580844",
        url = "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/QuantumOnyx.lua"
    },
    {
        nome = "Rivals",
        tag = "PVP",
        desc = "ESP, aimbot, triggerbot e auto-shot para Rivals.",
        img = "rbxassetid://96197832580844",
        url = "https://scriptblox.com/raw/RIVALS-Aimbot-Triggerbot-and-ESP-or-School-Hub-KEYLESS-245144"
    },
    {
        nome = "Jailbird",
        tag = "PVP",
        desc = "ESP, Skins e Misc com salvamento por conta para Jailbird.",
        img = "rbxassetid://96197832580844",
        inline = true,
        code = [==[
-- ============================================================
-- BeamSe Jailbird | ESP + Skins + Misc + Salvamento por conta
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

if getgenv().__BeamseConns then
    for _, c in ipairs(getgenv().__BeamseConns) do
        pcall(function() c:Disconnect() end)
    end
end
getgenv().__BeamseConns = {}
local function track(c)
    getgenv().__BeamseConns[#getgenv().__BeamseConns + 1] = c
    return c
end
if getgenv().__BeamseGui then
    pcall(function() getgenv().__BeamseGui:Destroy() end)
end
task.wait(0.2)

-- ==================== CONFIG ====================
local Cfg = {
    espEsqueleto = false,
    espBox = false,
    espHealth = false,
    espDistancia = false,
    espFiltroTime = true,
    corEsp = Color3.fromRGB(185, 185, 185),

    mostrarCrosshair = true,
    formatoCrosshair = "ponto",
    corCrosshair = Color3.fromRGB(255, 255, 255),
    tamanhoCrosshair = 5,

    panelKeyName = "RightControl",

    skinWeapon = "Default",
    skinKnife = "Default",
    skinPistol = "Default",
}

local Estado = {
    objetosEsp = {},
    gui = nil,
    overlay = nil,
    painel = nil,
    botaoMin = nil,
    painelAberto = true,
    capturando = false,
    capturaBtn = nil,
    refreshUI = nil,
}

-- ==================== UTIL ====================
local function cam()
    return Workspace.CurrentCamera
end

local function centroTela()
    local vp = cam().ViewportSize
    return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end

local function projetar(posicaoMundo)
    local vpPos, onScreen = cam():WorldToViewportPoint(posicaoMundo)
    if not onScreen then return nil, false end
    return Vector2.new(vpPos.X, vpPos.Y), true
end

local function ehAliado(plr)
    if plr == LocalPlayer then return true end
    local lt, pt = LocalPlayer.Team, plr.Team
    if lt and pt then
        if lt ~= pt then return false end
        if LocalPlayer.Neutral == false and plr.Neutral == false then return true end
        if lt.Name == "Neutral" then return false end
        local seen = {}
        for _, q in ipairs(Players:GetPlayers()) do
            if q.Team then seen[q.Team] = true end
        end
        local cnt = 0
        for _ in pairs(seen) do cnt += 1 end
        if cnt >= 2 then return true end
        return false
    end
    local white = BrickColor.new("White")
    if LocalPlayer.TeamColor and plr.TeamColor and LocalPlayer.TeamColor ~= white and LocalPlayer.TeamColor == plr.TeamColor then
        return true
    end
    return false
end

local function ehInimigo(plr)
    if not plr or plr == LocalPlayer then return false end
    if Cfg.espFiltroTime and ehAliado(plr) then return false end
    return true
end

local function obterPersonagem(plr)
    local c = plr.Character
    if not c or not c.Parent then return nil end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return nil end
    return c, hum
end

-- ==================== SAVE POR CONTA ====================
local CFG_DIR = "Beamse_" .. tostring(LocalPlayer.UserId)
local SESSION_FILE = CFG_DIR .. "/session.json"
local PERSIST = {
    "espEsqueleto", "espBox", "espHealth", "espDistancia", "espFiltroTime",
    "mostrarCrosshair", "formatoCrosshair", "tamanhoCrosshair", "panelKeyName",
    "skinWeapon", "skinKnife", "skinPistol",
}

local function cfgReady()
    return writefile and readfile and isfile and isfolder and makefolder and true or false
end

local function saveSession()
    if not cfgReady() then return end
    pcall(function()
        if not isfolder(CFG_DIR) then makefolder(CFG_DIR) end
        local data = {}
        for _, k in ipairs(PERSIST) do
            data[k] = Cfg[k]
        end
        writefile(SESSION_FILE, HttpService:JSONEncode(data))
    end)
end

local function loadSession()
    if not (cfgReady() and isfile(SESSION_FILE)) then return end
    local okR, data = pcall(function()
        return HttpService:JSONDecode(readfile(SESSION_FILE))
    end)
    if not okR or typeof(data) ~= "table" then return end
    for _, k in ipairs(PERSIST) do
        if data[k] ~= nil then Cfg[k] = data[k] end
    end
end

-- ==================== ESP ====================
local OSSOS_R15 = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"UpperTorso", "RightUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"}, {"RightUpperArm", "RightLowerArm"},
    {"LeftLowerArm", "LeftHand"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LowerTorso", "RightUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"}, {"RightUpperLeg", "RightLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"}, {"RightLowerLeg", "RightFoot"},
}
local OSSOS_R6 = {
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
    {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local function limparEsp()
    for _, obj in pairs(Estado.objetosEsp) do
        if obj.caixa then obj.caixa:Destroy() end
        if obj.hpFundo then obj.hpFundo:Destroy() end
        if obj.distLabel then obj.distLabel:Destroy() end
        for _, l in ipairs(obj.ossos) do
            if l then l:Destroy() end
        end
    end
    Estado.objetosEsp = {}
end

local function criarEspPara(plr, char)
    if Estado.objetosEsp[plr] then return Estado.objetosEsp[plr] end
    local obj = { ossos = {}, caixa = nil, hpFundo = nil, hpPreench = nil, distLabel = nil }
    local cx = Instance.new("Frame")
    cx.AnchorPoint = Vector2.new(0.5, 0.5)
    cx.BackgroundTransparency = 1
    cx.BorderSizePixel = 0
    cx.Visible = false
    cx.Parent = Estado.overlay
    local st = Instance.new("UIStroke", cx)
    st.Color = Color3.fromRGB(185, 185, 185)
    st.Transparency = 0.15
    st.Thickness = 1
    obj.caixa = cx
    obj.stroke = st

    local dist = Instance.new("TextLabel")
    dist.AnchorPoint = Vector2.new(0.5, 0)
    dist.BackgroundTransparency = 1
    dist.BorderSizePixel = 0
    dist.TextColor3 = Color3.fromRGB(255, 255, 255)
    dist.Font = Enum.Font.GothamBold
    dist.TextSize = 11
    dist.Text = "0 studs"
    dist.Size = UDim2.fromOffset(90, 16)
    dist.Visible = false
    dist.Parent = Estado.overlay
    obj.distLabel = dist

    local hpFundo = Instance.new("Frame")
    hpFundo.AnchorPoint = Vector2.new(0.5, 0.5)
    hpFundo.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    hpFundo.BackgroundTransparency = 0.45
    hpFundo.BorderSizePixel = 0
    hpFundo.Visible = false
    hpFundo.Parent = Estado.overlay
    local hpFill = Instance.new("Frame")
    hpFill.AnchorPoint = Vector2.new(0.5, 1)
    hpFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hpFill.BorderSizePixel = 0
    hpFill.Size = UDim2.new(1, 0, 1, 0)
    hpFill.Position = UDim2.new(0.5, 0, 1, 0)
    hpFill.Parent = hpFundo
    obj.hpFundo = hpFundo
    obj.hpPreench = hpFill

    for i = 1, #OSSOS_R15 do
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.BackgroundColor3 = Color3.fromRGB(185, 185, 185)
        f.BackgroundTransparency = 0.2
        f.BorderSizePixel = 0
        f.Visible = false
        f.Parent = Estado.overlay
        obj.ossos[i] = f
    end

    Estado.objetosEsp[plr] = obj
    return obj
end

local function juntasDoCorpo(char)
    for _, par in ipairs(OSSOS_R15) do
        local a = char:FindFirstChild(par[1])
        local b = char:FindFirstChild(par[2])
        if a and b and a:IsA("BasePart") and b:IsA("BasePart") then return OSSOS_R15 end
    end
    for _, par in ipairs(OSSOS_R6) do
        local a = char:FindFirstChild(par[1])
        local b = char:FindFirstChild(par[2])
        if a and b and a:IsA("BasePart") and b:IsA("BasePart") then return OSSOS_R6 end
    end
    return {}
end

local function caixaDoCorpo(char)
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local achou = false
    for _, parte in ipairs(char:GetChildren()) do
        if parte:IsA("BasePart") then
            local cf = parte.CFrame
            local sz = parte.Size
            for ix = -1, 1, 2 do
                for iy = -1, 1, 2 do
                    for iz = -1, 1, 2 do
                        local canto = cf * Vector3.new(ix * sz.X / 2, iy * sz.Y / 2, iz * sz.Z / 2)
                        local tela, on = projetar(canto)
                        if on and tela then
                            achou = true
                            if tela.X < minX then minX = tela.X end
                            if tela.X > maxX then maxX = tela.X end
                            if tela.Y < minY then minY = tela.Y end
                            if tela.Y > maxY then maxY = tela.Y end
                        end
                    end
                end
            end
        end
    end
    if not achou or maxX <= minX or maxY <= minY then return nil end
    return Vector2.new(minX, minY), Vector2.new(maxX - minX, maxY - minY)
end

local function esconderObj(obj)
    if obj.caixa then obj.caixa.Visible = false end
    if obj.hpFundo then obj.hpFundo.Visible = false end
    if obj.distLabel then obj.distLabel.Visible = false end
    for _, l in ipairs(obj.ossos) do
        if l then l.Visible = false end
    end
end

local paramsVis = RaycastParams.new()
paramsVis.FilterType = Enum.RaycastFilterType.Exclude
local function estaVisivel(char)
    local minhaChar = LocalPlayer.Character
    local minhaCabeca = minhaChar and minhaChar:FindFirstChild("Head")
    local cabeca = char:FindFirstChild("Head")
    local torso = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
    if not cabeca or not torso then return false end
    local origem = minhaCabeca and minhaCabeca.Position or (cam() and cam().CFrame.Position)
    if not origem then return false end
    paramsVis.FilterDescendantsInstances = {minhaChar, char}
    local alvos = {cabeca.Position, torso.Position}
    for _, alvo in ipairs(alvos) do
        local direcao = alvo - origem
        local dist = direcao.Magnitude
        if dist > 0.1 then
            local hit = Workspace:Raycast(origem, direcao.Unit * (dist - 0.5), paramsVis)
            if not hit then return true end
        end
    end
    return false
end

local COR_OCULTO = Color3.fromRGB(185, 185, 185)
local COR_VISIVEL = Color3.fromRGB(255, 45, 45)

local function atualizarEsp()
    if not Estado.overlay then return end
    local algumOn = Cfg.espEsqueleto or Cfg.espBox or Cfg.espHealth or Cfg.espDistancia
    if not algumOn then
        for _, obj in pairs(Estado.objetosEsp) do
            esconderObj(obj)
        end
        return
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local obj = Estado.objetosEsp[plr]
        if not ehInimigo(plr) then
            if obj then esconderObj(obj) end
            continue
        end

        local ok, char, hum = pcall(obterPersonagem, plr)
        if not ok or not char or not char.Parent then
            if obj then esconderObj(obj) end
            continue
        end

        if not obj then
            obj = criarEspPara(plr, char)
            if not obj then continue end
        end

        local corAtual = estaVisivel(char) and COR_VISIVEL or COR_OCULTO
        if obj.stroke then obj.stroke.Color = corAtual end

        local posBox, tamBox
        if Cfg.espBox or Cfg.espHealth or Cfg.espDistancia then
            posBox, tamBox = caixaDoCorpo(char)
        end

        if Cfg.espBox and posBox and tamBox then
            obj.caixa.Size = UDim2.fromOffset(math.max(tamBox.X, 1), math.max(tamBox.Y, 1))
            obj.caixa.Position = UDim2.fromOffset(posBox.X + tamBox.X / 2, posBox.Y + tamBox.Y / 2)
            obj.caixa.Visible = true
        else
            obj.caixa.Visible = false
        end

        if Cfg.espHealth and posBox and tamBox and hum and hum.MaxHealth > 0 then
            local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            obj.hpFundo.Size = UDim2.fromOffset(3, math.max(tamBox.Y, 1))
            obj.hpFundo.Position = UDim2.fromOffset(posBox.X - 6, posBox.Y + tamBox.Y / 2)
            obj.hpPreench.Size = UDim2.new(1, 0, pct, 0)
            obj.hpFundo.Visible = true
        else
            obj.hpFundo.Visible = false
        end

        if Cfg.espDistancia and posBox and tamBox then
            local minhaChar = LocalPlayer.Character
            local minhaRaiz = minhaChar and minhaChar:FindFirstChild("HumanoidRootPart")
            local raiz = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
            if minhaRaiz and raiz then
                local d = math.floor((raiz.Position - minhaRaiz.Position).Magnitude + 0.5)
                obj.distLabel.Text = tostring(d) .. " studs"
                obj.distLabel.TextColor3 = corAtual
                obj.distLabel.Position = UDim2.fromOffset(posBox.X + tamBox.X / 2, posBox.Y + tamBox.Y + 3)
                obj.distLabel.Visible = true
            else
                obj.distLabel.Visible = false
            end
        else
            obj.distLabel.Visible = false
        end

        if Cfg.espEsqueleto then
            local juntas = juntasDoCorpo(char)
            if #juntas > 0 then
                local cache = {}
                for i, par in ipairs(juntas) do
                    local a = char:FindFirstChild(par[1])
                    local b = char:FindFirstChild(par[2])
                    local linha = obj.ossos[i]
                    if a and b and linha then
                        local pa = cache[par[1]] or projetar(a.Position)
                        local pb = cache[par[2]] or projetar(b.Position)
                        cache[par[1]] = pa
                        cache[par[2]] = pb
                        if pa and pb then
                            local diff = pb - pa
                            linha.BackgroundColor3 = corAtual
                            linha.Size = UDim2.fromOffset(math.max(diff.Magnitude, 1), 1.2)
                            linha.Position = UDim2.fromOffset((pa.X + pb.X) / 2, (pa.Y + pb.Y) / 2)
                            linha.Rotation = math.deg(math.atan2(diff.Y, diff.X))
                            linha.Visible = true
                        else
                            linha.Visible = false
                        end
                    elseif linha then
                        linha.Visible = false
                    end
                end
                for i = #juntas + 1, #obj.ossos do
                    obj.ossos[i].Visible = false
                end
            else
                for _, l in ipairs(obj.ossos) do l.Visible = false end
            end
        else
            for _, l in ipairs(obj.ossos) do l.Visible = false end
        end
    end
end

-- ==================== CROSSHAIR ====================
local chMaisH, chMaisV, chPonto, chSetaL, chSetaR

local function criarCrosshair(overlay)
    local function linha()
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.BorderSizePixel = 0
        f.Visible = false
        f.Parent = overlay
        return f
    end
    chMaisH = linha()
    chMaisV = linha()
    chSetaL = linha()
    chSetaR = linha()
    chPonto = Instance.new("Frame")
    chPonto.AnchorPoint = Vector2.new(0.5, 0.5)
    chPonto.BorderSizePixel = 0
    chPonto.Visible = false
    chPonto.Parent = overlay
    Instance.new("UICorner", chPonto).CornerRadius = UDim.new(0.5, 0)
end

local function esconderCross()
    if chMaisH then chMaisH.Visible = false end
    if chMaisV then chMaisV.Visible = false end
    if chPonto then chPonto.Visible = false end
    if chSetaL then chSetaL.Visible = false end
    if chSetaR then chSetaR.Visible = false end
end

local function atualizarCrosshair()
    if not Cfg.mostrarCrosshair or not chMaisH then
        esconderCross()
        return
    end
    esconderCross()
    local c = centroTela()
    local tam = Cfg.tamanhoCrosshair or 5
    local cor = Cfg.corCrosshair
    if Cfg.formatoCrosshair == "mais" then
        chMaisH.BackgroundColor3 = cor
        chMaisV.BackgroundColor3 = cor
        chMaisH.Size = UDim2.fromOffset(tam * 2, 1.5)
        chMaisH.Position = UDim2.fromOffset(c.X, c.Y)
        chMaisV.Size = UDim2.fromOffset(1.5, tam * 2)
        chMaisV.Position = UDim2.fromOffset(c.X, c.Y)
        chMaisH.Visible = true
        chMaisV.Visible = true
    elseif Cfg.formatoCrosshair == "seta" then
        chSetaL.BackgroundColor3 = cor
        chSetaR.BackgroundColor3 = cor
        local mx, my = c.X, c.Y
        local ax, ay = mx, my - tam * 0.5
        local lx, ly = mx - tam, my + tam * 0.7
        local rx, ry = mx + tam, my + tam * 0.7
        local dL = Vector2.new(lx - ax, ly - ay)
        local dR = Vector2.new(rx - ax, ry - ay)
        chSetaL.Size = UDim2.fromOffset(math.max(dL.Magnitude, 1), 1.5)
        chSetaL.Position = UDim2.fromOffset((ax + lx) / 2, (ay + ly) / 2)
        chSetaL.Rotation = math.deg(math.atan2(dL.Y, dL.X))
        chSetaR.Size = UDim2.fromOffset(math.max(dR.Magnitude, 1), 1.5)
        chSetaR.Position = UDim2.fromOffset((ax + rx) / 2, (ay + ry) / 2)
        chSetaR.Rotation = math.deg(math.atan2(dR.Y, dR.X))
        chSetaL.Visible = true
        chSetaR.Visible = true
    else
        chPonto.BackgroundColor3 = cor
        local d = math.max(tam, 2)
        chPonto.Size = UDim2.fromOffset(d, d)
        chPonto.Position = UDim2.fromOffset(c.X, c.Y)
        chPonto.Visible = true
    end
end

-- ==================== SKINS ====================
local SkinCatalog = {
    weapon = {
        {nome = "Default",         cor = Color3.fromRGB(60, 60, 60),   tex = ""},
        {nome = "AK-47",           cor = Color3.fromRGB(120, 70, 40),  tex = "rbxassetid://4879572726"},
        {nome = "M4A1",            cor = Color3.fromRGB(70, 70, 80),   tex = "rbxassetid://4879572726"},
        {nome = "Fuzil Neon",      cor = Color3.fromRGB(0, 255, 200),  tex = "rbxassetid://4879572726"},
        {nome = "Dragão Vermelho", cor = Color3.fromRGB(220, 30, 30),  tex = "rbxassetid://4879572726"},
        {nome = "Gold Royale",     cor = Color3.fromRGB(240, 200, 60), tex = "rbxassetid://4879572726"},
        {nome = "Galaxy",          cor = Color3.fromRGB(120, 60, 220), tex = "rbxassetid://4879572726"},
        {nome = "Camo Militar",    cor = Color3.fromRGB(90, 110, 70),  tex = "rbxassetid://4879572726"},
        {nome = "Ice Blue",        cor = Color3.fromRGB(130, 200, 255), tex = "rbxassetid://4879572726"},
    },
    knife = {
        {nome = "Default",         cor = Color3.fromRGB(180, 180, 180), tex = ""},
        {nome = "Karambit",        cor = Color3.fromRGB(40, 40, 40),    tex = "rbxassetid://4879572726"},
        {nome = "Faca Mágica",     cor = Color3.fromRGB(200, 100, 255), tex = "rbxassetid://4879572726"},
        {nome = "Mariposa",        cor = Color3.fromRGB(50, 120, 200),  tex = "rbxassetid://4879572726"},
        {nome = "Serpent",         cor = Color3.fromRGB(20, 160, 60),   tex = "rbxassetid://4879572726"},
        {nome = "Crimson Edge",    cor = Color3.fromRGB(220, 20, 40),   tex = "rbxassetid://4879572726"},
        {nome = "Neon Green",      cor = Color3.fromRGB(50, 255, 100),  tex = "rbxassetid://4879572726"},
    },
    pistol = {
        {nome = "Default",         cor = Color3.fromRGB(80, 80, 80),    tex = ""},
        {nome = "Deagle",          cor = Color3.fromRGB(140, 120, 60),  tex = "rbxassetid://4879572726"},
        {nome = "Colt Neon",       cor = Color3.fromRGB(255, 50, 150),  tex = "rbxassetid://4879572726"},
        {nome = "Revolver",        cor = Color3.fromRGB(90, 60, 30),    tex = "rbxassetid://4879572726"},
        {nome = "Gold Pistol",     cor = Color3.fromRGB(240, 200, 60),  tex = "rbxassetid://4879572726"},
    },
}

local function acharSkin(cat, nome)
    for _, s in ipairs(cat) do
        if s.nome == nome then return s end
    end
    return cat[1]
end

local function aceitaTool(categoria, nomeTool)
    local n = string.lower(nomeTool)
    if categoria == "knife" then
        return n:find("knife") or n:find("faca") or n:find("karambit") or n:find("blade")
    elseif categoria == "pistol" then
        return n:find("pistol") or n:find("gun") or n:find("deagle") or n:find("revolver") or n:find("colt")
    else
        if n:find("knife") or n:find("faca") or n:find("pistol") or n:find("gun") then return false end
        return true
    end
end

local function aplicarSkinTool(tool, skin)
    if not tool then return end
    for _, d in ipairs(tool:GetDescendants()) do
        if d:IsA("Decal") or d:IsA("Texture") then
            if skin.tex ~= "" then d.Texture = skin.tex end
        elseif d:IsA("MeshPart") then
            if skin.tex ~= "" then pcall(function() d.TextureID = skin.tex end) end
            d.Color = skin.cor
        elseif d:IsA("BasePart") then
            d.Color = skin.cor
            if skin.tex ~= "" then
                local decal = d:FindFirstChildOfClass("Decal")
                if not decal then
                    decal = Instance.new("Decal")
                    decal.Face = Enum.NormalId.Front
                    decal.Parent = d
                end
                decal.Texture = skin.tex
            end
        elseif d:IsA("SurfaceAppearance") then
            if skin.tex ~= "" then pcall(function() d.ColorMap = skin.tex end) end
        end
    end
end

local function aplicarSkin(categoria, nome)
    local cat = SkinCatalog[categoria]
    if not cat then return end
    local skin = acharSkin(cat, nome)
    if not skin then return end

    local char = LocalPlayer.Character
    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("Tool") and aceitaTool(categoria, d.Name) then
                aplicarSkinTool(d, skin)
            end
        end
    end

    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        for _, d in ipairs(bp:GetChildren()) do
            if d:IsA("Tool") and aceitaTool(categoria, d.Name) then
                aplicarSkinTool(d, skin)
            end
        end
    end
end

track(LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    aplicarSkin("weapon", Cfg.skinWeapon)
    aplicarSkin("knife", Cfg.skinKnife)
    aplicarSkin("pistol", Cfg.skinPistol)
end))

-- ==================== LOOP ====================
track(RunService.RenderStepped:Connect(function()
    pcall(atualizarEsp)
    pcall(atualizarCrosshair)
end))

-- ==================== ATALHO ====================
track(UserInputService.InputBegan:Connect(function(input, gpe)
    if Estado.capturando then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local nm = tostring(input.KeyCode):gsub("^Enum.KeyCode.", "")
            if nm ~= "" and nm ~= "Unknown" then
                Cfg.panelKeyName = nm
                saveSession()
            end
        end
        Estado.capturando = false
        if Estado.capturaBtn then
            Estado.capturaBtn.Text = Cfg.panelKeyName or "RightControl"
            Estado.capturaBtn = nil
        end
        return
    end
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local kc = Enum.KeyCode[Cfg.panelKeyName or "RightControl"]
        if kc and input.KeyCode == kc and Estado.painel and Estado.botaoMin then
            if Estado.painel.Visible then
                Estado.painel.Visible = false
                Estado.botaoMin.Visible = true
                Estado.painelAberto = false
            else
                Estado.botaoMin.Visible = false
                Estado.painel.Visible = true
                Estado.painelAberto = true
            end
        end
    end
end))

-- ==================== UI ====================
local function criarVidroIOS(parent, tamanho, posicao, radius)
    local f = Instance.new("Frame")
    f.Size = tamanho
    f.Position = posicao
    f.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    f.BackgroundTransparency = 0.35
    f.BorderSizePixel = 0
    f.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 28)
    corner.Parent = f

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.78
    stroke.Thickness = 1.2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = f

    local grad = Instance.new("UIGradient")
    grad.Rotation = 90
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 200, 215)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 120, 140)),
    })
    grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.85),
        NumberSequenceKeypoint.new(0.35, 1),
        NumberSequenceKeypoint.new(1, 1),
    })
    grad.Parent = f

    return f
end

local function corBotao(ativo)
    return ativo and Color3.fromRGB(130, 100, 190) or Color3.fromRGB(70, 70, 80)
end

local function criarUIGlass()
    if Estado.gui then Estado.gui:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "beamse"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local okP = pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not okP or not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    Estado.gui = gui
    getgenv().__BeamseGui = gui

    local overlay = Instance.new("Frame")
    overlay.Name = "Overlay"
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundTransparency = 1
    overlay.BorderSizePixel = 0
    overlay.Active = false
    overlay.Parent = gui
    Estado.overlay = overlay
    criarCrosshair(overlay)

    local painel = criarVidroIOS(gui, UDim2.new(0, 300, 0, 460), UDim2.new(0, 30, 0, 80), 30)
    painel.Active = true
    painel.Draggable = true
    Estado.painel = painel

    local titulo = Instance.new("TextLabel")
    titulo.Size = UDim2.new(1, -80, 0, 34)
    titulo.Position = UDim2.new(0, 22, 0, 10)
    titulo.BackgroundTransparency = 1
    titulo.Text = "beamse"
    titulo.TextColor3 = Color3.fromRGB(255, 255, 255)
    titulo.Font = Enum.Font.GothamSemibold
    titulo.TextSize = 17
    titulo.TextXAlignment = Enum.TextXAlignment.Left
    titulo.Parent = painel

    local btnMin = Instance.new("TextButton")
    btnMin.Size = UDim2.new(0, 28, 0, 28)
    btnMin.Position = UDim2.new(1, -68, 0, 12)
    btnMin.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btnMin.BackgroundTransparency = 0.8
    btnMin.Text = "—"
    btnMin.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnMin.Font = Enum.Font.GothamBold
    btnMin.TextSize = 12
    btnMin.Parent = painel
    Instance.new("UICorner", btnMin).CornerRadius = UDim.new(0.5, 0)

    local btnFechar = Instance.new("TextButton")
    btnFechar.Size = UDim2.new(0, 28, 0, 28)
    btnFechar.Position = UDim2.new(1, -36, 0, 12)
    btnFechar.BackgroundColor3 = Color3.fromRGB(255, 95, 95)
    btnFechar.BackgroundTransparency = 0.1
    btnFechar.Text = "X"
    btnFechar.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnFechar.Font = Enum.Font.GothamBold
    btnFechar.TextSize = 12
    btnFechar.Parent = painel
    Instance.new("UICorner", btnFechar).CornerRadius = UDim.new(0.5, 0)

    local abasFundo = criarVidroIOS(painel, UDim2.new(1, -40, 0, 38), UDim2.new(0, 20, 0, 52), 14)
    abasFundo.BackgroundTransparency = 0.6

    local abas = Instance.new("Frame")
    abas.Size = UDim2.new(1, -8, 1, -8)
    abas.Position = UDim2.new(0, 4, 0, 4)
    abas.BackgroundTransparency = 1
    abas.Parent = abasFundo

    local layoutAbas = Instance.new("UIListLayout")
    layoutAbas.FillDirection = Enum.FillDirection.Horizontal
    layoutAbas.Padding = UDim.new(0, 4)
    layoutAbas.Parent = abas

    local conteudo = Instance.new("ScrollingFrame")
    conteudo.Size = UDim2.new(1, -28, 1, -110)
    conteudo.Position = UDim2.new(0, 14, 0, 100)
    conteudo.BackgroundTransparency = 1
    conteudo.BorderSizePixel = 0
    conteudo.ScrollBarThickness = 0
    conteudo.CanvasSize = UDim2.new(0, 0, 0, 0)
    conteudo.AutomaticCanvasSize = Enum.AutomaticSize.Y
    conteudo.Parent = painel

    local paginas, botoesAba = {}, {}
    local refreshers = {}

    local function selecionarAba(nome)
        for n, p in pairs(paginas) do
            p.Visible = (n == nome)
        end
        for n, b in pairs(botoesAba) do
            b.BackgroundColor3 = (n == nome) and Color3.fromRGB(130, 100, 190) or Color3.fromRGB(255, 255, 255)
            b.BackgroundTransparency = (n == nome) and 0.0 or 0.85
            b.TextColor3 = (n == nome) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(230, 230, 240)
        end
    end

    local function criarPagina(nome, largura)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundTransparency = 1
        frame.Parent = conteudo
        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 10)
        list.Parent = frame
        paginas[nome] = frame

        local botao = Instance.new("TextButton")
        botao.Size = UDim2.new(largura or 0.25, -4, 1, 0)
        botao.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        botao.BackgroundTransparency = 0.85
        botao.BorderSizePixel = 0
        botao.Text = nome
        botao.TextColor3 = Color3.fromRGB(230, 230, 240)
        botao.Font = Enum.Font.GothamSemibold
        botao.TextSize = 11
        botao.Parent = abas
        Instance.new("UICorner", botao).CornerRadius = UDim.new(0, 10)
        botao.MouseButton1Click:Connect(function() selecionarAba(nome) end)
        botoesAba[nome] = botao

        return frame
    end

    local function rotulo(pagina, texto)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 18)
        l.BackgroundTransparency = 1
        l.Text = texto
        l.TextColor3 = Color3.fromRGB(225, 225, 240)
        l.Font = Enum.Font.Gotham
        l.TextSize = 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = pagina
        return l
    end

    local function adicionarBotao(pagina, texto, obter, definir)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 38)
        btn.BackgroundTransparency = 0.3
        btn.BorderSizePixel = 0
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 13
        btn.Parent = pagina
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 14)

        local function atualizar()
            btn.Text = texto .. "   " .. (obter() and "●" or "○")
            btn.BackgroundColor3 = corBotao(obter())
        end
        atualizar()
        refreshers[#refreshers + 1] = atualizar

        btn.MouseButton1Click:Connect(function()
            definir(not obter())
            atualizar()
            saveSession()
        end)
    end

    local function adicionarSlider(pagina, texto, min, max, obter, definir)
        local quadro = Instance.new("Frame")
        quadro.Size = UDim2.new(1, 0, 0, 44)
        quadro.BackgroundTransparency = 1
        quadro.Parent = pagina

        local rotuloL = Instance.new("TextLabel")
        rotuloL.Size = UDim2.new(1, 0, 0, 18)
        rotuloL.BackgroundTransparency = 1
        rotuloL.TextColor3 = Color3.fromRGB(225, 225, 240)
        rotuloL.Font = Enum.Font.Gotham
        rotuloL.TextSize = 12
        rotuloL.TextXAlignment = Enum.TextXAlignment.Left
        rotuloL.Parent = quadro

        local barra = Instance.new("Frame")
        barra.Size = UDim2.new(1, 0, 0, 8)
        barra.Position = UDim2.new(0, 0, 0, 24)
        barra.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        barra.BackgroundTransparency = 0.78
        barra.BorderSizePixel = 0
        barra.Parent = quadro
        Instance.new("UICorner", barra).CornerRadius = UDim.new(0.5, 0)

        local preench = Instance.new("Frame")
        preench.BackgroundColor3 = Color3.fromRGB(190, 160, 255)
        preench.BorderSizePixel = 0
        preench.Parent = barra
        Instance.new("UICorner", preench).CornerRadius = UDim.new(0.5, 0)

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 1, 0)
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.Parent = barra

        local function atualizar()
            local v = obter()
            local t = math.clamp((v - min) / (max - min), 0, 1)
            preench.Size = UDim2.new(t, 0, 1, 0)
            rotuloL.Text = texto .. ": " .. tostring(v)
        end
        atualizar()
        refreshers[#refreshers + 1] = atualizar

        btn.MouseButton1Down:Connect(function()
            local function mover()
                local mx = UserInputService:GetMouseLocation().X
                local t = math.clamp((mx - barra.AbsolutePosition.X) / math.max(barra.AbsoluteSize.X, 1), 0, 1)
                definir(math.floor(min + t * (max - min) + 0.5))
                atualizar()
            end
            mover()
            local conn
            conn = RunService.RenderStepped:Connect(function()
                if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    mover()
                else
                    conn:Disconnect()
                    saveSession()
                end
            end)
        end)
    end

    local function adicionarSearchBar(pagina, label, categoria, obterCfg, definirCfg)
        rotulo(pagina, label)
        local cat = SkinCatalog[categoria]
        local container = Instance.new("Frame")
        container.Size = UDim2.new(1, 0, 0, 0)
        container.AutomaticSize = Enum.AutomaticSize.Y
        container.BackgroundTransparency = 1
        container.Parent = pagina

        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 6)
        list.Parent = container

        local searchBox = Instance.new("TextBox")
        searchBox.Size = UDim2.new(1, 0, 0, 32)
        searchBox.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        searchBox.BackgroundTransparency = 0.35
        searchBox.BorderSizePixel = 0
        searchBox.PlaceholderText = "Buscar " .. label .. "..."
        searchBox.PlaceholderColor3 = Color3.fromRGB(180, 180, 195)
        searchBox.Text = ""
        searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        searchBox.Font = Enum.Font.Gotham
        searchBox.TextSize = 12
        searchBox.TextXAlignment = Enum.TextXAlignment.Left
        searchBox.Parent = container
        Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 10)
        local pad = Instance.new("UIPadding", searchBox)
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 10)

        local resultados = Instance.new("Frame")
        resultados.Size = UDim2.new(1, 0, 0, 0)
        resultados.AutomaticSize = Enum.AutomaticSize.Y
        resultados.BackgroundTransparency = 1
        resultados.Parent = container
        local listRes = Instance.new("UIListLayout")
        listRes.Padding = UDim.new(0, 4)
        listRes.Parent = resultados

        local function renderizar(filtro)
            for _, c in ipairs(resultados:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            local atual = obterCfg()
            for _, s in ipairs(cat) do
                if filtro == "" or string.find(string.lower(s.nome), string.lower(filtro), 1, true) then
                    local b = Instance.new("TextButton")
                    b.Size = UDim2.new(1, 0, 0, 30)
                    b.BackgroundColor3 = (s.nome == atual) and Color3.fromRGB(130, 100, 190) or Color3.fromRGB(50, 50, 60)
                    b.BackgroundTransparency = 0.25
                    b.BorderSizePixel = 0
                    b.Text = "  " .. s.nome
                    b.TextColor3 = Color3.fromRGB(255, 255, 255)
                    b.Font = Enum.Font.Gotham
                    b.TextSize = 12
                    b.TextXAlignment = Enum.TextXAlignment.Left
                    b.Parent = resultados
                    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
                    local nome = s.nome
                    b.MouseButton1Click:Connect(function()
                        definirCfg(nome)
                        aplicarSkin(categoria, nome)
                        task.wait(0.1)
                        aplicarSkin(categoria, nome)
                        saveSession()
                        renderizar(searchBox.Text)
                    end)
                end
            end
        end

        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            renderizar(searchBox.Text)
        end)

        renderizar("")
    end

    local pagEsp = criarPagina("ESP", 0.25)
    local pagSkin = criarPagina("Skins", 0.25)
    local pagMisc = criarPagina("Misc", 0.25)

    adicionarBotao(pagEsp, "ESP Esqueleto", function() return Cfg.espEsqueleto end, function(v) Cfg.espEsqueleto = v end)
    adicionarBotao(pagEsp, "ESP Box", function() return Cfg.espBox end, function(v) Cfg.espBox = v end)
    adicionarBotao(pagEsp, "Health Bar", function() return Cfg.espHealth end, function(v) Cfg.espHealth = v end)
    adicionarBotao(pagEsp, "Distancia (studs)", function() return Cfg.espDistancia end, function(v) Cfg.espDistancia = v end)
    adicionarBotao(pagEsp, "Filtrar time", function() return Cfg.espFiltroTime end, function(v) Cfg.espFiltroTime = v end)

    adicionarSearchBar(pagSkin, "Skin Weapon", "weapon",
        function() return Cfg.skinWeapon end,
        function(v) Cfg.skinWeapon = v end)
    adicionarSearchBar(pagSkin, "Skin Knife", "knife",
        function() return Cfg.skinKnife end,
        function(v) Cfg.skinKnife = v end)
    adicionarSearchBar(pagSkin, "Skin Pistol", "pistol",
        function() return Cfg.skinPistol end,
        function(v) Cfg.skinPistol = v end)

    local card = criarVidroIOS(pagMisc, UDim2.new(1, 0, 0, 90), UDim2.new(0, 0, 0, 0), 18)
    card.BackgroundTransparency = 0.35

    local avatar = Instance.new("ImageLabel")
    avatar.Size = UDim2.new(0, 56, 0, 56)
    avatar.Position = UDim2.new(0, 12, 0, 17)
    avatar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    avatar.BorderSizePixel = 0
    avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
    avatar.ScaleType = Enum.ScaleType.Fit
    avatar.Parent = card
    Instance.new("UICorner", avatar).CornerRadius = UDim.new(0.5, 0)
    local avStroke = Instance.new("UIStroke", avatar)
    avStroke.Color = Color3.fromRGB(255, 255, 255)
    avStroke.Transparency = 0.6
    avStroke.Thickness = 1.5

    local nomeLbl = Instance.new("TextLabel")
    nomeLbl.Size = UDim2.new(1, -90, 0, 22)
    nomeLbl.Position = UDim2.new(0, 78, 0, 20)
    nomeLbl.BackgroundTransparency = 1
    nomeLbl.Text = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")"
    nomeLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    nomeLbl.Font = Enum.Font.GothamSemibold
    nomeLbl.TextSize = 13
    nomeLbl.TextXAlignment = Enum.TextXAlignment.Left
    nomeLbl.Parent = card

    local idLbl = Instance.new("TextLabel")
    idLbl.Size = UDim2.new(1, -90, 0, 18)
    idLbl.Position = UDim2.new(0, 78, 0, 44)
    idLbl.BackgroundTransparency = 1
    idLbl.Text = "ID: " .. tostring(LocalPlayer.UserId)
    idLbl.TextColor3 = Color3.fromRGB(200, 200, 215)
    idLbl.Font = Enum.Font.Gotham
    idLbl.TextSize = 11
    idLbl.TextXAlignment = Enum.TextXAlignment.Left
    idLbl.Parent = card

    local saveLbl = Instance.new("TextLabel")
    saveLbl.Size = UDim2.new(1, -24, 0, 16)
    saveLbl.Position = UDim2.new(0, 12, 0, 68)
    saveLbl.BackgroundTransparency = 1
    saveLbl.Text = "Configs salvas por conta automaticamente"
    saveLbl.TextColor3 = Color3.fromRGB(170, 170, 185)
    saveLbl.Font = Enum.Font.Gotham
    saveLbl.TextSize = 10
    saveLbl.TextXAlignment = Enum.TextXAlignment.Left
    saveLbl.Parent = card

    rotulo(pagMisc, "Tecla do Painel")
    local capBtn = Instance.new("TextButton")
    capBtn.Size = UDim2.new(1, 0, 0, 38)
    capBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
    capBtn.BackgroundTransparency = 0.3
    capBtn.BorderSizePixel = 0
    capBtn.Text = Cfg.panelKeyName or "RightControl"
    capBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    capBtn.Font = Enum.Font.GothamBold
    capBtn.TextSize = 13
    capBtn.Parent = pagMisc
    Instance.new("UICorner", capBtn).CornerRadius = UDim.new(0, 14)
    capBtn.MouseButton1Click:Connect(function()
        Estado.capturando = true
        Estado.capturaBtn = capBtn
        capBtn.Text = "PRESSIONE UMA TECLA..."
    end)
    refreshers[#refreshers + 1] = function()
        if not Estado.capturando then capBtn.Text = Cfg.panelKeyName or "RightControl" end
    end

    rotulo(pagMisc, "Crosshair")
    adicionarBotao(pagMisc, "Crosshair ativo", function() return Cfg.mostrarCrosshair end, function(v) Cfg.mostrarCrosshair = v end)
    adicionarSlider(pagMisc, "Tamanho", 2, 30, function() return Cfg.tamanhoCrosshair end, function(v) Cfg.tamanhoCrosshair = v end)

    rotulo(pagMisc, "Formato")
    local linhaFormato = Instance.new("Frame")
    linhaFormato.Size = UDim2.new(1, 0, 0, 34)
    linhaFormato.BackgroundTransparency = 1
    linhaFormato.Parent = pagMisc
    local lfLayout = Instance.new("UIListLayout")
    lfLayout.FillDirection = Enum.FillDirection.Horizontal
    lfLayout.Padding = UDim.new(0, 6)
    lfLayout.Parent = linhaFormato
    local botoesFormato = {}
    local function atualizarFormato()
        for k, btn in pairs(botoesFormato) do
            btn.BackgroundColor3 = (k == Cfg.formatoCrosshair) and Color3.fromRGB(130, 100, 190) or Color3.fromRGB(255, 255, 255)
            btn.BackgroundTransparency = (k == Cfg.formatoCrosshair) and 0.0 or 0.85
        end
    end
    for _, opc in ipairs({{"+", "mais"}, {"•", "ponto"}, {"^", "seta"}}) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.333, -4, 1, 0)
        b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        b.BackgroundTransparency = 0.85
        b.BorderSizePixel = 0
        b.Text = opc[1]
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 15
        b.Parent = linhaFormato
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
        botoesFormato[opc[2]] = b
        local formato = opc[2]
        b.MouseButton1Click:Connect(function()
            Cfg.formatoCrosshair = formato
            atualizarFormato()
            saveSession()
        end)
    end
    atualizarFormato()
    refreshers[#refreshers + 1] = atualizarFormato

    rotulo(pagMisc, "Cor")
    local linhaCor = Instance.new("Frame")
    linhaCor.Size = UDim2.new(1, 0, 0, 34)
    linhaCor.BackgroundTransparency = 1
    linhaCor.Parent = pagMisc
    local lcLayout = Instance.new("UIListLayout")
    lcLayout.FillDirection = Enum.FillDirection.Horizontal
    lcLayout.Padding = UDim.new(0, 6)
    lcLayout.Parent = linhaCor
    local cores = {
        {nome = "Branca", cor = Color3.fromRGB(255, 255, 255)},
        {nome = "Rosa", cor = Color3.fromRGB(255, 105, 180)},
        {nome = "Roxa", cor = Color3.fromRGB(160, 80, 255)},
    }
    local botoesCor = {}
    local function atualizarCor()
        for _, opc in ipairs(cores) do
            local b = botoesCor[opc.nome]
            if b then
                b.BorderSizePixel = (Cfg.corCrosshair == opc.cor) and 2 or 0
                b.BorderColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    end
    for _, opc in ipairs(cores) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.333, -4, 1, 0)
        b.BackgroundColor3 = opc.cor
        b.BackgroundTransparency = 0.15
        b.BorderSizePixel = 0
        b.Text = ""
        b.Parent = linhaCor
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
        botoesCor[opc.nome] = b
        local cor = opc.cor
        b.MouseButton1Click:Connect(function()
            Cfg.corCrosshair = cor
            atualizarCor()
            saveSession()
        end)
    end
    atualizarCor()
    refreshers[#refreshers + 1] = atualizarCor

    local caixaMin = criarVidroIOS(gui, UDim2.new(0, 48, 0, 48), UDim2.new(0, 30, 0, 80), 18)
    caixaMin.Name = "BotaoMin"
    caixaMin.Active = true
    caixaMin.Draggable = true
    caixaMin.Visible = false
    Estado.botaoMin = caixaMin

    local lblMin = Instance.new("TextLabel")
    lblMin.Size = UDim2.new(1, 0, 1, 0)
    lblMin.BackgroundTransparency = 1
    lblMin.Text = "B"
    lblMin.TextColor3 = Color3.fromRGB(255, 255, 255)
    lblMin.Font = Enum.Font.GothamBold
    lblMin.TextSize = 18
    lblMin.Parent = caixaMin

    local btnAbrir = Instance.new("TextButton")
    btnAbrir.Size = UDim2.new(1, 0, 1, 0)
    btnAbrir.BackgroundTransparency = 1
    btnAbrir.Text = ""
    btnAbrir.Parent = caixaMin
    btnAbrir.MouseButton1Click:Connect(function()
        painel.Visible = true
        caixaMin.Visible = false
        Estado.painelAberto = true
    end)

    btnMin.MouseButton1Click:Connect(function()
        painel.Visible = false
        caixaMin.Visible = true
        Estado.painelAberto = false
    end)

    btnFechar.MouseButton1Click:Connect(function()
        saveSession()
        limparEsp()
        esconderCross()
        for _, conn in ipairs(getgenv().__BeamseConns) do
            pcall(function() conn:Disconnect() end)
        end
        if gui then gui:Destroy() end
    end)

    selecionarAba("ESP")
end

loadSession()
Cfg.mostrarCrosshair = true
Cfg.corCrosshair = Color3.fromRGB(255, 255, 255)
criarUIGlass()
if Estado.refreshUI then pcall(Estado.refreshUI) end
        ]==]
    },
    {
        nome = "Realistic Home Defense",
        tag = "PVE",
        desc = "Xemo Client com auto-defense e utilitários visuais.",
        img = "rbxassetid://96197832580844",
        url = "https://scriptblox.com/raw/REALISTIC-HOME-DEFENSE-Xemo-Client-238714"
    },
    {
        nome = "Blox Strike",
        tag = "FPS",
        desc = "Inventory changer e utilitários rage/legit para Blox Strike.",
        img = "rbxassetid://96197832580844",
        url = "https://scriptblox.com/raw/UPDATE!-BloxStrike-Bloxscript-INVENTORY-CHANGER-BEST-RAGEandLEGIT-BEST-SCRIPT-229662"
    },
    {
        nome = "Volleyball Legends",
        tag = "SPORTS",
        desc = "CloudX VBL — Hitbox Ball, Air-Redirect e Auto-Slide.",
        img = "rbxassetid://138622173814692",
        inline = true,
        code = [==[
-- ============================================================
-- CloudX VBL | Volleyball Legends
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CS = game:GetService("CollectionService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer

local C_BLACK, C_WHITE, C_GREEN = Color3.fromRGB(0,0,0), Color3.fromRGB(255,255,255), Color3.fromRGB(80,220,120)
local CFG = {DiscordLink="https://discord.gg/sEvACRY63b", HitboxRadius=12}
local State = {Font="cute", HitboxBall=false, HitboxView=false, AirMoveEnabled=false, AutoSlideEnabled=false}
local styledLabels = {}
local FONTS = {cute=Enum.Font.GothamBold, small=Enum.Font.Code, block=Enum.Font.Creepster}

pcall(function() LP.PlayerGui.CloudXHub:Destroy() end)
pcall(function() LP.PlayerGui.CloudXLoading:Destroy() end)
if getgenv and getgenv().CloudXHubCleanup then pcall(getgenv().CloudXHubCleanup) end

local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = o
    return c
end
local function stroke(o, c, t)
    local s = Instance.new("UIStroke")
    s.Color = c or C_WHITE
    s.Thickness = t or 1
    s.Parent = o
    return s
end

local gui = Instance.new("ScreenGui")
gui.Name = "CloudXHub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 10
gui.Enabled = false
local parent = LP:WaitForChild("PlayerGui")
if gethui then
    pcall(function()
        local h = gethui()
        if h then parent = h end
    end)
end
gui.Parent = parent

local splashGui = Instance.new("ScreenGui")
splashGui.Name = "CloudXLoading"
splashGui.ResetOnSpawn = false
splashGui.DisplayOrder = 999
splashGui.Parent = parent

local splashBox = Instance.new("Frame")
splashBox.Size = UDim2.new(0, 430, 0, 290)
splashBox.AnchorPoint = Vector2.new(0.5, 0.5)
splashBox.Position = UDim2.new(0.5, 0, 0.5, 0)
splashBox.BackgroundTransparency = 1
splashBox.Parent = splashGui

local sImg = Instance.new("ImageLabel")
sImg.Size = UDim2.new(1, 0, 1, 0)
sImg.BackgroundTransparency = 1
sImg.Image = "rbxassetid://106424410215942"
sImg.ScaleType = Enum.ScaleType.Fit
sImg.ZIndex = 2
sImg.Parent = splashBox

local bTrack = Instance.new("Frame")
bTrack.Size = UDim2.new(0, 200, 0, 10)
bTrack.AnchorPoint = Vector2.new(0.5, 0.5)
bTrack.Position = UDim2.new(0.5, 0, 0.5, 52)
bTrack.BackgroundColor3 = C_BLACK
bTrack.ZIndex = 4
bTrack.Parent = splashBox
corner(bTrack, 5)
stroke(bTrack, C_WHITE, 1.5)

local bFill = Instance.new("Frame")
bFill.Size = UDim2.new(0, 0, 1, 0)
bFill.BackgroundColor3 = C_BLACK
bFill.ZIndex = 5
bFill.Parent = bTrack
corner(bFill, 5)
stroke(bFill, C_WHITE, 1.5)

task.spawn(function()
    local t0 = tick()
    while splashGui.Parent do
        local pct = math.clamp((tick() - t0) / 5, 0, 1)
        bFill.Size = UDim2.new(pct, 0, 1, 0)
        if pct >= 1 then break end
        task.wait(0.03)
    end
    task.wait(0.35)
    splashGui:Destroy()
    gui.Enabled = true
    for _, id in ipairs({"rbxassetid://2375539277", "rbxassetid://224478"}) do
        local s = Instance.new("Sound")
        s.SoundId = id
        s.Volume = 1
        s.Parent = gui
        s:Play()
        task.wait(1.2)
        if s.IsPlaying or s.TimePosition > 0 then
            s.Ended:Wait()
            s:Destroy()
            break
        end
        s:Destroy()
    end
end)

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 570, 0, 384)
main.Position = UDim2.new(0.5, -285, 0.5, -192)
main.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
main.BackgroundTransparency = 0.15
main.Parent = gui
corner(main, 14)
stroke(main, C_WHITE, 2)

local uiScale = Instance.new("UIScale")
uiScale.Parent = main
local function updScale()
    local c = workspace.CurrentCamera
    if not c then return end
    local v = c.ViewportSize
    uiScale.Scale = math.max(0.45, math.min(1, (v.X - 16) / 570, (v.Y - 16) / 384))
end
updScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updScale)
end

local bgImage = Instance.new("ImageLabel")
bgImage.Size = UDim2.new(1, 0, 1, 0)
bgImage.BackgroundTransparency = 1
bgImage.Image = "rbxassetid://138622173814692"
bgImage.ScaleType = Enum.ScaleType.Crop
bgImage.ZIndex = 1
bgImage.Parent = main

local topbar = Instance.new("Frame")
topbar.Size = UDim2.new(1, 0, 0, 44)
topbar.BackgroundTransparency = 1
topbar.ZIndex = 5
topbar.Parent = main

local dragging, dragStart, startPos = false, nil, nil
topbar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = i.Position
        startPos = main.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 260, 0, 24)
title.AnchorPoint = Vector2.new(0.5, 0)
title.Position = UDim2.new(0.5, 70, 0, 3)
title.BackgroundTransparency = 1
title.Text = "CloudX"
title.TextColor3 = C_WHITE
title.Font = Enum.Font.GothamBold
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Center
title.ZIndex = 6
title.TextStrokeColor3 = C_BLACK
title.TextStrokeTransparency = 0.15
title.Parent = topbar

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(0, 260, 0, 14)
sub.AnchorPoint = Vector2.new(0.5, 0)
sub.Position = UDim2.new(0.5, 70, 0, 27)
sub.BackgroundTransparency = 1
sub.Text = "Volleyball Legends (VBL)"
sub.TextColor3 = Color3.fromRGB(230, 230, 230)
sub.Font = Enum.Font.Gotham
sub.TextSize = 11
sub.TextXAlignment = Enum.TextXAlignment.Center
sub.ZIndex = 6
sub.TextStrokeColor3 = C_BLACK
sub.TextStrokeTransparency = 0.15
sub.Parent = topbar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -40, 0, 6)
closeBtn.BackgroundColor3 = C_BLACK
closeBtn.BackgroundTransparency = 0.35
closeBtn.Text = "X"
closeBtn.TextColor3 = C_BLACK
closeBtn.TextStrokeColor3 = C_WHITE
closeBtn.TextStrokeTransparency = 0.2
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.ZIndex = 8
closeBtn.Parent = topbar
corner(closeBtn, 6)
stroke(closeBtn, C_WHITE, 1.2)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 32, 0, 32)
minBtn.Position = UDim2.new(1, -80, 0, 6)
minBtn.BackgroundColor3 = C_BLACK
minBtn.BackgroundTransparency = 0.35
minBtn.Text = "-"
minBtn.TextColor3 = C_BLACK
minBtn.TextStrokeColor3 = C_WHITE
minBtn.TextStrokeTransparency = 0.2
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 18
minBtn.ZIndex = 8
minBtn.Parent = topbar
corner(minBtn, 6)
stroke(minBtn, C_WHITE, 1.2)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 118, 1, -100)
sidebar.Position = UDim2.new(0, 0, 0, 44)
sidebar.BackgroundTransparency = 1
sidebar.ZIndex = 4
sidebar.Parent = main

local sl = Instance.new("UIListLayout")
sl.Padding = UDim.new(0, 4)
sl.Parent = sidebar

local sp = Instance.new("UIPadding")
sp.PaddingTop = UDim.new(0, 12)
sp.PaddingLeft = UDim.new(0, 10)
sp.Parent = sidebar

local prof = Instance.new("Frame")
prof.Size = UDim2.new(0, 300, 0, 48)
prof.AnchorPoint = Vector2.new(0, 1)
prof.Position = UDim2.new(0, 8, 1, -8)
prof.BackgroundTransparency = 1
prof.ZIndex = 8
prof.Parent = main

local pPic = Instance.new("ImageLabel")
pPic.Size = UDim2.new(0, 42, 0, 42)
pPic.Position = UDim2.new(0, 0, 0, 3)
pPic.BackgroundColor3 = C_BLACK
pPic.BackgroundTransparency = 0.35
pPic.ZIndex = 9
pPic.Parent = prof
corner(pPic, 21)
stroke(pPic, C_WHITE, 1.5)
pcall(function()
    pPic.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)

local pName = Instance.new("TextLabel")
pName.Size = UDim2.new(1, -50, 0, 18)
pName.Position = UDim2.new(0, 50, 0, 6)
pName.BackgroundTransparency = 1
pName.Text = LP.DisplayName ~= LP.Name and (LP.DisplayName .. " (@" .. LP.Name .. ")") or LP.Name
pName.TextColor3 = C_WHITE
pName.Font = Enum.Font.GothamBold
pName.TextSize = 12
pName.TextXAlignment = Enum.TextXAlignment.Left
pName.ZIndex = 9
pName.Parent = prof

local pDate = Instance.new("TextLabel")
pDate.Size = UDim2.new(1, -50, 0, 16)
pDate.Position = UDim2.new(0, 50, 0, 25)
pDate.BackgroundTransparency = 1
pDate.TextColor3 = Color3.fromRGB(230, 230, 230)
pDate.Font = Enum.Font.Gotham
pDate.TextSize = 11
pDate.TextXAlignment = Enum.TextXAlignment.Left
pDate.ZIndex = 9
pDate.Parent = prof

task.spawn(function()
    local ok, cr = pcall(function() return LP.Created end)
    if ok and cr then
        pDate.Text = "entrou em " .. os.date("%d/%m/%Y", cr)
    else
        pDate.Text = "entrou ha " .. (LP.AccountAge or 0) .. " dia(s)"
    end
end)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -118, 1, -100)
content.Position = UDim2.new(0, 118, 0, 44)
content.BackgroundTransparency = 1
content.ZIndex = 3
content.Parent = main

local miniBox = Instance.new("Frame")
miniBox.Size = UDim2.new(0, 56, 0, 56)
miniBox.AnchorPoint = Vector2.new(1, 0)
miniBox.Position = UDim2.new(1, -12, 0, 64)
miniBox.BackgroundTransparency = 1
miniBox.Visible = false
miniBox.ZIndex = 20
miniBox.Parent = gui

local ballOuter = Instance.new("Frame")
ballOuter.Size = UDim2.new(1, 0, 1, 0)
ballOuter.BackgroundColor3 = C_WHITE
ballOuter.BorderSizePixel = 0
ballOuter.ZIndex = 21
ballOuter.Parent = miniBox
local outerCorner = Instance.new("UICorner")
outerCorner.CornerRadius = UDim.new(1, 0)
outerCorner.Parent = ballOuter

local line1 = Instance.new("Frame")
line1.Size = UDim2.new(0, 3, 1, 0)
line1.Position = UDim2.new(0.5, 0, 0, 0)
line1.BackgroundColor3 = C_BLACK
line1.BorderSizePixel = 0
line1.ZIndex = 22
line1.Parent = ballOuter

local line2 = Instance.new("Frame")
line2.Size = UDim2.new(1, 0, 0, 3)
line2.Position = UDim2.new(0, 0, 0.5, 0)
line2.BackgroundColor3 = C_BLACK
line2.BorderSizePixel = 0
line2.ZIndex = 22
line2.Parent = ballOuter

local ballBtn = Instance.new("TextButton")
ballBtn.Size = UDim2.new(1, 0, 1, 0)
ballBtn.BackgroundTransparency = 1
ballBtn.Text = ""
ballBtn.ZIndex = 23
ballBtn.Parent = miniBox

local function setMin(m)
    sidebar.Visible = not m
    content.Visible = not m
    topbar.Visible = not m
    miniBox.Visible = m
    main.Visible = not m
end

minBtn.MouseButton1Click:Connect(function() setMin(true) end)
ballBtn.MouseButton1Click:Connect(function() setMin(false) end)

local running = true
local conns = {}
local balls = {}
local function stopAll()
    running = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if getgenv and getgenv().CloudXHubCleanup then pcall(getgenv().CloudXHubCleanup) end
    gui:Destroy()
    splashGui:Destroy()
end
closeBtn.MouseButton1Click:Connect(stopAll)

local sparkles = {}
local function spawnSparkle(p)
    local s = Instance.new("Frame")
    local sz = math.random(6, 12)
    s.Size = UDim2.new(0, sz, 0, sz)
    s.Position = UDim2.new(0, p.X - sz / 2, 0, p.Y - sz / 2)
    s.BackgroundColor3 = C_WHITE
    s.BackgroundTransparency = 0.85
    s.ZIndex = 50
    s.Parent = gui
    table.insert(sparkles, {obj = s, life = 0, vy = -math.random(18, 34)})
end
local lastSp = 0
local function maybeSp(i)
    if tick() - lastSp < 0.05 then return end
    lastSp = tick()
    local rel = main.AbsolutePosition
    local p = i.Position
    local lp = Vector2.new(p.X - rel.X, p.Y - rel.Y)
    if lp.X >= 0 and lp.Y >= 0 and lp.X <= main.AbsoluteSize.X and lp.Y <= main.AbsoluteSize.Y then
        spawnSparkle(lp)
    end
end
table.insert(conns, UIS.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        maybeSp(i)
    end
end))
table.insert(conns, UIS.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        maybeSp(i)
    end
end))
table.insert(conns, RunService.RenderStepped:Connect(function(dt)
    for i = #sparkles, 1, -1 do
        local sp = sparkles[i]
        if not sp.obj.Parent then
            table.remove(sparkles, i)
        else
            sp.life = sp.life + dt
            sp.obj.Position = UDim2.new(sp.obj.Position.X.Scale, sp.obj.Position.X.Offset, sp.obj.Position.Y.Scale, sp.obj.Position.Y.Offset + sp.vy * dt)
            sp.obj.BackgroundTransparency = math.min(1, 0.85 + sp.life * 0.5)
            sp.obj.Rotation = sp.obj.Rotation + dt * 120
            if sp.life > 0.5 then
                sp.obj:Destroy()
                table.remove(sparkles, i)
            end
        end
    end
end))

local pages, tabButtons = {}, {}
local function registerLabel(l, t)
    l.Text = t
    table.insert(styledLabels, {obj = l, text = t})
    if l:IsA("TextLabel") or l:IsA("TextButton") then
        l.TextStrokeColor3 = C_BLACK
        l.TextStrokeTransparency = 0.15
    end
end
local function createPage(name)
    local s = Instance.new("ScrollingFrame")
    s.Size = UDim2.new(1, -14, 1, -14)
    s.Position = UDim2.new(0, 7, 0, 7)
    s.BackgroundTransparency = 1
    s.BorderSizePixel = 0
    s.ScrollBarThickness = 3
    s.ScrollBarImageColor3 = C_WHITE
    s.AutomaticCanvasSize = Enum.AutomaticSize.Y
    s.Visible = false
    s.ZIndex = 4
    s.Parent = content
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 7)
    l.Parent = s
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 2)
    p.PaddingBottom = UDim.new(0, 8)
    p.PaddingRight = UDim.new(0, 4)
    p.Parent = s
    pages[name] = s
    return s
end
local function addTab(name)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -6, 0, 32)
    b.BackgroundTransparency = 1
    b.TextColor3 = Color3.fromRGB(205, 205, 205)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.AutoButtonColor = false
    b.ZIndex = 5
    b.Parent = sidebar
    registerLabel(b, name)
    tabButtons[name] = b
    b.MouseButton1Click:Connect(function()
        for n, pg in pairs(pages) do pg.Visible = (n == name) end
        for n, bt in pairs(tabButtons) do
            bt.TextColor3 = (n == name) and C_WHITE or Color3.fromRGB(205, 205, 205)
        end
    end)
    return b
end
local function sectionTitle(parent, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 19)
    l.BackgroundTransparency = 1
    l.TextColor3 = C_WHITE
    l.Font = Enum.Font.GothamBold
    l.TextSize = 13.5
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.ZIndex = 5
    l.Parent = parent
    registerLabel(l, text)
    return l
end
local function addLabel(parent, text, size)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 26)
    l.BackgroundTransparency = 1
    l.TextColor3 = Color3.fromRGB(238, 238, 238)
    l.Font = Enum.Font.Gotham
    l.TextSize = size or 11.5
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true
    l.ZIndex = 5
    l.Parent = parent
    registerLabel(l, text)
    return l
end
local function funcRow(parent, text, desc)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundTransparency = 1
    row.ZIndex = 4
    row.Parent = parent
    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 1, -1)
    line.BackgroundColor3 = C_WHITE
    line.BackgroundTransparency = 0.75
    line.ZIndex = 4
    line.Parent = row
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -110, 0, 20)
    l.Position = UDim2.new(0, 2, 0, 2)
    l.BackgroundTransparency = 1
    l.TextColor3 = C_WHITE
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12.5
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.ZIndex = 5
    l.Parent = row
    registerLabel(l, text)
    local d = Instance.new("TextLabel")
    d.Size = UDim2.new(1, -110, 0, 16)
    d.Position = UDim2.new(0, 2, 0, 23)
    d.BackgroundTransparency = 1
    d.TextColor3 = Color3.fromRGB(240, 240, 240)
    d.Font = Enum.Font.Gotham
    d.TextSize = 10.5
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.ZIndex = 5
    d.Parent = row
    registerLabel(d, desc or "")
    return row, l
end
local function addToggle(parent, text, desc, default, callback)
    local row, lbl = funcRow(parent, text, desc)
    local state = default or false
    local track = Instance.new("TextButton")
    track.Size = UDim2.new(0, 48, 0, 24)
    track.Position = UDim2.new(1, -56, 0, 10)
    track.BackgroundColor3 = state and C_WHITE or C_BLACK
    track.Text = ""
    track.AutoButtonColor = false
    track.ZIndex = 6
    track.Parent = row
    corner(track, 12)
    stroke(track, C_WHITE, 1.5)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = state and UDim2.new(1, -21, 0, 3) or UDim2.new(0, 3, 0, 3)
    knob.BackgroundColor3 = state and C_BLACK or C_WHITE
    knob.ZIndex = 7
    knob.Parent = track
    corner(knob, 9)
    local function upd()
        track.BackgroundColor3 = state and C_WHITE or C_BLACK
        knob.BackgroundColor3 = state and C_BLACK or C_WHITE
        knob.Position = state and UDim2.new(1, -21, 0, 3) or UDim2.new(0, 3, 0, 3)
        if lbl then lbl.TextColor3 = state and C_GREEN or C_WHITE end
    end
    upd()
    track.MouseButton1Click:Connect(function()
        state = not state
        upd()
        pcall(callback, state)
    end)
    return row
end
local function addButton(parent, text, desc, cb)
    local row = funcRow(parent, text, desc)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 92, 0, 28)
    b.Position = UDim2.new(1, -100, 0, 8)
    b.BackgroundColor3 = C_BLACK
    b.TextColor3 = C_WHITE
    b.Text = "ativar"
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.ZIndex = 6
    b.Parent = row
    corner(b, 8)
    stroke(b, C_WHITE, 1.5)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return row
end
local function addSlider(parent, text, desc, minv, maxv, default, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 56)
    row.BackgroundTransparency = 1
    row.ZIndex = 4
    row.Parent = parent
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -8, 0, 18)
    l.Position = UDim2.new(0, 2, 0, 1)
    l.BackgroundTransparency = 1
    l.TextColor3 = C_WHITE
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12.5
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.ZIndex = 5
    l.Parent = row
    registerLabel(l, text .. ": " .. tostring(default))
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, -8, 0, 10)
    bg.Position = UDim2.new(0, 2, 0, 40)
    bg.BackgroundColor3 = C_BLACK
    bg.ZIndex = 5
    bg.Parent = row
    corner(bg, 5)
    stroke(bg, C_WHITE, 1)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - minv) / (maxv - minv), 0, 1, 0)
    fill.BackgroundColor3 = C_WHITE
    fill.ZIndex = 6
    fill.Parent = bg
    corner(fill, 5)
    local function set(x)
        local rel = math.clamp((x - bg.AbsolutePosition.X) / math.max(bg.AbsoluteSize.X, 1), 0, 1)
        local val = math.floor(minv + rel * (maxv - minv) + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        l.Text = text .. ": " .. val
        pcall(cb, val)
    end
    bg.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            set(i.Position.X)
            local c, e
            c = UIS.InputChanged:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                    set(inp.Position.X)
                end
            end)
            e = UIS.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    if c then c:Disconnect() end
                    if e then e:Disconnect() end
                end
            end)
        end
    end)
    return row
end

local function ballRoot(b)
    return b and (b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart", true))
end
local function refresh()
    for _, d in pairs(balls) do
        if d.box then
            d.box.CanQuery = State.HitboxBall
            d.box.Size = Vector3.new(CFG.HitboxRadius * 2, CFG.HitboxRadius * 2, CFG.HitboxRadius * 2)
        end
        if d.view then
            d.view.Size = Vector3.new(CFG.HitboxRadius * 2, CFG.HitboxRadius * 2, CFG.HitboxRadius * 2)
        end
        if d.hl then
            d.hl.Enabled = State.HitboxView
        end
    end
end
local function addBall(ball)
    if balls[ball] or not ball:IsDescendantOf(workspace) then return end
    local r = ballRoot(ball)
    if not r then return end
    local box = Instance.new("Part")
    box.Shape = Enum.PartType.Ball
    box.Size = Vector3.new(CFG.HitboxRadius * 2, CFG.HitboxRadius * 2, CFG.HitboxRadius * 2)
    box.CFrame = r.CFrame
    box.Transparency = 1
    box.CanCollide = false
    box.Anchored = true
    box.Parent = ball
    local view = Instance.new("Part")
    view.Shape = Enum.PartType.Ball
    view.Size = box.Size
    view.CFrame = r.CFrame
    view.Color = C_WHITE
    view.Transparency = 0.85
    view.CanCollide = false
    view.Anchored = true
    view.Parent = ball
    local hl = Instance.new("Highlight")
    hl.Adornee = view
    hl.FillTransparency = 1
    hl.OutlineColor = C_WHITE
    hl.OutlineSize = 2
    hl.Enabled = State.HitboxView
    hl.Parent = view
    balls[ball] = {box = box, view = view, hl = hl}
end
local function remBall(b)
    local d = balls[b]
    if not d then return end
    for _, o in pairs(d) do
        pcall(function() o:Destroy() end)
    end
    balls[b] = nil
end
table.insert(conns, CS:GetInstanceAddedSignal("Ball"):Connect(addBall))
table.insert(conns, CS:GetInstanceRemovedSignal("Ball"):Connect(remBall))
for _, b in ipairs(CS:GetTagged("Ball")) do addBall(b) end
table.insert(conns, RunService.RenderStepped:Connect(function()
    for b, d in pairs(balls) do
        local r = ballRoot(b)
        if not r or not b.Parent then
            remBall(b)
        else
            if d.box then d.box.CFrame = r.CFrame end
            if d.view then d.view.CFrame = r.CFrame end
        end
    end
end))

table.insert(conns, RunService.Heartbeat:Connect(function()
    if not State.AirMoveEnabled or not running then return end
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    if hum.FloorMaterial ~= Enum.Material.Air then return end
    local m = hum.MoveDirection
    if m.Magnitude < 0.1 then return end
    local u = Vector3.new(m.X, 0, m.Z).Unit
    local v = hrp.AssemblyLinearVelocity
    local speed = math.max(hum.WalkSpeed, math.sqrt(v.X * v.X + v.Z * v.Z))
    hrp.AssemblyLinearVelocity = Vector3.new(u.X * speed, v.Y, u.Z * speed)
end))

local lastSlide = 0
table.insert(conns, RunService.Heartbeat:Connect(function()
    if not State.AutoSlideEnabled or not running then return end
    if tick() - lastSlide < 5 then return end
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    if hum.FloorMaterial == Enum.Material.Air then return end
    for _, b in ipairs(CS:GetTagged("Ball")) do
        local r = ballRoot(b)
        if r and (r.Position - hrp.Position).Magnitude <= CFG.HitboxRadius + 3 then
            lastSlide = tick()
            VIM:SendKeyEvent(true, Enum.KeyCode.LeftControl, false, game)
            task.wait(0.05)
            VIM:SendKeyEvent(false, Enum.KeyCode.LeftControl, false, game)
            break
        end
    end
end))

if getgenv then
    getgenv().CloudXHubCleanup = function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for b, _ in pairs(balls) do remBall(b) end
    end
end

addTab("menu")
addTab("painel")
addTab("settings")
local pMenu = createPage("menu")
local pPainel = createPage("painel")
local pSettings = createPage("settings")

sectionTitle(pMenu, "menu")
addButton(pMenu, "Discord", "copiar link do servidor", function()
    pcall(function() setclipboard(CFG.DiscordLink) end)
end)

sectionTitle(pPainel, "funcoes do painel")
addToggle(pPainel, "Hitbox Ball", "aumentar area de acerto da bola", false, function(v)
    State.HitboxBall = v
    refresh()
end)
addSlider(pPainel, "Tamanho da Hitbox", "tamanho da hitbox da bola", 4, 25, CFG.HitboxRadius, function(v)
    CFG.HitboxRadius = v
    refresh()
end)
addToggle(pPainel, "Hitbox View", "mostrar hitbox redonda da bola", false, function(v)
    State.HitboxView = v
    refresh()
end)
addToggle(pPainel, "Air-Redirect", "andar no ar controlando direcao", false, function(v)
    State.AirMoveEnabled = v
end)
addToggle(pPainel, "Auto-Slide", "dive automatico ao encostar na bola (1 a cada 5s)", false, function(v)
    State.AutoSlideEnabled = v
end)

sectionTitle(pSettings, "settings")
addLabel(pSettings, "fonte das letras - escolha o estilo do painel inteiro", 12)
local function addFontBtn(parent, labelText, fontName)
    local row = funcRow(parent, labelText, "estilo " .. fontName)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 92, 0, 28)
    b.Position = UDim2.new(1, -100, 0, 8)
    b.BackgroundColor3 = (State.Font == fontName) and C_WHITE or C_BLACK
    b.TextColor3 = (State.Font == fontName) and C_BLACK or C_WHITE
    b.Text = labelText
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.ZIndex = 6
    b.Parent = row
    corner(b, 8)
    stroke(b, C_WHITE, 1.5)
    b.Name = "FontBtn_" .. fontName
    b.MouseButton1Click:Connect(function()
        State.Font = fontName
        for _, e in ipairs(styledLabels) do
            if e.obj and e.obj.Parent then
                e.obj.Text = e.text
                e.obj.Font = FONTS[fontName]
            end
        end
        for _, d in ipairs(parent:GetDescendants()) do
            if d:IsA("TextButton") and d.Name:sub(1, 8) == "FontBtn_" then
                d.BackgroundColor3 = (d == b) and C_WHITE or C_BLACK
                d.TextColor3 = (d == b) and C_BLACK or C_WHITE
            end
        end
    end)
    return b
end
addFontBtn(pSettings, "cute", "cute")
addFontBtn(pSettings, "small", "small")
addFontBtn(pSettings, "block", "block")
addLabel(pSettings, "jogo do painel: Volleyball Legends (VBL) - Roblox", 12)

pages.painel.Visible = true
if tabButtons.painel then tabButtons.painel.TextColor3 = C_WHITE end
        ]==]
    }
}

-- ============================================================
-- CORES
-- ============================================================
local BG        = Color3.fromRGB(8, 8, 8)
local CARD      = Color3.fromRGB(18, 18, 18)
local LINE      = Color3.fromRGB(45, 45, 45)
local GRAY      = Color3.fromRGB(140, 140, 140)
local WHITE     = Color3.fromRGB(245, 245, 245)
local PINK      = Color3.fromRGB(230, 120, 165)
local ERROR     = Color3.fromRGB(230, 90, 90)
local SUCCESS   = Color3.fromRGB(100, 220, 140)

-- ============================================================
-- HELPERS
-- ============================================================
local function criar(classe, props, pai)
    local o = Instance.new(classe)
    for k, v in pairs(props) do
        o[k] = v
    end
    o.Parent = pai
    return o
end

local function corner(o, r)
    criar("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function stroke(o, color, thickness, trans)
    criar("UIStroke", {
        Color = color or LINE,
        Thickness = thickness or 1,
        Transparency = trans or 0
    }, o)
end

local function gradPtoCtoB(o, transparency)
    local g = Instance.new("UIGradient")
    g.Rotation = 0
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(128, 128, 128)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    })
    if transparency then
        g.Transparency = transparency
    end
    g.Parent = o
    return g
end

local function texto(pai, props)
    local padrao = {
        BackgroundTransparency = 1,
        TextColor3 = WHITE,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    }
    for k, v in pairs(props) do
        padrao[k] = v
    end
    return criar("TextLabel", padrao, pai)
end

-- ============================================================
-- REMOVE ANTIGO
-- ============================================================
local antigo = destino:FindFirstChild("BeamSePanel")
if antigo then
    antigo:Destroy()
end

-- ============================================================
-- SCREEN GUI
-- ============================================================
local gui = criar("ScreenGui", {
    Name = "BeamSePanel",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 100
}, destino)

-- ============================================================
-- PAINEL PRINCIPAL
-- ============================================================
local painel = criar("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(860, 520),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
    Active = true,
    ClipsDescendants = true
}, gui)
corner(painel, 16)
stroke(painel, Color3.fromRGB(60, 60, 60), 1, 0.2)

-- ============================================================
-- FUNDO GRADIENTE ANIMADO (Preto -> Cinza -> Branco)
-- ============================================================
local bgFrame = criar("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    ZIndex = 0
}, painel)
corner(bgFrame, 16)
local bgGradient = gradPtoCtoB(bgFrame)
local bgMove = 0
RunService.Heartbeat:Connect(function(dt)
    bgMove = (bgMove + dt * 0.08) % 1
    bgGradient.Offset = Vector2.new(bgMove, 0)
end)

-- Ajuste automático de escala
local escala = criar("UIScale", {}, painel)
local camera = workspace.CurrentCamera
local function ajustar()
    local t = camera.ViewportSize
    escala.Scale = math.min(1, (t.X - 20) / 860, (t.Y - 20) / 520)
end
camera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
ajustar()

-- ============================================================
-- DRAG
-- ============================================================
local dragging, dragStart, startPos = false, nil, nil
painel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = painel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        painel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

-- ============================================================
-- HEADER: BeamSe + Execute
-- ============================================================
local logo = criar("Frame", {
    Size = UDim2.fromOffset(20, 20),
    Position = UDim2.fromOffset(28, 22),
    BackgroundTransparency = 1,
    Rotation = -35
}, painel)

criar("ImageLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Image = "rbxassetid://11760658395",
    ImageColor3 = PINK
}, logo)

texto(painel, {
    Text = "BeamSe",
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    Position = UDim2.fromOffset(60, 14),
    Size = UDim2.fromOffset(200, 22)
})

texto(painel, {
    Text = "Execute",
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = GRAY,
    Position = UDim2.fromOffset(60, 34),
    Size = UDim2.fromOffset(200, 14)
})

-- Avatar circular
local avatar = criar("Frame", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 4),
    Size = UDim2.fromOffset(56, 56),
    BackgroundColor3 = Color3.fromRGB(20, 20, 20),
    BorderSizePixel = 0
}, painel)
corner(avatar, 28)
stroke(avatar, Color3.fromRGB(45, 120, 220), 2, 0)

local avatarImg = criar("ImageLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ZIndex = 2
}, avatar)
corner(avatarImg, 28)

task.spawn(function()
    local ok, content = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if ok and content then
        avatarImg.Image = content
    end
end)

local fechar = criar("TextButton", {
    Text = "x",
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = GRAY,
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -42, 0, 14),
    Size = UDim2.fromOffset(28, 28),
    Active = true
}, painel)

fechar.MouseEnter:Connect(function() fechar.TextColor3 = WHITE end)
fechar.MouseLeave:Connect(function() fechar.TextColor3 = GRAY end)
fechar.Activated:Connect(function() gui:Destroy() end)

-- ============================================================
-- ABAS
-- ============================================================
local abasHolder = criar("ScrollingFrame", {
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(28, 86),
    Size = UDim2.new(1, -56, 0, 46),
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.X,
    ScrollingDirection = Enum.ScrollingDirection.X,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = GRAY
}, painel)

criar("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 18),
    VerticalAlignment = Enum.VerticalAlignment.Center
}, abasHolder)

criar("Frame", {
    BackgroundColor3 = LINE,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(28, 140),
    Size = UDim2.new(1, -56, 0, 1)
}, painel)

-- ============================================================
-- ESQUERDA: ÍCONE + NOME + PLAYING
-- ============================================================
local ladoEsq = criar("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(28, 160),
    Size = UDim2.fromOffset(220, 260)
}, painel)

local jogoIcone = criar("ImageLabel", {
    Size = UDim2.fromOffset(84, 84),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = Color3.fromRGB(25, 25, 25),
    BorderSizePixel = 0,
    Image = "",
    ScaleType = Enum.ScaleType.Crop
}, ladoEsq)
corner(jogoIcone, 12)

local jogoNomeGrande = texto(ladoEsq, {
    Text = "",
    Font = Enum.Font.GothamBold,
    TextSize = 28,
    Position = UDim2.fromOffset(0, 104),
    Size = UDim2.fromOffset(220, 36),
    TextWrapped = true
})

local playingDot = criar("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.fromOffset(0, 160),
    BackgroundColor3 = PINK,
    BorderSizePixel = 0
}, ladoEsq)
corner(playingDot, 3)

texto(ladoEsq, {
    Text = "PLAYING",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = PINK,
    Position = UDim2.fromOffset(12, 152),
    Size = UDim2.fromOffset(120, 20)
})

-- ============================================================
-- DIREITA: CARTÃO
-- ============================================================
local cartao = criar("Frame", {
    BackgroundColor3 = CARD,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(280, 156),
    Size = UDim2.new(1, -308, 0, 190)
}, painel)
corner(cartao, 12)
stroke(cartao, Color3.fromRGB(35, 35, 35), 1, 0.2)

local jogoTag = texto(cartao, {
    Text = "PVP",
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = PINK,
    TextXAlignment = Enum.TextXAlignment.Right,
    Position = UDim2.new(1, -70, 0, 14),
    Size = UDim2.fromOffset(56, 18)
})

local jogoTitulo = texto(cartao, {
    Text = "",
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    Position = UDim2.fromOffset(20, 62),
    Size = UDim2.new(1, -40, 0, 26)
})

criar("Frame", {
    BackgroundColor3 = PINK,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(20, 92),
    Size = UDim2.fromOffset(30, 2)
}, cartao)

local jogoDesc = texto(cartao, {
    Text = "",
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextColor3 = GRAY,
    TextWrapped = true,
    Position = UDim2.fromOffset(20, 104),
    Size = UDim2.new(1, -40, 0, 70)
})

-- ============================================================
-- RODAPÉ
-- ============================================================
criar("Frame", {
    BackgroundColor3 = LINE,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(28, 362),
    Size = UDim2.new(1, -56, 0, 1)
}, painel)

local avisoLabel = texto(painel, {
    Text = "",
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = PINK,
    TextXAlignment = Enum.TextXAlignment.Center,
    Position = UDim2.new(0, 28, 0, 380),
    Size = UDim2.new(1, -56, 0, 24)
})

local launchBtn = criar("TextButton", {
    Text = "Launch",
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = BG,
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 1, -48),
    Size = UDim2.fromOffset(220, 46),
    AutoButtonColor = false,
    Active = true
}, painel)
corner(launchBtn, 10)
gradPtoCtoB(launchBtn, NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.45),
    NumberSequenceKeypoint.new(0.5, 0.1),
    NumberSequenceKeypoint.new(1, 0),
}))

-- ============================================================
-- SELEÇÃO
-- ============================================================
local selecionado = nil
local abasBotoes = {}

local function selecionar(i)
    selecionado = JOGOS[i]
    jogoIcone.Image = selecionado.img
    jogoNomeGrande.Text = selecionado.nome
    jogoTitulo.Text = selecionado.nome
    jogoTag.Text = selecionado.tag
    jogoDesc.Text = selecionado.desc
    avisoLabel.Text = ""

    for idx, b in ipairs(abasBotoes) do
        local ativo = (idx == i)
        b.nome.TextColor3 = ativo and WHITE or GRAY
        TweenService:Create(b.barra, TweenInfo.new(0.15), {
            BackgroundTransparency = ativo and 0 or 1
        }):Play()
    end
end

for i, jogo in ipairs(JOGOS) do
    local aba = criar("TextButton", {
        Text = "",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(160, 42),
        Active = true
    }, abasHolder)

    local icone = criar("ImageLabel", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.fromOffset(0, 9),
        BackgroundTransparency = 1,
        Image = jogo.img,
        ScaleType = Enum.ScaleType.Crop
    }, aba)
    corner(icone, 5)

    local nome = texto(aba, {
        Text = jogo.nome,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        Position = UDim2.fromOffset(32, 0),
        Size = UDim2.new(1, -32, 1, 0)
    })

    local barra = criar("Frame", {
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -2),
        Size = UDim2.new(1, 0, 0, 2)
    }, aba)

    abasBotoes[i] = { nome = nome, barra = barra }
    aba.Activated:Connect(function() selecionar(i) end)
end

selecionar(1)

-- ============================================================
-- EXECUÇÃO
-- ============================================================
local executando = false

launchBtn.Activated:Connect(function()
    if executando or not selecionado then return end
    executando = true
    launchBtn.Text = "Loading..."
    avisoLabel.TextColor3 = GRAY
    avisoLabel.Text = "Loading..."

    task.wait(0.1)

    local sucesso, erro = pcall(function()
        if selecionado.inline and selecionado.code then
            loadstring(selecionado.code)()
        else
            local src = httpGet(selecionado.url)
            if not src then
                error("Falha ao baixar script")
            end
            loadstring(src)()
        end
    end)

    executando = false
    launchBtn.Text = "Launch"

    if sucesso then
        avisoLabel.Text = "Loaded!"
        avisoLabel.TextColor3 = SUCCESS
        task.wait(0.8)
        gui:Destroy()
    else
        avisoLabel.Text = tostring(erro)
        avisoLabel.TextColor3 = ERROR
        warn("[BeamSe] Erro: " .. tostring(erro))
    end
end)