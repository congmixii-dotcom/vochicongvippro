-- VÕ CHÍ CÔNG VIP PRO - Hop Server (Blox Fruits) - BẢN THỬ, có bay tới đảo
-- Shop: https://linkbio.co/vochicong

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
while not player do
    task.wait()
    player = Players.LocalPlayer
end
local playerGui = player:WaitForChild("PlayerGui")

-- Chạy lại script thì dọn bản cũ trước
local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env.VoChiCongHopDon) == "function" then pcall(env.VoChiCongHopDon) end

local ketNoi = {}
local daDong = false
local function noi(tinHieu, ham)
    local c = tinHieu:Connect(ham)
    table.insert(ketNoi, c)
    return c
end

-- ===== Màu đỏ đậm =====
local MAU = {
    Nen = Color3.fromRGB(28, 4, 8),
    NenO = Color3.fromRGB(56, 10, 16),
    NenOSang = Color3.fromRGB(92, 16, 24),
    Vien = Color3.fromRGB(176, 16, 32),
    Nut = Color3.fromRGB(150, 8, 22),
    NutSang = Color3.fromRGB(190, 16, 34),
    Chu = Color3.fromRGB(255, 238, 238),
    ChuMo = Color3.fromRGB(190, 130, 134),
    Tot = Color3.fromRGB(255, 120, 120),
    Cho = Color3.fromRGB(255, 196, 92),
    Loi = Color3.fromRGB(255, 70, 70),
}

-- ===== Hàm dựng giao diện =====
local function tao(lop, cha, thuocTinh)
    local o = Instance.new(lop)
    for k, v in pairs(thuocTinh) do o[k] = v end
    o.Parent = cha
    return o
end

local function bo(cha, r)
    return tao("UICorner", cha, { CornerRadius = UDim.new(0, r) })
end

local function vien(cha, day, mo)
    return tao("UIStroke", cha, {
        Color = MAU.Vien,
        Thickness = day,
        Transparency = mo,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function nut(cha, chu, x, y, w, h, co, mauNen, mauSang)
    local b = tao("TextButton", cha, {
        Text = chu,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        BackgroundColor3 = mauNen,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        TextColor3 = MAU.Chu,
        TextSize = co,
        Font = Enum.Font.GothamBold,
    })
    bo(b, 6)
    noi(b.MouseEnter, function()
        TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = mauSang }):Play()
    end)
    noi(b.MouseLeave, function()
        TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = mauNen }):Play()
    end)
    return b
end

local gui = tao("ScreenGui", playerGui, {
    Name = "VoChiCongVipPro",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 50,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

-- ===== Khung nhỏ ở giữa phía trên: số người trong server =====
local khungNguoi = tao("Frame", gui, {
    Name = "SoNguoi",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 12),
    Size = UDim2.fromOffset(130, 34),
    BackgroundColor3 = MAU.Nen,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
})
bo(khungNguoi, 9)
vien(khungNguoi, 1.5, 0.1)

local chuNguoi = tao("TextLabel", khungNguoi, {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "👥 0/12",
    TextColor3 = MAU.Tot,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
})

local function demNguoi()
    chuNguoi.Text = string.format("👥 %d/%d", #Players:GetPlayers(), Players.MaxPlayers)
end
demNguoi()
noi(Players.PlayerAdded, demNguoi)
-- PlayerRemoving chạy trước khi người đó rời hẳn nên chờ 1 nhịp rồi mới đếm
noi(Players.PlayerRemoving, function()
    task.defer(function()
        if not daDong then demNguoi() end
    end)
end)

-- ===== Khung chính ở góc trên bên trái =====
local khung = tao("Frame", gui, {
    Name = "HopServer",
    Position = UDim2.fromOffset(12, 70),
    Size = UDim2.fromOffset(212, 94),
    BackgroundColor3 = MAU.Nen,
    BackgroundTransparency = 0.3,
    BorderSizePixel = 0,
    Active = true,
})
bo(khung, 9)
vien(khung, 1.5, 0.3)
tao("UIScale", khung, { Scale = 0.77 }) -- sửa số này để đổi cỡ bảng

-- Hàng 1: vào lại server | Xong đơn | bay tới đảo | trạng thái
local nutVaoLai = nut(khung, "🔄", 6, 6, 22, 22, 13, MAU.NenO, MAU.NenOSang)
local nutXong = nut(khung, "✅ XONG ĐƠN", 32, 6, 86, 22, 11, MAU.NenOSang, MAU.Nut)
local nutBay = nut(khung, "TP", 122, 6, 26, 22, 11, MAU.NenO, MAU.NenOSang)
local chuTrangThai = tao("TextLabel", khung, {
    Position = UDim2.fromOffset(151, 6),
    Size = UDim2.fromOffset(55, 22),
    BackgroundTransparency = 1,
    Text = "Sẵn sàng",
    TextColor3 = MAU.Tot,
    TextSize = 9,
    TextWrapped = true,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Right,
    TextTruncate = Enum.TextTruncate.AtEnd,
})

-- Hàng 2: ô Job ID | chép Job ID | Sea 2 | Sea 3
local oJob = tao("TextBox", khung, {
    Position = UDim2.fromOffset(6, 33),
    Size = UDim2.fromOffset(118, 24),
    BackgroundColor3 = MAU.NenO,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Text = "",
    PlaceholderText = "Job ID",
    PlaceholderColor3 = MAU.ChuMo,
    TextColor3 = MAU.Chu,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
})
bo(oJob, 6)
local nutChep = nut(khung, "📋", 128, 33, 24, 24, 13, MAU.NenO, MAU.NenOSang)
local nutSea2 = nut(khung, "2", 155, 33, 24, 24, 13, MAU.NenOSang, MAU.Nut)
local nutSea3 = nut(khung, "3", 182, 33, 24, 24, 13, MAU.NenOSang, MAU.Nut)

-- Hàng 3: HOP SERVER
local nutHop = nut(khung, "🚀 HOP SERVER", 6, 63, 200, 25, 15, MAU.Nut, MAU.NutSang)

-- ===== Trạng thái =====
local lanBao = 0
local function bao(chu, mau, giay)
    if daDong then return end
    lanBao = lanBao + 1
    local lan = lanBao
    chuTrangThai.Text = chu
    chuTrangThai.TextColor3 = mau or MAU.Tot
    if giay then
        task.delay(giay, function()
            if not daDong and lan == lanBao then
                chuTrangThai.Text = "Sẵn sàng"
                chuTrangThai.TextColor3 = MAU.Tot
            end
        end)
    end
end

local function chep(chu)
    if type(setclipboard) == "function" then
        setclipboard(tostring(chu))
        bao("Đã chép", MAU.Tot, 1.5)
    else
        bao("Ko chép đc", MAU.Loi, 1.5)
    end
end

-- ===== Kéo khung bằng chuột hoặc tay =====
do
    local dangKeo, chuotDau, viTriDau = nil, nil, nil
    noi(khung.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dangKeo, chuotDau, viTriDau = i, i.Position, khung.Position
        end
    end)
    noi(UserInputService.InputChanged, function(i)
        if dangKeo and (i.UserInputType == Enum.UserInputType.MouseMovement or i == dangKeo) then
            local d = i.Position - chuotDau
            khung.Position = UDim2.fromOffset(viTriDau.X.Offset + d.X, viTriDau.Y.Offset + d.Y)
        end
    end)
    noi(UserInputService.InputEnded, function(i)
        if i == dangKeo or i.UserInputType == Enum.UserInputType.MouseButton1 then dangKeo = nil end
    end)
end

-- ===== Chuyển server =====
local function vaoServer(jobId)
    jobId = string.gsub(tostring(jobId or ""), "%s+", "")
    if jobId == "" then return false end

    -- Game từ chối Job ID trùng server đang đứng, đổi chữ hoa/thường thì vẫn vào lại đúng server đó
    if string.lower(jobId) == string.lower(game.JobId) then
        jobId = string.upper(game.JobId)
        if jobId == game.JobId then jobId = string.lower(game.JobId) end
    end

    local cong = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    local ok, loi = false, "không thấy __ServerBrowser"
    if cong then
        ok, loi = pcall(function() cong:InvokeServer("teleport", jobId) end)
    end
    if not ok then warn("[Võ Chí Công] Không vào được server:", loi) end
    return ok
end

local lanVao = -10
local function vaoJob(jobId)
    if os.clock() - lanVao < 0.75 then return end
    lanVao = os.clock()
    bao("Đang vào...", MAU.Cho, 15)
    task.spawn(function()
        if not vaoServer(jobId) then bao("Ko vào đc", MAU.Loi, 2.5) end
    end)
end

local function layCommF()
    local r = ReplicatedStorage:FindFirstChild("Remotes")
    return r and r:FindFirstChild("CommF_")
end

local function quaSea(ten, lenh)
    local nv = player.Character
    if nv and nv:GetAttribute("InCombat") then
        bao("Đang combat", MAU.Loi, 2)
        return
    end
    local commF = layCommF()
    if not commF then
        bao("Lỗi remote", MAU.Loi, 2)
        return
    end
    bao("Qua " .. ten, MAU.Cho, 10)
    task.spawn(function()
        local ok = pcall(function()
            if not player.Team then
                commF:InvokeServer("SetTeam", env.Team or "Pirates")
                task.wait(1)
            end
            commF:InvokeServer(lenh)
        end)
        if not ok then bao("Ko qua đc", MAU.Loi, 2.5) end
    end)
end

-- Tìm server ít người (1-2 người) từ danh sách của Roblox
local function timServerRoblox()
    local ds, trang = {}, ""
    for _ = 1, 5 do
        local link = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
            .. "/servers/Public?sortOrder=Asc&limit=100&cursor=" .. trang
        local ok, kq = pcall(function() return HttpService:JSONDecode(game:HttpGet(link)) end)
        if ok and type(kq) == "table" and type(kq.data) == "table" then
            for _, sv in ipairs(kq.data) do
                local n = tonumber(sv.playing)
                if n and n >= 1 and n <= 2 and sv.id and sv.id ~= game.JobId then
                    table.insert(ds, sv.id)
                end
            end
            if #ds >= 10 or type(kq.nextPageCursor) ~= "string" then break end
            trang = kq.nextPageCursor
        else
            task.wait(1.2)
        end
    end
    -- Chọn ngẫu nhiên để nhiều tab bấm cùng lúc không dồn vào 1 server
    if #ds > 0 then return ds[math.random(1, #ds)] end
    return nil
end

-- Roblox chặn thì lấy danh sách server trong game
local function timServerTrongGame()
    local cong = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not cong then return nil end
    local ok, ds = pcall(function() return cong:InvokeServer("list") end)
    if not ok or type(ds) ~= "table" then return nil end
    local tot, it = nil, math.huge
    for id, sv in pairs(ds) do
        if type(id) == "string" and id ~= game.JobId and type(sv) == "table" then
            local n = tonumber(sv.Count) or 99
            if n >= 1 and n < it then tot, it = id, n end
        end
    end
    return tot
end

local dangHop = false
local function hopServer()
    if dangHop then return end
    dangHop = true
    bao("Đang tìm...", MAU.Cho)
    task.spawn(function()
        local ok, id = pcall(function() return timServerRoblox() or timServerTrongGame() end)
        if ok and id then
            bao("Đang hop...", MAU.Cho, 15)
            if not vaoServer(id) then bao("Ko hop đc", MAU.Loi, 2.5) end
        else
            bao("Ko có server", MAU.Loi, 2.5)
        end
        dangHop = false
    end)
end

-- ===== Xong đơn: thêm ### vào Alias trong Account Manager rồi tắt tab =====
local guiWeb = request or http_request or (type(syn) == "table" and syn.request)
local RAM = "http://localhost:7963/"
local DAU = "###"

local function hoiRAM(lenh, noiDung, them)
    if not guiWeb then return nil end
    local ok, kq = pcall(guiWeb, {
        Url = RAM .. lenh .. "?Account=" .. HttpService:UrlEncode(player.Name) .. (them or ""),
        Method = noiDung and "POST" or "GET",
        Body = noiDung,
        Headers = noiDung and { ["Content-Type"] = "text/plain" } or nil,
    })
    if not ok or type(kq) ~= "table" then
        warn("[Võ Chí Công] Không gọi được Account Manager:", kq)
        return nil
    end
    return tonumber(kq.StatusCode), tostring(kq.Body or "")
end

local dangXong = false
local function xongDon()
    if dangXong then return end
    dangXong = true
    bao("Đang ghi...", MAU.Cho)
    task.spawn(function()
        local loi
        local ma, alias = hoiRAM("GetAlias")
        if not ma then
            loi = "Ko thấy RAM"
        elseif ma ~= 200 then
            loi = "Ko có acc"
        elseif not string.find(alias, DAU, 1, true) then
            local moi = alias == "" and DAU or (alias .. " " .. DAU)
            local _, traLoi = hoiRAM("SetAlias", moi)
            -- Đọc lại cho chắc, ghi được rồi mới tắt tab
            local _, sau = hoiRAM("GetAlias")
            if sau ~= moi then
                warn("[Võ Chí Công] Không ghi được Alias:", traLoi)
                loi = string.find(tostring(traLoi), "not allowed", 1, true) and "Chưa bật quyền" or "Ko ghi đc"
            end
        end
        if not loi then
            -- Ghi giờ bấm để tool tự log lại biết là mình tắt chứ không phải văng
            local ma2, traLoi2 = hoiRAM("SetField", nil, "&Field=XongDon&Value=" .. os.time())
            if ma2 ~= 200 then
                warn("[Võ Chí Công] Không ghi được dấu xong đơn:", traLoi2)
                loi = "Ko ghi đc"
            end
        end
        if loi then
            bao(loi, MAU.Loi, 5)
            dangXong = false
            return
        end
        bao("Xong đơn", MAU.Tot)
        task.wait(0.6)
        game:Shutdown()
        task.wait(3)
        bao("Tự tắt tab nha", MAU.Cho, 5)
        dangXong = false
    end)
end

-- ===== Bay tới đảo, tự đi qua cổng dịch chuyển ở Sea 3 nếu gần hơn =====
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local TOC_DO_BAY = 190
local GIA_CONG = 300 -- qua 1 cổng mất khoảng 1.5 giây, đổi ra quãng bay
local CAO_THAP_NHAT = 35 -- không bay sát mặt nước

local DAO = {
    Sea1 = {
        { ten = "Starter Pirate", cho = Vector3.new(1124, 18, 1396) },
        { ten = "Starter Marine", cho = Vector3.new(-2774, 57, 1935) },
        { ten = "Middle Town", cho = Vector3.new(-657, 10, 1570) },
        { ten = "Jungle", cho = Vector3.new(-1252, 19, 339) },
        { ten = "Pirate Village", cho = Vector3.new(-1094, 25, 3881) },
        { ten = "Desert", cho = Vector3.new(1016, 8, 4220) },
        { ten = "Frozen Village", cho = Vector3.new(1153, 19, -1177) },
        { ten = "Marine Fortress", cho = Vector3.new(-4844, 25, 4281) },
        { ten = "Skylands dưới", cho = Vector3.new(-4851, 927, -1021) },
        { ten = "Skylands trên", cho = Vector3.new(-6139, 5549, 2103) },
        { ten = "Prison", cho = Vector3.new(4871, 10, 750) },
        { ten = "Colosseum", cho = Vector3.new(-1436, 34, -2703) },
        { ten = "Magma Village", cho = Vector3.new(-5335, 15, 8293) },
        { ten = "Fountain City", cho = Vector3.new(4946, 8, 3972) },
    },
    Sea2 = {
        { ten = "Cafe", cho = Vector3.new(-384, 77, 280) },
        { ten = "Kingdom of Rose", cho = Vector3.new(-387, 123, 1243) },
        { ten = "Bến cảng", cho = Vector3.new(-14, 25, 2827) },
        { ten = "Swan Mansion", cho = Vector3.new(-394, 370, 687) },
        { ten = "Factory", cho = Vector3.new(430, 241, -434) },
        { ten = "Colosseum", cho = Vector3.new(-1837, 75, 1360) },
        { ten = "Green Zone", cho = Vector3.new(-2119, 66, -2695) },
        { ten = "Graveyard", cho = Vector3.new(-5407, 32, -771) },
        { ten = "Dark Arena", cho = Vector3.new(3807, 14, -3453) },
        { ten = "Snow Mountain", cho = Vector3.new(449, 403, -5346) },
        { ten = "Hot and Cold", cho = Vector3.new(-6112, 33, -5215) },
        { ten = "Ice Castle", cho = Vector3.new(5663, 33, -6112) },
        { ten = "Forgotten Island", cho = Vector3.new(-3024, 241, -10197) },
    },
    Sea3 = {
        { ten = "Pháo đài biển", cho = Vector3.new(-5015, 321, -3005) },
        { ten = "Dinh thự", cho = Vector3.new(-12549, 344, -7488) },
        { ten = "Đảo rùa", cho = Vector3.new(-11337, 336, -10364) },
        { ten = "Tiki", cho = Vector3.new(-16218, 15, 446) },
        { ten = "Hydra", cho = Vector3.new(5339, 1012, 229) },
        { ten = "Dragon Dojo", cho = Vector3.new(5704, 1171, 937) },
        { ten = "Hydra Arena", cho = Vector3.new(3499, 66, 1719) },
        { ten = "Port Town", cho = Vector3.new(-335, 22, 5520) },
        { ten = "Great Tree", cho = Vector3.new(2193, 24, -6695) },
        { ten = "Haunted Castle", cho = Vector3.new(-9453, 144, 5529) },
        { ten = "Peanut Land", cho = Vector3.new(-2054, 39, -10214) },
        { ten = "Ice Cream Land", cho = Vector3.new(-879, 64, -10956) },
        { ten = "Cake Land", cho = Vector3.new(-1921, 39, -11931) },
        { ten = "Chocolate Land", cho = Vector3.new(157, 26, -12148) },
        { ten = "Candy Land", cho = Vector3.new(-1075, 19, -14222) },
        { ten = "Submerged Island", cho = Vector3.new(11235, -2192, 9956) },
    },
}

local SEA_THEO_ID = {
    [2753915549] = "Sea1", [85211729168715] = "Sea1",
    [4442272183] = "Sea2", [79091703265657] = "Sea2",
    [7449423635] = "Sea3", [100117331123089] = "Sea3",
}

local phienBay, tenDangBay, xuyenVat = 0, nil, false
local capNhatNutBay = function() end

local function conBay(phien)
    return not daDong and tenDangBay ~= nil and phien == phienBay
end

local function layNguoi()
    local nv = player.Character
    local nguoi = nv and nv:FindFirstChildOfClass("Humanoid")
    local goc = nv and nv:FindFirstChild("HumanoidRootPart")
    if nguoi and goc and nguoi.Health > 0 then return nguoi, goc end
    return nil
end

noi(RunService.Stepped, function()
    if not xuyenVat or not player.Character then return end
    for _, p in ipairs(player.Character:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
    end
end)

-- Hỏi game cổng nào acc này đã mở
local congMo = {}
local function hoiCong()
    local goi = ReplicatedStorage:FindFirstChild("Modules")
    goi = goi and goi:FindFirstChild("Net")
    goi = goi and goi:FindFirstChild("RF/BoatCastleTeleporters")
    if not goi then return end
    local ten, cho = {}, 0
    for _, m in ipairs(CollectionService:GetTagged("BoatCastleTeleporter")) do ten[m.Name] = true end
    for t in pairs(ten) do
        if not congMo[t] then
            cho = cho + 1
            task.spawn(function()
                local ok, kq = pcall(function() return goi:InvokeServer("GetInfo", t) end)
                if ok and type(kq) == "table" then congMo[t] = kq.isUnlocked == true end
                cho = cho - 1
            end)
        end
    end
    local han = os.clock() + 3
    while cho > 0 and os.clock() < han do task.wait(0.05) end
end

-- Mỗi cặp cổng cùng tên thành 2 chiều đi
local function layCong(hong)
    local cap, ds = {}, {}
    for _, m in ipairs(CollectionService:GetTagged("BoatCastleTeleporter")) do
        local o = m:FindFirstChild("Hitbox")
        local ra = m:GetAttribute("Pivot")
        if o and o:IsA("BasePart") and typeof(ra) == "CFrame" and m:IsDescendantOf(workspace) then
            cap[m.Name] = cap[m.Name] or {}
            table.insert(cap[m.Name], { o = o, ra = ra.Position })
        end
    end
    for ten, c in pairs(cap) do
        if #c == 2 and congMo[ten] and not hong[ten] then
            table.insert(ds, { ten = ten, o = c[1].o, vao = c[1].o.Position, ra = c[2].ra })
            table.insert(ds, { ten = ten, o = c[2].o, vao = c[2].o.Position, ra = c[1].ra })
        end
    end
    return ds
end

-- So bay thẳng với mọi cách đi qua cổng. Trả về quãng ngắn nhất và cổng phải vào đầu tiên (nil = bay thẳng)
local function timDuong(tu, den, cong)
    local ngan, congDau = (den - tu).Magnitude, nil
    local daDung = {}
    local function thu(cho, daDi, dau)
        for i, c in ipairs(cong) do
            if not daDung[i] then
                local di = daDi + (c.vao - cho).Magnitude + GIA_CONG
                if di < ngan then
                    local tong = di + (den - c.ra).Magnitude
                    if tong < ngan then ngan, congDau = tong, dau or c end
                    daDung[i] = true
                    thu(c.ra, di, dau or c)
                    daDung[i] = nil
                end
            end
        end
    end
    thu(tu, 0, nil)
    return ngan, congDau
end

-- Bay đều 1 tốc độ từ chỗ đang đứng. Bị game kéo lại thì bay tiếp từ chỗ bị kéo về
local function bayToi(dich, phien)
    local viTri
    while true do
        local dt = math.min(RunService.Heartbeat:Wait(), 0.05)
        if not conBay(phien) then return false end
        local nguoi, goc = layNguoi()
        if not goc then return false end
        if nguoi.Sit then nguoi.Sit = false end
        -- Lỡ chạm cổng khác bị đưa đi xa thì tính lại đường
        if viTri and (goc.Position - viTri).Magnitude > 1000 then return false end
        if not viTri or (goc.Position - viTri).Magnitude > 20 then viTri = goc.Position end

        local muc = dich
        if Vector3.new(dich.X - viTri.X, 0, dich.Z - viTri.Z).Magnitude > 30 then
            if viTri.Y < CAO_THAP_NHAT - 2 then
                muc = Vector3.new(viTri.X, CAO_THAP_NHAT, viTri.Z)
            else
                muc = Vector3.new(dich.X, math.max(dich.Y, CAO_THAP_NHAT), dich.Z)
            end
        end
        local con = muc - viTri
        local buoc = TOC_DO_BAY * dt
        viTri = con.Magnitude <= buoc and muc or viTri + con.Unit * buoc

        xuyenVat = true
        goc.CFrame = CFrame.new(viTri) * goc.CFrame.Rotation
        goc.AssemblyLinearVelocity = Vector3.zero
        goc.AssemblyAngularVelocity = Vector3.zero
        if (dich - viTri).Magnitude < 1 then return true end
    end
end

-- Bay vào cổng rồi chờ game tự dịch chuyển, giống như đi bộ vào
-- true = đã qua, false = cổng không chạy, nil = chưa tới được cổng
local function quaCong(c, phien)
    if not bayToi(c.vao, phien) then return nil end
    local batDau, lanCham = os.clock(), 0
    while os.clock() - batDau < 5 do
        RunService.Heartbeat:Wait()
        if not conBay(phien) then return false end
        local _, goc = layNguoi()
        if not goc then return false end
        if (goc.Position - c.vao).Magnitude > 200 then
            xuyenVat = false
            task.wait(0.8) -- chờ game xác nhận, không thì bị kéo ngược lại
            _, goc = layNguoi()
            return goc ~= nil and (goc.Position - c.vao).Magnitude > 200
        end
        local qua = os.clock() - batDau
        goc.CFrame = CFrame.new(c.vao + Vector3.new(0, math.sin(qua * 12), 0)) * goc.CFrame.Rotation
        goc.AssemblyLinearVelocity = Vector3.zero
        if qua > 1.2 and lanCham == 0 and type(firetouchinterest) == "function" then
            lanCham = 1
            pcall(firetouchinterest, goc, c.o, 0)
            pcall(firetouchinterest, goc, c.o, 1)
        end
    end
    return false
end

local function dungBay(chu, mau)
    phienBay = phienBay + 1
    tenDangBay, xuyenVat = nil, false
    capNhatNutBay()
    if chu then bao(chu, mau, 2) end
end

local function bayDen(dao)
    if tenDangBay == dao.ten then
        dungBay("Đã dừng", MAU.Cho)
        return
    end
    dungBay()
    tenDangBay = dao.ten
    local phien = phienBay
    capNhatNutBay()
    bao("Đang bay", MAU.Cho)
    task.spawn(function()
        hoiCong()
        local hong = {}
        for _ = 1, 12 do
            local han = os.clock() + 15
            while conBay(phien) and not layNguoi() and os.clock() < han do task.wait(0.2) end
            if not conBay(phien) then return end
            local _, goc = layNguoi()
            if not goc then break end

            local _, c = timDuong(goc.Position, dao.cho, layCong(hong))
            if c then
                bao("Tới cổng", MAU.Cho)
                local kq = quaCong(c, phien)
                if kq then
                    bao("Đang bay", MAU.Cho)
                elseif kq == false and conBay(phien) and layNguoi() then
                    warn("[Võ Chí Công] Không qua được cổng, đổi đường khác:", c.ten)
                    hong[c.ten] = true
                end
            else
                task.spawn(pcall, player.RequestStreamAroundAsync, player, dao.cho)
                if bayToi(dao.cho, phien) then
                    dungBay("Tới rồi", MAU.Tot)
                    return
                end
            end
            xuyenVat = false
            if not conBay(phien) then return end
        end
        dungBay("Ko bay đc", MAU.Loi)
    end)
end

-- Danh sách đảo, chỉ hiện khi bấm nút TP
local khungDao = tao("Frame", khung, {
    Name = "DanhSachDao",
    Position = UDim2.fromOffset(0, 98),
    Size = UDim2.fromOffset(212, 190),
    BackgroundColor3 = MAU.Nen,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    Active = true,
    Visible = false,
})
bo(khungDao, 9)
vien(khungDao, 1.5, 0.3)
local cuon = tao("ScrollingFrame", khungDao, {
    Position = UDim2.fromOffset(6, 6),
    Size = UDim2.fromOffset(200, 178),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = MAU.Vien,
    CanvasSize = UDim2.fromOffset(0, 0),
})

local hangDao = {}
local function dungDanhSach()
    local sea = SEA_THEO_ID[game.PlaceId]
    if not sea then
        local ok, kq = pcall(function()
            return require(ReplicatedStorage.Util.Realm).safeGetCurrentSeaAsync()
        end)
        sea = ok and kq or nil
    end
    local ds = DAO[sea]
    if not ds then return false end
    for i, dao in ipairs(ds) do
        local b = nut(cuon, "  " .. dao.ten, 0, (i - 1) * 27, 193, 24, 12, MAU.NenO, MAU.NenOSang)
        b.TextXAlignment = Enum.TextXAlignment.Left
        local giay = tao("TextLabel", b, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 0),
            Size = UDim2.fromOffset(60, 24),
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = MAU.ChuMo,
            TextSize = 10,
            Font = Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Right,
        })
        noi(b.MouseButton1Click, function() bayDen(dao) end)
        table.insert(hangDao, { nut = b, giay = giay, dao = dao })
    end
    cuon.CanvasSize = UDim2.fromOffset(0, #ds * 27)
    return true
end

local function hienGiay()
    local _, goc = layNguoi()
    if not goc then return end
    local cong = layCong({})
    for _, h in ipairs(hangDao) do
        h.giay.Text = string.format("%ds", math.ceil(timDuong(goc.Position, h.dao.cho, cong) / TOC_DO_BAY))
    end
end

capNhatNutBay = function()
    nutBay.Text = tenDangBay and "■" or "TP"
    for _, h in ipairs(hangDao) do
        local dang = h.dao.ten == tenDangBay
        h.nut.Text = (dang and "  ■ " or "  ") .. h.dao.ten
        h.nut.TextColor3 = dang and MAU.Cho or MAU.Chu
    end
end

noi(nutBay.MouseButton1Click, function()
    if tenDangBay then
        dungBay("Đã dừng", MAU.Cho)
        return
    end
    if khungDao.Visible then
        khungDao.Visible = false
        return
    end
    if #hangDao == 0 and not dungDanhSach() then
        bao("Ko rõ sea", MAU.Loi, 2.5)
        return
    end
    capNhatNutBay()
    khungDao.Visible = true
    task.spawn(function()
        hoiCong()
        while not daDong and khungDao.Visible do
            hienGiay()
            task.wait(1)
        end
    end)
end)

-- ===== Gắn nút =====
noi(nutVaoLai.MouseButton1Click, function() vaoJob(game.JobId) end)
noi(nutXong.MouseButton1Click, xongDon)
noi(nutChep.MouseButton1Click, function() chep(game.JobId) end)
noi(nutSea2.MouseButton1Click, function() quaSea("Sea 2", "TravelDressrosa") end)
noi(nutSea3.MouseButton1Click, function() quaSea("Sea 3", "TravelZou") end)
noi(nutHop.MouseButton1Click, hopServer)
-- Dán Job ID rồi Enter hoặc bấm ra ngoài là vào luôn
noi(oJob.FocusLost, function()
    if string.gsub(oJob.Text, "%s+", "") ~= "" then vaoJob(oJob.Text) end
end)
noi(TeleportService.TeleportInitFailed, function(_, kq, loi)
    warn("[Võ Chí Công] Lỗi teleport:", tostring(kq), loi)
    bao("Lỗi teleport", MAU.Loi, 2.5)
    dangHop = false
end)

env.VoChiCongHopDon = function()
    daDong = true
    for _, c in ipairs(ketNoi) do c:Disconnect() end
    gui:Destroy()
end
