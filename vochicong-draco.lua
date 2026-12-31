-- VÕ CHÍ CÔNG VIP PRO - Draco (giao diện đen, nhỏ, có nút ẩn)
-- Shop: https://linkbio.co/vochicong
-- Phần chức năng Draco là script của khoamobile111977, khóa đúng bản 31/05/2026 nên không tự đổi code.

local GOC = "https://raw.githubusercontent.com/khoamobile111977/lua/7267b9cff424ad9fbc9e88c9386d4ef96be1ba53/allinonedraconewui.lua"
local CO_BANG = 0.75 -- cỡ bảng lớn, 1 là to như bản gốc
local TOC_DO_BAY = 240 -- bản gốc là 300, đã giảm 20%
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

thay("local Speed = 300", "local Speed = " .. TOC_DO_BAY)

-- Bảng Info: thay mấy dòng đai, trứng bằng tim, vảy và mastery kiếm/súng rồng
thay('createInfoLabel("Dojo Belt: 0")', 'createInfoLabel("Tim Levi: ...")')
thay('createInfoLabel("Dragon Egg: 0")', 'createInfoLabel("Vảy Levi: ...")')
thay('createInfoLabel("Dragon Scale: 0")', 'createInfoLabel("Vảy rồng: ...")')
thay('createInfoLabel("Blaze Ember: 0")', 'createInfoLabel("Kiếm rồng: ...")')
thay('createInfoLabel("Dinosaur Bones: 0")', 'createInfoLabel("Súng rồng: ...")')
thay('infoContent[1].Text = "Dojo Belt: " .. getDojoBeltCount()', 'getgenv().VoChiCongDracoInfo(infoContent)')
thay('infoContent[2].Text = "Dragon Egg: " .. getItemCount("Dragon Egg")', '')
thay('infoContent[3].Text = "Dragon Scale: " .. getItemCount("Dragon Scale")', '')
thay('infoContent[4].Text = "Blaze Ember: " .. getItemCount("Blaze Ember")', '')
thay('infoContent[5].Text = "Dinosaor Bones: " .. getItemCount("Dinosaur Bones")', '')

env.VoChiCongDracoInfo = function(dong)
    local ok2, kho = pcall(function()
        return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("getInventory")
    end)
    if not ok2 or type(kho) ~= "table" then return end -- lỗi thì giữ số cũ, 10 giây sau đọc lại

    local co = {}
    for _, mon in pairs(kho) do
        if type(mon) == "table" and mon.Name then co[mon.Name] = mon end
    end
    local function dem(ten)
        return tostring(co[ten] and co[ten].Count or 0)
    end
    local function mas(ten)
        local cao = co[ten] and tonumber(co[ten].Mastery)
        -- Đang cầm trên người thì đọc thẳng từ vũ khí
        local lp = Players.LocalPlayer
        for _, cho in ipairs({ lp.Character or false, lp:FindFirstChild("Backpack") or false }) do
            local vk = cho and cho:FindFirstChild(ten)
            local cap = vk and vk:FindFirstChild("Level")
            if cap and tonumber(cap.Value) then cao = math.max(cao or 0, cap.Value) end
        end
        if cao then return cao .. " mas" end
        return co[ten] and "có, ko rõ mas" or "chưa có"
    end

    dong[1].Text = "Tim Levi: " .. dem("Leviathan Heart")
    dong[2].Text = "Vảy Levi: " .. dem("Leviathan Scale")
    dong[3].Text = "Vảy rồng: " .. dem("Dragon Scale")
    dong[4].Text = "Kiếm rồng: " .. mas("Dragonheart")
    dong[5].Text = "Súng rồng: " .. mas("Dragonstorm")
    for i = 1, 5 do dong[i].TextSize = 14 end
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
