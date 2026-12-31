-- VÕ CHÍ CÔNG VIP PRO - Draco (giao diện đen, nhỏ, có nút ẩn)
-- Shop: https://linkbio.co/vochicong
-- Phần chức năng Draco là script của khoamobile111977, khóa đúng bản 31/05/2026 nên không tự đổi code.

local GOC = "https://raw.githubusercontent.com/khoamobile111977/lua/7267b9cff424ad9fbc9e88c9386d4ef96be1ba53/allinonedraconewui.lua"
local CO_BANG = 1 -- cỡ bảng lớn, 1 là to như bản gốc
local TOC_DO_BAY = 190 -- bản gốc là 300
local CO_CHU = 20    -- cỡ chữ của ô nhỏ khi ẩn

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

-- Bảng Info: tim Levi, vảy Levi, mastery kiếm rồng và súng rồng
thay('createInfoLabel("Dojo Belt: 0")', 'createInfoLabel("Tim Levi: ...")')
thay('createInfoLabel("Dragon Egg: 0")', 'createInfoLabel("Vảy Levi: ...")')
thay('createInfoLabel("Dragon Scale: 0")', 'createInfoLabel("Kiếm rồng: ...")')
thay('createInfoLabel("Blaze Ember: 0")', 'createInfoLabel("Súng rồng: ...")')
thay('infoContent[5] = createInfoLabel("Dinosaur Bones: 0")', '')
thay('infoContent[1].Text = "Dojo Belt: " .. getDojoBeltCount()', 'getgenv().VoChiCongDracoInfo(infoContent)')
thay('infoContent[2].Text = "Dragon Egg: " .. getItemCount("Dragon Egg")', '')
thay('infoContent[3].Text = "Dragon Scale: " .. getItemCount("Dragon Scale")', '')
thay('infoContent[4].Text = "Blaze Ember: " .. getItemCount("Blaze Ember")', '')
thay('infoContent[5].Text = "Dinosaor Bones: " .. getItemCount("Dinosaur Bones")', '')

local WIKI = "https://static.wikia.nocookie.net/roblox-blox-piece/images/"
local MUC = {
    { ten = "Tim Levi", mon = "Leviathan Heart", hinh = "💙", file = "vcc-tim-levi.png",
        link = WIKI .. "e/ed/Leviathan_Heart.png/revision/latest?cb=20231026233359&format=original" },
    { ten = "Vảy Levi", mon = "Leviathan Scale", hinh = "💧", file = "vcc-vay-levi.png",
        link = WIKI .. "c/c3/Leviathan_Scale.png/revision/latest?cb=20231026233324&format=original" },
    { ten = "Kiếm rồng", mon = "Dragonheart", vuKhi = true, hinh = "🗡️", anh = "rbxassetid://123343725047424" },
    { ten = "Súng rồng", mon = "Dragonstorm", vuKhi = true, hinh = "🔫", anh = "rbxassetid://79928864861207" },
}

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

local function trangTri(o, m)
    if o:GetAttribute("VCC") then return end
    o:SetAttribute("VCC", true)
    o.Size = UDim2.new(0, 224, 0, 46)
    o.TextSize = 17
    o.Font = Enum.Font.GothamBold
    o.TextXAlignment = Enum.TextXAlignment.Left
    local dem = Instance.new("UIPadding")
    dem.PaddingLeft = UDim.new(0, 54)
    dem.Parent = o
    local emoji = Instance.new("TextLabel")
    emoji.BackgroundTransparency = 1
    emoji.AnchorPoint = Vector2.new(0, 0.5)
    emoji.Position = UDim2.new(0, -46, 0.5, 0)
    emoji.Size = UDim2.fromOffset(38, 38)
    emoji.Text = m.hinh
    emoji.TextSize = 26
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
            for _, m in ipairs(MUC) do
                if cfg.Index.StorageKey == m.mon or cfg.Index.DebugLabel == m.mon then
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
            for _, m in ipairs(MUC) do
                if x.Name == m.mon then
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
guiNho.DisplayOrder = 60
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
