-- VÕ CHÍ CÔNG VIP PRO - Hop Server (Blox Fruits)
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

-- Hàng 1: vào lại server | Xong đơn | trạng thái
local nutVaoLai = nut(khung, "🔄", 6, 6, 22, 22, 13, MAU.NenO, MAU.NenOSang)
local nutXong = nut(khung, "✅ XONG ĐƠN", 32, 6, 98, 22, 12, MAU.NenOSang, MAU.Nut)
local chuTrangThai = tao("TextLabel", khung, {
    Position = UDim2.fromOffset(134, 6),
    Size = UDim2.fromOffset(72, 22),
    BackgroundTransparency = 1,
    Text = "Sẵn sàng",
    TextColor3 = MAU.Tot,
    TextSize = 10,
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
