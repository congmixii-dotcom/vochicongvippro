-- VÕ CHÍ CÔNG VIP PRO - Draco (giao diện đen, nhỏ, có nút ẩn)
-- Shop: https://linkbio.co/vochicong
-- Phần chức năng Draco là script của khoamobile111977, khóa đúng bản 31/05/2026 nên không tự đổi code.

local GOC = "https://raw.githubusercontent.com/khoamobile111977/lua/7267b9cff424ad9fbc9e88c9386d4ef96be1ba53/allinonedraconewui.lua"
local CO_BANG = 1 -- cỡ bảng lớn, 1 là to như bản gốc
local TOC_DO_BAY = 190 -- bản gốc là 300
local CO_CHU = 20    -- cỡ chữ của ô nhỏ khi ẩn
local TANG = 2000000000 -- nằm trên mọi menu của game (bảng kỹ năng, túi đồ...)

if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
while not Players.LocalPlayer do task.wait() end
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local env = getgenv()

-- Chạy lại script thì dọn bảng cũ
for _, ten in ipairs({ "DracoMinimalUI", "VoChiCongDraco" }) do
    local cu = playerGui:FindFirstChild(ten)
    if cu then cu:Destroy() end
end

local ok, code = pcall(function() return game:HttpGet(GOC) end)
if not ok or type(code) ~= "string" then
    warn("[Võ Chí Công] Không tải được phần Draco:", code)
    return
end

-- Đổi chữ trong code gốc, thay đúng từng chữ chứ không dùng mẫu
local function thay(cu, moi)
    local kq, viTri = {}, 1
    while true do
        local a, b = string.find(code, cu, viTri, true)
        if not a then break end
        table.insert(kq, string.sub(code, viTri, a - 1))
        table.insert(kq, moi)
        viTri = b + 1
    end
    table.insert(kq, string.sub(code, viTri))
    code = table.concat(kq)
end

thay("Color3.fromRGB(15, 15, 20)", "Color3.fromRGB(0, 0, 0)")
thay("Color3.fromRGB(25, 25, 35)", "Color3.fromRGB(18, 18, 18)")
thay("Color3.fromRGB(99, 102, 241)", "Color3.fromRGB(75, 75, 75)")
thay("Color3.fromRGB(45, 45, 60)", "Color3.fromRGB(50, 50, 50)")
thay("mainFrame.Visible = uiVisible", "uiVisible = getgenv().VoChiCongDracoDoi()") -- phím Alt cũng thu nhỏ

-- Phần bay: bay thẳng, đều một tốc độ, không nhảy vọt lên trời như bản gốc
thay("if DistanceToPos <= 100 then", "if getgenv().VoChiCongGan(MyCFrame, Pos, DistanceToPos) then")
thay("if Portal and DistanceToPos > distbyp", "if not getgenv().VoChiCongBayThang and Portal and DistanceToPos > distbyp")
thay("local Speed = 300", "do return getgenv().VoChiCongBay(Pos, hrp, hum, disableDracoNoClip) end local Speed = 300")
thay("TP1(CFrame.new(5814.42724609375, 1208.3267822265625, 884.5785522460938))",
    "getgenv().VoChiCongBayThang = true TP1(CFrame.new(5814.42724609375, 1208.3267822265625, 884.5785522460938)) getgenv().VoChiCongBayThang = false")

if env.VoChiCongDungBay then env.VoChiCongDungBay() end -- chạy lại script thì dừng chuyến bay cũ
env.VoChiCongBayThang = false
local chuyen -- chuyến đang bay, mỗi lúc chỉ có 1

local function dungBay()
    if chuyen then
        chuyen.noi:Disconnect()
        chuyen = nil
    end
end
env.VoChiCongDungBay = dungBay

-- Tới nơi chưa? Khu bàn trade giữ cách cũ (gần 100 thì vào ghế luôn), chỗ khác bay tới sát mới dừng
env.VoChiCongGan = function(tu, den, cachNgang)
    local gan
    if den.X < -12000 then
        gan = cachNgang <= 100
    else
        gan = (tu.Position - den.Position).Magnitude <= 5
    end
    if gan then dungBay() end
    return gan
end

env.VoChiCongBay = function(den, hrp, hum, tatXuyen)
    local main = env.Main
    if chuyen and chuyen.hrp == hrp and (chuyen.den.Position - den.Position).Magnitude < 1 then
        return true -- đang bay tới đúng chỗ này rồi
    end
    dungBay()
    if hum.Sit and den.X >= -12000 then hum.Sit = false end

    local c = { hrp = hrp, den = den }
    local function xong()
        if chuyen ~= c then return end
        dungBay()
        main.IsMoving = false
        main.CurrentTween = nil
        env.DracoNoClip = false
        tatXuyen()
    end
    c.Cancel = function() xong() end

    local viTri = hrp.Position
    c.noi = game:GetService("RunService").Heartbeat:Connect(function(dt)
        if not hrp.Parent or hum.Health <= 0 then xong() return end
        -- Game kéo lại thì bay tiếp từ chỗ bị kéo, không giằng co
        if (hrp.Position - viTri).Magnitude > 20 then viTri = hrp.Position end
        local con = den.Position - viTri
        local buoc = TOC_DO_BAY * math.min(dt, 0.05) -- máy lag cũng không nhảy cóc
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        if con.Magnitude <= buoc then
            hrp.CFrame = den
            xong()
            return
        end
        viTri = viTri + con.Unit * buoc
        local ngang = Vector3.new(con.X, 0, con.Z)
        if ngang.Magnitude > 1 then
            hrp.CFrame = CFrame.lookAt(viTri, viTri + ngang)
        else
            hrp.CFrame = CFrame.new(viTri) * hrp.CFrame.Rotation
        end
    end)
    chuyen = c
    main.IsMoving = true
    main.CurrentTween = c
    return true
end

thay("button.TextSize = 11", "button.TextSize = 14")
thay("tab.TextSize = 10", "tab.TextSize = 11")

-- Bảng Info: tim Levi, vảy Levi, mastery kiếm rồng và súng rồng, 4 ô cuộn enchant
thay('createInfoLabel("Dojo Belt: 0")', 'createInfoLabel("Tim Levi: ...")')
thay('createInfoLabel("Dragon Egg: 0")', 'createInfoLabel("Vảy Levi: ...")')
thay('createInfoLabel("Dragon Scale: 0")', 'createInfoLabel("Kiếm rồng: ...")')
thay('createInfoLabel("Blaze Ember: 0")', 'createInfoLabel("Súng rồng: ...")')
thay('infoContent[5] = createInfoLabel("Dinosaur Bones: 0")', 'infoContent[5] = getgenv().VoChiCongDracoCuon(contentFrame)')
thay('infoContent[1].Text = "Dojo Belt: " .. getDojoBeltCount()', 'getgenv().VoChiCongDracoInfo(infoContent)')
thay('infoContent[2].Text = "Dragon Egg: " .. getItemCount("Dragon Egg")', '')
thay('infoContent[3].Text = "Dragon Scale: " .. getItemCount("Dragon Scale")', '')
thay('infoContent[4].Text = "Blaze Ember: " .. getItemCount("Blaze Ember")', '')
thay('infoContent[5].Text = "Dinosaor Bones: " .. getItemCount("Dinosaur Bones")', '')

-- Thêm tab Enchant, bỏ tab bàn trade. Bề ngang đủ cho cả chữ game tự dịch (Thông Tin, Phù Phép)
thay('tab.Size = UDim2.new(0, 52, 0, 26)', 'tab.Size = UDim2.new(0, ({ info = 60, craft = 50, draco = 42, enchant = 58 })[name] or 0, 0, 26)')
thay('tabLayout.Padding = UDim.new(0, 4)', 'tabLayout.Padding = UDim.new(0, 3)')
thay('local chairTab = createTab("chair", "Chair", 4)', 'local chairTab = createTab("chair", "Chair", 4) chairTab.Visible = false getgenv().VoChiCongEnchant.tab = createTab("enchant", "Enchant", 5)')
thay('local currentTab = "info"', 'getgenv().VoChiCongEnchant.tao(contentFrame) local currentTab = "info"')
thay('{infoContent, craftContent, dracoContent, chairContent}', '{infoContent, craftContent, dracoContent, chairContent, getgenv().VoChiCongEnchant.noi}')
thay('    infoTab.BackgroundColor3 = COLORS.bgSecondary', [[    local eTab = getgenv().VoChiCongEnchant.tab
    eTab.BackgroundColor3 = COLORS.bgSecondary
    eTab.BackgroundTransparency = 0.4
    eTab.TextColor3 = COLORS.textDim
    infoTab.BackgroundColor3 = COLORS.bgSecondary]])
thay('elseif tabName == "chair" then', [[elseif tabName == "enchant" then
        eTab.BackgroundColor3 = COLORS.accent
        eTab.BackgroundTransparency = 0.2
        eTab.TextColor3 = COLORS.text
        getgenv().VoChiCongEnchant.mo()
    elseif tabName == "chair" then]])
thay('chairTab.MouseButton1Click:Connect(function() switchTab("chair") end)', 'getgenv().VoChiCongEnchant.tab.MouseButton1Click:Connect(function() switchTab("enchant") end)')
thay('switchTab("chair")', '') -- auto trade không tự nhảy qua tab bàn nữa
thay('Belt3StatusLabel.Visible = true', '')

local WIKI ="https://static.wikia.nocookie.net/roblox-blox-piece/images/"
local MUC = {
    { ten = "Tim Levi", mon = "Leviathan Heart", hinh = "💙", file = "vcc-tim-levi.png",
        link = WIKI .. "e/ed/Leviathan_Heart.png/revision/latest?cb=20231026233359&format=original" },
    { ten = "Vảy Levi", mon = "Leviathan Scale", hinh = "💧", file = "vcc-vay-levi.png",
        link = WIKI .. "c/c3/Leviathan_Scale.png/revision/latest?cb=20231026233324&format=original" },
    { ten = "Kiếm rồng", mon = "Dragonheart", vuKhi = true, hinh = "🗡️", anh = "rbxassetid://123343725047424" },
    { ten = "Súng rồng", mon = "Dragonstorm", vuKhi = true, hinh = "🔫", anh = "rbxassetid://79928864861207" },
}

-- Cuộn enchant trong túi: 4 ô, hàng trên common + rare, hàng dưới legend + mythical
local NHO = "/revision/latest/scale-to-width-down/120?format=original"
local CUON = {
    { ten = "Common", mon = "Common Scroll", hinh = "📜", file = "vcc-cuon-common.png",
        link = WIKI .. "0/06/Common_Scroll.png" .. NHO, mau = Color3.fromRGB(170, 170, 170) },
    { ten = "Rare", mon = "Rare Scroll", hinh = "📜", file = "vcc-cuon-rare.png",
        link = WIKI .. "3/36/Rare_Scroll.png" .. NHO, mau = Color3.fromRGB(80, 140, 255) },
    { ten = "Legend", mon = "Legendary Scroll", hinh = "📜", file = "vcc-cuon-legendary.png",
        link = WIKI .. "d/d1/Legendary_Scroll.png" .. NHO, mau = Color3.fromRGB(215, 70, 235) },
    { ten = "Mythical", mon = "Mythical Scroll", hinh = "📜", file = "vcc-cuon-mythical.png",
        link = WIKI .. "e/e1/Mythical_Scroll.png" .. NHO, mau = Color3.fromRGB(240, 60, 60) },
}
local CAN_DOC = {} -- mọi món cần tìm trong túi
for _, ds in ipairs({ MUC, CUON }) do
    for _, m in ipairs(ds) do table.insert(CAN_DOC, m) end
end

-- So tên món, không kể dấu cách và chữ hoa
local function trungTen(a, b)
    return type(a) == "string" and string.lower((string.gsub(a, "%s", ""))) == string.lower((string.gsub(b, "%s", "")))
end

-- Cỡ các ô theo cửa sổ game: cửa sổ cao thì ô to, cửa sổ nhỏ thì thu lại cho vừa bảng
local co = { bang = 320, hang = 30, cuon = 41 }
local hangInfo, khungCuon, luoiCuon = {}, nil, nil
local khungEnchant, hangEnchant = nil, {}
local function chinhCo(bang)
    local cam = workspace.CurrentCamera
    local cao = cam and cam.ViewportSize.Y or 0
    co.bang = math.clamp(math.floor(cao) - 70, 320, 400)
    co.hang = co.bang >= 380 and 38 or 30
    co.cuon = math.floor((co.bang - 88 - 4 * co.hang - 29) / 2)
    for _, o in ipairs(hangInfo) do o.Size = UDim2.new(0, 224, 0, co.hang) end
    if khungCuon then
        khungCuon.Size = UDim2.new(0, 224, 0, co.cuon * 2 + 4)
        luoiCuon.CellSize = UDim2.fromOffset(110, co.cuon)
    end
    if khungEnchant then
        khungEnchant.Size = UDim2.new(0, 224, 0, co.bang - 96)
        local cao1 = math.floor((co.bang - 96 - 26 - 3 * 4) / 4)
        for i, o in ipairs(hangEnchant) do
            o.Position = UDim2.new(0, 0, 0, 26 + (i - 1) * (cao1 + 4))
            o.Size = UDim2.new(0, 224, 0, cao1)
        end
    end
    if bang then bang.Size = UDim2.new(0, 240, 0, co.bang) end
end

-- Tải ảnh về máy 1 lần rồi dùng lại, không được thì để hình emoji
local function layAnh(m)
    if m.anh then return m.anh end
    local ok2, anh = pcall(function()
        if not isfile(m.file) then
            local du = game:HttpGet(m.link)
            if string.sub(du, 2, 4) ~= "PNG" then error("không phải ảnh PNG") end
            writefile(m.file, du)
        end
        return getcustomasset(m.file)
    end)
    return ok2 and anh or nil
end

-- Hiện hình emoji trước, ảnh thật tải xong thì thay vào
local function ganHinh(o, m, viTri, co2)
    local emoji = Instance.new("TextLabel")
    emoji.BackgroundTransparency = 1
    emoji.AnchorPoint = Vector2.new(0, 0.5)
    emoji.Position = viTri
    emoji.Size = co2
    emoji.Text = m.hinh
    emoji.TextSize = 22
    emoji.Parent = o
    task.spawn(function()
        local anh = layAnh(m)
        if not anh then return end
        local h = Instance.new("ImageLabel")
        h.BackgroundTransparency = 1
        h.AnchorPoint = emoji.AnchorPoint
        h.Position = emoji.Position
        h.Size = emoji.Size
        h.ScaleType = Enum.ScaleType.Fit
        h.Image = anh
        h.Parent = o
        for _ = 1, 40 do
            if h.IsLoaded then emoji.Visible = false break end
            task.wait(0.5)
        end
    end)
end

local function trangTri(o, m)
    if o:GetAttribute("VCC") then return end
    o:SetAttribute("VCC", true)
    table.insert(hangInfo, o)
    o.Size = UDim2.new(0, 224, 0, co.hang)
    o.TextSize = 16
    o.Font = Enum.Font.GothamBold
    o.TextXAlignment = Enum.TextXAlignment.Left
    local dem = Instance.new("UIPadding")
    dem.PaddingLeft = UDim.new(0, 48)
    dem.Parent = o
    ganHinh(o, m, UDim2.new(0, -41, 0.5, 0), UDim2.new(0, 34, 1, -4))
end

env.VoChiCongDracoCuon = function(cha)
    khungCuon = Instance.new("Frame")
    khungCuon.Name = "Cuon"
    khungCuon.BackgroundTransparency = 1
    luoiCuon = Instance.new("UIGridLayout")
    luoiCuon.CellPadding = UDim2.fromOffset(4, 4)
    luoiCuon.SortOrder = Enum.SortOrder.LayoutOrder
    luoiCuon.Parent = khungCuon
    chinhCo()
    for i, m in ipairs(CUON) do
        local o = Instance.new("Frame")
        o.Name = m.ten
        o.LayoutOrder = i
        o.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
        o.BackgroundTransparency = 0.4
        o.BorderSizePixel = 0
        o.Parent = khungCuon
        local goc = Instance.new("UICorner")
        goc.CornerRadius = UDim.new(0, 6)
        goc.Parent = o
        local vien = Instance.new("UIStroke")
        vien.Color = m.mau
        vien.Thickness = 1
        vien.Transparency = 0.45
        vien.Parent = o
        ganHinh(o, m, UDim2.new(0, 8, 0.5, 0), UDim2.new(0, 34, 0.75, -4))
        local function chu(text, mau, coChu, viTri, kichThuoc)
            local l = Instance.new("TextLabel")
            l.BackgroundTransparency = 1
            l.Position = viTri
            l.Size = kichThuoc
            l.Text = text
            l.TextColor3 = mau
            l.TextSize = coChu
            l.Font = Enum.Font.GothamBold
            l.Parent = o
            return l
        end
        chu(m.ten, m.mau, 11, UDim2.new(0, 45, 0, 3), UDim2.new(1, -47, 0.38, 0))
        m.so = chu("...", Color3.fromRGB(255, 255, 255), 20, UDim2.new(0, 45, 0.38, 0), UDim2.new(1, -47, 0.62, -2))
    end
    khungCuon.Parent = cha
    return khungCuon
end
-- Tìm số trong ô đồ, vì game có thể đặt tên khác nhau (Count, Quantity...)
local function timSo(bang, khoa, sau)
    if type(bang) ~= "table" then return nil end
    for k, v in pairs(bang) do
        if type(k) == "string" and khoa[string.lower(k)] and tonumber(v) then return tonumber(v) end
    end
    if sau > 0 then
        for _, v in pairs(bang) do
            local n = type(v) == "table" and timSo(v, khoa, sau - 1)
            if n then return n end
        end
    end
    return nil
end
local KHOA_DEM = { count = true, quantity = true, amount = true, stack = true, stackcount = true, stacksize = true }
local KHOA_MAS = { mastery = true, masterylevel = true, level = true }

-- Cách mới: đọc thẳng túi đồ đang hiện trong game
local function docTuiMoi(kq)
    local rs = game:GetService("ReplicatedStorage")
    local tui = require(rs.Controllers.UI.Inventory)
    local cauHinh = require(rs.ItemConfig)
    -- Game cất số lượng và mastery ở đây, không nằm trong ô đồ
    local kho = require(rs.ItemReplicationService)
    local loiKho
    local function docSo(khoa, o)
        local ok3, v = pcall(function() return kho:ReadItem(khoa, o.ItemId, o.NetworkedUID) end)
        if not ok3 then loiKho = v return nil end
        return tonumber(v) or timSo(v, khoa == "Mastery" and KHOA_MAS or KHOA_DEM, 1)
    end
    for _, o in pairs(tui:GetTiles()) do
        local ok2, cfg = pcall(function() return cauHinh.match(o.ItemId):unwrap() end)
        if ok2 and cfg and cfg.Index then
            for _, m in ipairs(CAN_DOC) do
                if trungTen(cfg.Index.StorageKey, m.mon) or trungTen(cfg.Index.DebugLabel, m.mon) then
                    local r = kq[m.mon] or { o = 0 }
                    kq[m.mon] = r
                    r.o = r.o + 1
                    local n = docSo("Quantity", o) or timSo(o, KHOA_DEM, 2)
                    if n then r.dem = (r.dem or 0) + n end
                    if m.vuKhi then
                        r.mas = docSo("Mastery", o) or timSo(o, KHOA_MAS, 2) or r.mas
                    end
                end
            end
        end
    end
    if loiKho then warn("[Võ Chí Công] Không đọc được số lượng:", loiKho) end
end

-- Cách cũ: hỏi máy chủ của game
local function docTuiCu(kq)
    local kho = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("getInventory")
    if type(kho) ~= "table" then error("getInventory trả về " .. typeof(kho)) end
    for _, x in pairs(kho) do
        if type(x) == "table" and x.Name then
            for _, m in ipairs(CAN_DOC) do
                if trungTen(x.Name, m.mon) then
                    local r = kq[m.mon] or { o = 1 }
                    kq[m.mon] = r
                    r.dem = tonumber(x.Count) or r.dem
                    r.mas = tonumber(x.Mastery) or r.mas
                end
            end
        end
    end
end

-- Vũ khí đang cầm thì đọc thẳng từ nó
local function masTrenNguoi(ten)
    local lp = Players.LocalPlayer
    for _, cho in ipairs({ lp.Character or false, lp:FindFirstChild("Backpack") or false }) do
        local vk = cho and cho:FindFirstChild(ten)
        local cap = vk and vk:FindFirstChild("Level")
        if cap then return tonumber(cap.Value) end
    end
    return nil
end

-- ===== Tab Enchant: khách đã chế bao nhiêu cuộn, mở khóa tới loại nào =====
-- Game tự lưu số đã chế trong CraftProgression. Phải chế đủ 10 loại trước thì mới mở loại sau.
local CAN_MO = 10
local XANH, DO, XAM, TRANG = Color3.fromRGB(70, 210, 110), Color3.fromRGB(240, 80, 80), Color3.fromRGB(175, 175, 175), Color3.fromRGB(255, 255, 255)
local enchant = { noi = {} }
env.VoChiCongEnchant = enchant
local tomTat, dangDocEnchant, daBaoEnchant = nil, false, false

local function docDaChe()
    local d = game:GetService("ReplicatedStorage").Modules.Net["RF/GetCraftPlayerData"]:InvokeServer()
    if type(d) ~= "table" or type(d.CraftProgression) ~= "table" then error("game không trả về CraftProgression") end
    local da = { 0, 0, 0, 0 }
    for ten, v in pairs(d.CraftProgression) do
        local laCuon = string.find(string.lower(tostring(ten)), "scroll", 1, true) ~= nil
        for i, m in ipairs(CUON) do
            if trungTen(ten, m.mon) then
                da[i] = tonumber(v) or timSo(v, KHOA_DEM, 1) or error("không hiểu số của " .. ten)
                laCuon = false
            end
        end
        if laCuon then error("tên cuộn lạ: " .. tostring(ten)) end -- thà báo không đọc được còn hơn báo sai
    end
    return da
end

local function hienEnchant(da)
    if not da then
        tomTat.Text, tomTat.TextColor3 = "Chưa đọc được", XAM
        for _, o in ipairs(hangEnchant) do
            o.Mo.Text, o.Chu.Text = "?", "..."
            o.Mo.TextColor3 = XAM
        end
        return
    end
    local toi, tong = 1, 0
    for i, o in ipairs(hangEnchant) do
        local truoc = da[i - 1]
        local mo = i == 1 or truoc >= CAN_MO
        if mo then toi = i end
        tong = tong + da[i]
        o.Mo.Text, o.Mo.TextColor3 = mo and "ĐÃ MỞ" or "KHÓA", mo and XANH or DO
        if da[i] > 0 then
            o.Chu.Text = "Đã chế " .. da[i] .. ((i < #CUON and da[i] < CAN_MO) and ("/" .. CAN_MO) or " cuộn")
        elseif mo then
            o.Chu.Text = i < #CUON and ("Đã chế 0/" .. CAN_MO) or "Chế được rồi"
        else
            o.Chu.Text = "Cần thêm " .. (CAN_MO - truoc) .. " " .. string.lower(CUON[i - 1].ten)
        end
    end
    if tong == 0 then
        tomTat.Text, tomTat.TextColor3 = "Chưa chế cuộn nào", XAM
    else
        tomTat.Text, tomTat.TextColor3 = "Chế được tới: " .. CUON[toi].ten, CUON[toi].mau
    end
end

local function capNhatEnchant()
    if dangDocEnchant then return end
    dangDocEnchant = true
    local ok4, da = pcall(docDaChe)
    dangDocEnchant = false
    if not ok4 and not daBaoEnchant then
        daBaoEnchant = true
        warn("[Võ Chí Công] Tab Enchant:", da)
    end
    hienEnchant(ok4 and da or nil)
end

enchant.tao = function(cha)
    local function chu(noi, ten, coChu, viTri, kichThuoc, canh)
        local l = Instance.new("TextLabel")
        l.Name = ten
        l.BackgroundTransparency = 1
        l.Position = viTri
        l.Size = kichThuoc
        l.Text = "..."
        l.TextColor3 = TRANG
        l.TextSize = coChu
        l.Font = Enum.Font.GothamBold
        l.TextXAlignment = canh
        l.Parent = noi
        return l
    end
    local khung = Instance.new("Frame")
    khung.Name = "Enchant"
    khung.BackgroundTransparency = 1
    khung.Visible = false
    khungEnchant = khung
    tomTat = chu(khung, "TomTat", 14, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 22), Enum.TextXAlignment.Center)
    for i, m in ipairs(CUON) do
        local o = Instance.new("Frame")
        o.Name = m.ten
        o.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
        o.BackgroundTransparency = 0.4
        o.BorderSizePixel = 0
        o.Parent = khung
        local goc = Instance.new("UICorner")
        goc.CornerRadius = UDim.new(0, 6)
        goc.Parent = o
        local vien = Instance.new("UIStroke")
        vien.Color = m.mau
        vien.Thickness = 1
        vien.Transparency = 0.45
        vien.Parent = o
        ganHinh(o, m, UDim2.new(0, 4, 0.5, 0), UDim2.new(0, 46, 1, -6))
        local ten = chu(o, "Ten", 14, UDim2.new(0, 56, 0, 3), UDim2.new(0, 90, 0.5, -3), Enum.TextXAlignment.Left)
        ten.Text, ten.TextColor3 = m.ten, m.mau
        chu(o, "Mo", 12, UDim2.new(1, -66, 0, 3), UDim2.new(0, 60, 0.5, -3), Enum.TextXAlignment.Right)
        chu(o, "Chu", 14, UDim2.new(0, 56, 0.5, 0), UDim2.new(1, -60, 0.5, -3), Enum.TextXAlignment.Left)
        hangEnchant[i] = o
    end
    khung.Parent = cha
    enchant.noi[1] = khung
    chinhCo()
    -- Đang mở tab này thì 10 giây đọc lại 1 lần
    task.spawn(function()
        while task.wait(10) do
            if not khung:IsDescendantOf(playerGui) then break end
            if khung.Visible then capNhatEnchant() end
        end
    end)
end
enchant.mo = function()
    khungEnchant.Visible = true
    task.spawn(capNhatEnchant)
end

local daBaoLoi = false
env.VoChiCongDracoInfo = function(dong)
    for i, m in ipairs(MUC) do trangTri(dong[i], m) end
    local kq = {}
    local function hien(docDuoc)
        for i, m in ipairs(MUC) do
            local r, chu = kq[m.mon], nil
            if m.vuKhi then
                local mas = masTrenNguoi(m.mon) or (r and r.mas)
                chu = mas and (mas .. " mas") or (r and "có") or (docDuoc and "chưa có")
            else
                chu = r and tostring(r.dem or "có") or (docDuoc and "0")
            end
            dong[i].Text = m.ten .. ": " .. (chu or "lỗi đọc")
        end
        for _, m in ipairs(CUON) do
            local r = kq[m.mon]
            if m.so then m.so.Text = r and tostring(r.dem or "có") or (docDuoc and "0" or "?") end
        end
    end
    local ok1, loi1 = pcall(docTuiMoi, kq)
    if ok1 then hien(true) end
    local ok2, loi2 = pcall(docTuiCu, kq)
    hien(ok1 or ok2)
    if not (ok1 and ok2) and not daBaoLoi then
        daBaoLoi = true
        warn("[Võ Chí Công] Túi mới:", ok1, loi1, "| Túi cũ:", ok2, loi2)
    end
end

env.VoChiCongDracoDoi = function() return true end

local chay, loi = loadstring(code)
if not chay then
    warn("[Võ Chí Công] Lỗi code Draco:", loi)
    return
end
task.spawn(chay)

-- Chờ bảng gốc hiện ra (phải chọn team xong nếu bật Trade)
local gui = playerGui:WaitForChild("DracoMinimalUI", 180)
if not gui then
    warn("[Võ Chí Công] Bảng Draco không hiện")
    return
end
gui.DisplayOrder = TANG
task.wait(0.5)

local bang = gui:FindFirstChildOfClass("Frame")
local dau = bang and bang:FindFirstChildOfClass("Frame")
if not dau then return end

local chuCong
for _, o in ipairs(dau:GetChildren()) do
    if o:IsA("TextLabel") then
        if o.Text == "v3.2" then o.Visible = false else chuCong = o end
    end
end
if not chuCong then return end

-- Bảng lớn: nhỏ lại, nằm sát góc phải dưới
bang.AnchorPoint = Vector2.new(1, 1)
bang.Position = UDim2.new(1, -8, 1, -8)
local tiLe = Instance.new("UIScale")
tiLe.Scale = CO_BANG
tiLe.Parent = bang
chinhCo(bang)
local cam = workspace.CurrentCamera
if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() chinhCo(bang) end) end
chuCong.Size = UDim2.new(1, -54, 1, 0)
chuCong.TextSize = 16

local function boGoc(cha, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = cha
end

local nutAn = Instance.new("TextButton")
nutAn.Name = "NutAn"
nutAn.AnchorPoint = Vector2.new(1, 0.5)
nutAn.Position = UDim2.new(1, -8, 0.5, 0)
nutAn.Size = UDim2.fromOffset(34, 30)
nutAn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
nutAn.BorderSizePixel = 0
nutAn.Text = "—"
nutAn.TextColor3 = Color3.fromRGB(255, 255, 255)
nutAn.TextSize = 18
nutAn.Font = Enum.Font.GothamBold
nutAn.ZIndex = 5
nutAn.Parent = dau
boGoc(nutAn, 7)

-- Ô nhỏ lúc ẩn: chỉ có dòng chữ báo cổng, bấm vào là mở bảng lại
local guiNho = Instance.new("ScreenGui")
guiNho.Name = "VoChiCongDraco"
guiNho.ResetOnSpawn = false
guiNho.DisplayOrder = TANG
guiNho.Parent = playerGui

local oNho = Instance.new("TextButton")
oNho.Name = "BaoCong"
oNho.AnchorPoint = Vector2.new(1, 1)
oNho.Position = UDim2.new(1, -8, 1, -8)
oNho.AutomaticSize = Enum.AutomaticSize.X
oNho.Size = UDim2.fromOffset(0, CO_CHU + 16)
oNho.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
oNho.BackgroundTransparency = 0.25
oNho.BorderSizePixel = 0
oNho.AutoButtonColor = false
oNho.TextSize = CO_CHU
oNho.Font = Enum.Font.GothamBold
oNho.Visible = false
oNho.Parent = guiNho
boGoc(oNho, 10)
local le = Instance.new("UIPadding")
le.PaddingLeft = UDim.new(0, 12)
le.PaddingRight = UDim.new(0, 12)
le.Parent = oNho

local function chepChu()
    oNho.Text = chuCong.Text
    oNho.TextColor3 = chuCong.TextColor3
end
chepChu()
chuCong:GetPropertyChangedSignal("Text"):Connect(chepChu)
chuCong:GetPropertyChangedSignal("TextColor3"):Connect(chepChu)

local function doi()
    bang.Visible = not bang.Visible
    oNho.Visible = not bang.Visible
    return bang.Visible
end
env.VoChiCongDracoDoi = doi
nutAn.MouseButton1Click:Connect(doi)
oNho.MouseButton1Click:Connect(doi)
