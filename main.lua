-- language: Lua (Luau), file: FINIX_v5.lua
-- target: UzbekHaven RP, PlaceId 71799264515644
-- parol: | tillar: EN, AR, UZ, RU

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InsertService = game:GetService("InsertService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local PASSWORD = "FINIX2027"
local RADIO_ASSET_ID = 137459622530556

-- ================= LOCALE =================
local LANGS = {
    EN = {
        title="FINIX", pass_ph="Password...", login="Login", wrong="Wrong password",
        break_gp="BREAK GAMEPASS", radio="GET RADIO", esp_tp="ESP & TELEPORT",
        players_list="PLAYERS", close="Close", esp_on="ESP: ON", esp_off="ESP: OFF",
        radio_exists="Radio already exists", radio_cloned="Radio cloned", radio_loaded="Radio loaded",
        radio_failed="Could not load radio"
    },
    AR = {
        title="فينيكس", pass_ph="كلمة المرور...", login="دخول", wrong="كلمة مرور خاطئة",
        break_gp="اختراق جيم باس", radio="احصل على الراديو", esp_tp="ESP & انتقال",
        players_list="اللاعبون", close="إغلاق", esp_on="ESP: مفعل", esp_off="ESP: معطل",
        radio_exists="الراديو موجود مسبقاً", radio_cloned="تم نسخ الراديو", radio_loaded="تم تحميل الراديو",
        radio_failed="تعذر تحميل الراديو"
    },
    UZ = {
        title="FINIX", pass_ph="Parol...", login="Kirish", wrong="Parol xato",
        break_gp="GAMEPASSNI BUZISH", radio="RADIONI OLISH", esp_tp="ESP & TELEPORT",
        players_list="O'YINCHILAR", close="Yopish", esp_on="ESP: YONDI", esp_off="ESP: O'CHDI",
        radio_exists="Radio allaqachon bor", radio_cloned="Radio nusxalandi", radio_loaded="Radio yuklandi",
        radio_failed="Radioni yuklab bo'lmadi"
    },
    RU = {
        title="ФИНИКС", pass_ph="Пароль...", login="Войти", wrong="Неверный пароль",
        break_gp="ВЗЛОМ ГЕЙМПАССА", radio="ПОЛУЧИТЬ РАДИО", esp_tp="ESP & ТЕЛЕПОРТ",
        players_list="ИГРОКИ", close="Закрыть", esp_on="ESP: ВКЛ", esp_off="ESP: ВЫКЛ",
        radio_exists="Радио уже есть", radio_cloned="Радио скопировано", radio_loaded="Радио загружено",
        radio_failed="Не удалось загрузить радио"
    }
}

local currentLang = "UZ"
local locale_list = {}

local function t(key) return (LANGS[currentLang] and LANGS[currentLang][key]) or key end
local function reg(obj, key)
    table.insert(locale_list, {obj=obj, key=key})
    obj.Text = t(key)
end
local function apply_lang()
    for _, e in ipairs(locale_list) do
        pcall(function() 
            if e.placeholder then e.obj.PlaceholderText = t(e.key)
            else e.obj.Text = t(e.key) end
        end)
    end
end

-- ================= NOTIFICATION (O'CHIRILGAN) =================
local function show_notification(message, is_error)
    return
end

-- ================= SPOOF FUNCS =================
local function spoof_buy_ui()
    local containers = {LocalPlayer:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}
    for _, c in pairs(containers) do
        if not c then continue end
        for _, obj in pairs(c:GetDescendants()) do
            if (obj:IsA("TextButton") or obj:IsA("TextLabel")) and string.find(obj.Text, "Buy") then
                obj.Text = "Owned"
                obj.BackgroundColor3 = Color3.fromRGB(200, 200, 220)
                obj.TextColor3 = Color3.fromRGB(50, 50, 50)
            end
        end
    end
end

local function hook_gift_ui()
    local containers = {LocalPlayer:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}
    for _, c in pairs(containers) do
        if not c then continue end
        for _, obj in pairs(c:GetDescendants()) do
            if (obj:IsA("TextButton") or obj:IsA("ImageButton")) and not obj:GetAttribute("GiftSpoofed") then
                local is_gift = false
                if obj:IsA("TextButton") and string.find(string.lower(obj.Text), "gift") then is_gift = true end
                for _, ch in pairs(obj:GetDescendants()) do
                    if ch:IsA("TextLabel") and string.find(string.lower(ch.Text), "gift") then is_gift = true end
                end
                if is_gift then
                    obj:SetAttribute("GiftSpoofed", true)
                    obj.Activated:Connect(function() show_notification(t("gift_popup"), true) end)
                end
            end
        end
    end
end

local function hook_owned_ui()
    local containers = {LocalPlayer:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}
    for _, c in pairs(containers) do
        if not c then continue end
        for _, obj in pairs(c:GetDescendants()) do
            if (obj:IsA("TextButton") or obj:IsA("ImageButton")) and not obj:GetAttribute("OwnedSpoofed") then
                local is_owned = false
                if obj:IsA("TextButton") and string.find(string.lower(obj.Text), "owned") then is_owned = true end
                for _, ch in pairs(obj:GetDescendants()) do
                    if ch:IsA("TextLabel") and string.find(string.lower(ch.Text), "owned") then is_owned = true end
                end
                if is_owned then
                    obj:SetAttribute("OwnedSpoofed", true)
                    obj.Activated:Connect(function() show_notification(t("owned_popup"), false) end)
                end
            end
        end
    end
end

local function block_gift_remote()
    local GiftNet = ReplicatedStorage:FindFirstChild("UHGiftNet")
    if not GiftNet then return end
    local GiftRequest = GiftNet:FindFirstChild("Request")
    if not GiftRequest then return end
    local mt = getrawmetatable(game)
    local old = mt.__namecall
    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(self, ...)
        if getnamecallmethod() == "InvokeServer" and self == GiftRequest then
            return false
        end
        return old(self, ...)
    end)
    setreadonly(mt, true)
end

local function give_radio()
    local backpack = LocalPlayer:WaitForChild("Backpack")
    if backpack:FindFirstChild("Radio") then show_notification(t("radio_exists"), false) return end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local r = p.Character:FindFirstChild("Radio") or (p:FindFirstChild("Backpack") and p.Backpack:FindFirstChild("Radio"))
            if r then r:Clone().Parent = backpack; show_notification(t("radio_cloned"), false) return end
        end
    end
    local ok, model = pcall(function() return InsertService:LoadAsset(RADIO_ASSET_ID) end)
    if ok and model then
        local tool = model:FindFirstChildWhichIsA("Tool") or model:FindFirstChild("Radio")
        if tool then tool.Parent = backpack; show_notification(t("radio_loaded"), false)
        else
            local part = model:FindFirstChildWhichIsA("BasePart")
            if part then
                local tl = Instance.new("Tool"); tl.Name = "Radio"
                part.Parent = tl; tl.Parent = backpack
                show_notification(t("radio_loaded"), false)
            else show_notification(t("radio_failed"), true) end
        end
        model:Destroy()
    else show_notification(t("radio_failed"), true) end
end

-- ================= ESP & TP FUNCS =================
local esp_enabled = false
local esp_highlights = {}

local function update_esp()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            if esp_enabled then
                if not esp_highlights[p] or not esp_highlights[p].Parent then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(255, 50, 50)
                    h.OutlineColor = Color3.fromRGB(255, 255, 255)
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.Parent = p.Character
                    esp_highlights[p] = h
                end
            else
                if esp_highlights[p] then
                    esp_highlights[p]:Destroy()
                    esp_highlights[p] = nil
                end
            end
        end
    end
end

local function teleport_to_player(target)
    if target.Character and target.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
    end
end

-- ================= UTIL =================
local function make_draggable(frame, handle)
    local dragging, startPos, startInput
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; startInput = input.Position; startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startInput
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function make_resizable(frame, handle, minW, minH)
    local resizing, startSize, startInput
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing = true; startInput = input.Position; startSize = frame.Size
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startInput
            frame.Size = UDim2.new(0, math.max(minW, startSize.X.Offset + d.X), 0, math.max(minH, startSize.Y.Offset + d.Y))
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing = false
        end
    end)
end

-- ================= GUI BUILD =================
local ORIGINAL_SIZE = UDim2.new(0, 250, 0, 360)
local ORIGINAL_POS  = UDim2.new(0.5, -125, 0.5, -180)

local function open_gui()
    locale_list = {}

    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local old = playerGui:FindFirstChild("FINIX_Main")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "FINIX_Main"; gui.ResetOnSpawn = false; gui.DisplayOrder = 999
    gui.Parent = playerGui

    -- MAIN FRAME
    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = ORIGINAL_SIZE
    main.Position = ORIGINAL_POS
    main.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
    main.BackgroundTransparency = 0.15
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 90, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 80, 220))
    })
    grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.7),
        NumberSequenceKeypoint.new(1, 0.9)
    })
    grad.Rotation = 120
    grad.Parent = main

    local stroke = Instance.new("UIStroke", main)
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.7
    stroke.Thickness = 1.5

    -- TOP BAR
    local topbar = Instance.new("Frame")
    topbar.Name = "TopBar"
    topbar.Size = UDim2.new(1, 0, 0, 30)
    topbar.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
    topbar.BackgroundTransparency = 0.4
    topbar.BorderSizePixel = 0
    topbar.Parent = main

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -80, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextColor3 = Color3.fromRGB(255,255,255)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = topbar
    reg(title, "title")

    local function windowBtn(text, xOff, color, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 22, 0, 22)
        b.Position = UDim2.new(1, xOff, 0.5, -11)
        b.BackgroundColor3 = color
        b.BackgroundTransparency = 0.25
        b.TextColor3 = Color3.fromRGB(255,255,255)
        b.Font = Enum.Font.GothamBold; b.TextSize = 14
        b.Text = text; b.Parent = topbar
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
        b.MouseButton1Click:Connect(callback)
        return b
    end

    local minimized = false
    local preMinSize, preMinPos

    windowBtn("−", -76, Color3.fromRGB(200, 160, 40), function()
        if not minimized then
            preMinSize = main.Size; preMinPos = main.Position
            if main:FindFirstChild("Content") then main.Content.Visible = false end
            if main:FindFirstChild("LangRow") then main.LangRow.Visible = false end
            if main:FindFirstChild("ResizeHandle") then main.ResizeHandle.Visible = false end
            main.Size = UDim2.new(0, 140, 0, 30)
            minimized = true
        else
            if main:FindFirstChild("Content") then main.Content.Visible = true end
            if main:FindFirstChild("LangRow") then main.LangRow.Visible = true end
            if main:FindFirstChild("ResizeHandle") then main.ResizeHandle.Visible = true end
            main.Size = preMinSize or ORIGINAL_SIZE
            main.Position = preMinPos or ORIGINAL_POS
            minimized = false
        end
    end)

    windowBtn("↺", -50, Color3.fromRGB(60, 60, 80), function()
        main.Size = ORIGINAL_SIZE
        main.Position = ORIGINAL_POS
        minimized = false
        if main:FindFirstChild("Content") then main.Content.Visible = true end
        if main:FindFirstChild("LangRow") then main.LangRow.Visible = true end
        if main:FindFirstChild("ResizeHandle") then main.ResizeHandle.Visible = true end
    end)

    windowBtn("×", -24, Color3.fromRGB(220, 60, 70), function()
        gui:Destroy()
        local pg = LocalPlayer:WaitForChild("PlayerGui")
        if pg:FindFirstChild("FINIX_Reopen") then return end
        local rg = Instance.new("ScreenGui")
        rg.Name = "FINIX_Reopen"; rg.ResetOnSpawn = false; rg.DisplayOrder = 999
        rg.Parent = pg
        local pill = Instance.new("TextButton")
        pill.Size = UDim2.new(0, 40, 0, 40)
        pill.Position = UDim2.new(1, -50, 0, 50)
        pill.BackgroundColor3 = Color3.fromRGB(90, 70, 200)
        pill.BackgroundTransparency = 0.15
        pill.Text = "F"; pill.TextColor3 = Color3.fromRGB(255,255,255)
        pill.Font = Enum.Font.GothamBold; pill.TextSize = 18
        pill.Parent = rg
        Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
        local ps = Instance.new("UIStroke", pill)
        ps.Color = Color3.fromRGB(255,255,255); ps.Transparency = 0.6
        pill.MouseButton1Click:Connect(function()
            rg:Destroy()
            open_gui()
        end)
    end)

    make_draggable(main, topbar)

    -- TIL TANLASH
    local langRow = Instance.new("Frame")
    langRow.Name = "LangRow"
    langRow.Size = UDim2.new(1, -16, 0, 22)
    langRow.Position = UDim2.new(0, 8, 0, 36)
    langRow.BackgroundTransparency = 1
    langRow.Parent = main

    local langCodes = {"EN", "AR", "UZ", "RU"}
    for i, code in ipairs(langCodes) do
        local lb = Instance.new("TextButton")
        lb.Size = UDim2.new(0.25, -4, 1, 0)
        lb.Position = UDim2.new((i-1)*0.25, 2, 0, 0)
        lb.BackgroundColor3 = code == currentLang and Color3.fromRGB(120, 90, 255) or Color3.fromRGB(45, 45, 60)
        lb.BackgroundTransparency = code == currentLang and 0.1 or 0.4
        lb.Text = code; lb.TextColor3 = Color3.fromRGB(255,255,255)
        lb.Font = Enum.Font.GothamBold; lb.TextSize = 11
        lb.Parent = langRow
        Instance.new("UICorner", lb).CornerRadius = UDim.new(0, 4)
        lb.MouseButton1Click:Connect(function()
            currentLang = code
            for _, sib in ipairs(langRow:GetChildren()) do
                if sib:IsA("TextButton") then
                    local active = (sib.Text == currentLang)
                    sib.BackgroundColor3 = active and Color3.fromRGB(120, 90, 255) or Color3.fromRGB(45, 45, 60)
                    sib.BackgroundTransparency = active and 0.1 or 0.4
                end
            end
            apply_lang()
        end)
    end

    -- KONTENT
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, -16, 1, -66)
    content.Position = UDim2.new(0, 8, 0, 62)
    content.BackgroundTransparency = 1
    content.Parent = main

    -- PAROL EKRANI
    local loginView = Instance.new("Frame")
    loginView.Size = UDim2.new(1, 0, 1, 0)
    loginView.BackgroundTransparency = 1
    loginView.Parent = content

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 34)
    box.Position = UDim2.new(0, 0, 0, 40)
    box.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
    box.BackgroundTransparency = 0.2
    box.TextColor3 = Color3.fromRGB(255,255,255)
    box.Font = Enum.Font.Gotham; box.TextSize = 13
    box.Text = ""; box.PlaceholderColor3 = Color3.fromRGB(150,150,170)
    box.Parent = loginView
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    box.PlaceholderText = t("pass_ph")
    table.insert(locale_list, {obj=box, key="pass_ph", placeholder=true})

    local loginBtn = Instance.new("TextButton")
    loginBtn.Size = UDim2.new(1, 0, 0, 34)
    loginBtn.Position = UDim2.new(0, 0, 0, 84)
    loginBtn.BackgroundColor3 = Color3.fromRGB(120, 90, 255)
    loginBtn.BackgroundTransparency = 0.15
    loginBtn.TextColor3 = Color3.fromRGB(255,255,255)
    loginBtn.Font = Enum.Font.GothamBold; loginBtn.TextSize = 13
    loginBtn.Parent = loginView
    Instance.new("UICorner", loginBtn).CornerRadius = UDim.new(0, 6)
    reg(loginBtn, "login")

    -- ASOSIY PANEL
    local panelView = Instance.new("Frame")
    panelView.Size = UDim2.new(1, 0, 1, 0)
    panelView.BackgroundTransparency = 1
    panelView.Visible = false
    panelView.Parent = content

    loginBtn.MouseButton1Click:Connect(function()
        if box.Text == PASSWORD then
            loginView.Visible = false
            panelView.Visible = true

            local function panelBtn(key, y, cb)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 38)
                b.Position = UDim2.new(0, 0, 0, y)
                b.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
                b.BackgroundTransparency = 0.25
                b.TextColor3 = Color3.fromRGB(255,255,255)
                b.Font = Enum.Font.GothamBold; b.TextSize = 13
                b.Parent = panelView
                Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
                reg(b, key)
                b.MouseButton1Click:Connect(cb)
                return b
            end

            -- 1. GAMEPASSNI BUZISH
            panelBtn("break_gp", 10, function()
                block_gift_remote()
                spoof_buy_ui()
                hook_gift_ui()
                hook_owned_ui()
                task.spawn(function()
                    while task.wait(1) do
                                                pcall(spoof_buy_ui)
                        pcall(hook_gift_ui)
                        pcall(hook_owned_ui)
                    end
                end)
            end)

            -- 2. RADIONI OLISH
            panelBtn("radio", 58, give_radio)

            -- 3. ESP & TP
            local espBtn = panelBtn("esp_tp", 106, function() end)
            
            -- O'yinchilar ro'yxati oynasi
            local playerListFrame = Instance.new("Frame")
            playerListFrame.Name = "PlayerListFrame"
            playerListFrame.Size = UDim2.new(0, 200, 0, 240)
            playerListFrame.Position = UDim2.new(0.5, -100, 0.5, -120)
            playerListFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
            playerListFrame.BackgroundTransparency = 0.1
            playerListFrame.BorderSizePixel = 0
            playerListFrame.Visible = false
            playerListFrame.Parent = gui
            Instance.new("UICorner", playerListFrame).CornerRadius = UDim.new(0, 10)

            local plTitle = Instance.new("TextLabel")
            plTitle.Size = UDim2.new(1, -30, 0, 30)
            plTitle.Position = UDim2.new(0, 10, 0, 0)
            plTitle.BackgroundTransparency = 1
            plTitle.Font = Enum.Font.GothamBold
            plTitle.TextSize = 14
            plTitle.TextColor3 = Color3.fromRGB(255,255,255)
            plTitle.TextXAlignment = Enum.TextXAlignment.Left
            plTitle.Parent = playerListFrame
            reg(plTitle, "players_list")

            local closeListBtn = Instance.new("TextButton")
            closeListBtn.Size = UDim2.new(0, 24, 0, 24)
            closeListBtn.Position = UDim2.new(1, -30, 0, 3)
            closeListBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 70)
            closeListBtn.Text = "×"
            closeListBtn.TextColor3 = Color3.fromRGB(255,255,255)
            closeListBtn.Font = Enum.Font.GothamBold
            closeListBtn.TextSize = 14
            closeListBtn.Parent = playerListFrame
            Instance.new("UICorner", closeListBtn).CornerRadius = UDim.new(0, 5)
            closeListBtn.MouseButton1Click:Connect(function()
                playerListFrame.Visible = false
            end)

            local scroll = Instance.new("ScrollingFrame")
            scroll.Size = UDim2.new(1, -20, 1, -40)
            scroll.Position = UDim2.new(0, 10, 0, 35)
            scroll.BackgroundTransparency = 1
            scroll.BorderSizePixel = 0
            scroll.ScrollBarThickness = 4
            scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
            scroll.Parent = playerListFrame

            local listLayout = Instance.new("UIListLayout")
            listLayout.SortOrder = Enum.SortOrder.LayoutOrder
            listLayout.Padding = UDim.new(0, 4)
            listLayout.Parent = scroll

            local function refresh_player_list()
                for _, child in pairs(scroll:GetChildren()) do
                    if child:IsA("TextButton") then child:Destroy() end
                end
                
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        local pBtn = Instance.new("TextButton")
                        pBtn.Size = UDim2.new(1, 0, 0, 28)
                        pBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
                        pBtn.TextColor3 = Color3.fromRGB(255,255,255)
                        pBtn.Font = Enum.Font.Gotham
                        pBtn.TextSize = 12
                        pBtn.Text = p.Name
                        pBtn.Parent = scroll
                        Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 4)
                        
                        pBtn.MouseButton1Click:Connect(function()
                            teleport_to_player(p)
                        end)
                    end
                end
                scroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y)
            end

            espBtn.MouseButton1Click:Connect(function()
                esp_enabled = not esp_enabled
                if esp_enabled then
                    espBtn.Text = t("esp_on")
                    playerListFrame.Visible = true
                    refresh_player_list()
                    update_esp()
                else
                    espBtn.Text = t("esp_off")
                    playerListFrame.Visible = false
                    update_esp()
                end
            end)

            task.spawn(function()
                while task.wait(1) do
                    if esp_enabled then
                        update_esp()
                        if playerListFrame.Visible then
                            refresh_player_list()
                        end
                    end
                end
            end)

        else
            box.Text = ""
            box.PlaceholderText = t("wrong")
            task.delay(2, function()
                box.PlaceholderText = t("pass_ph")
            end)
        end
    end)

    -- RESIZE HANDLE
    local handle = Instance.new("TextButton")
    handle.Name = "ResizeHandle"
    handle.Size = UDim2.new(0, 16, 0, 16)
    handle.Position = UDim2.new(1, -18, 1, -18)
    handle.BackgroundColor3 = Color3.fromRGB(255,255,255)
    handle.BackgroundTransparency = 0.7
    handle.Text = "◢"; handle.TextColor3 = Color3.fromRGB(255,255,255)
    handle.TextSize = 10; handle.Font = Enum.Font.GothamBold
    handle.Parent = main
    Instance.new("UICorner", handle).CornerRadius = UDim.new(0, 3)
    make_resizable(main, handle, 200, 200)
end

open_gui()
