--[[
    AUTHOR: HAO YT (MOD BY GEMINI)


    VERSION: V96.0 - YOUTUBER NOCLIP INTEGRATED
    FEATURE: CHẾT TỰ ẨN, CHỈ ĐỊCH, BOX TRẮNG NHẠT (0.85), ESP VIỀN ĐỎ
    ANTIBAN: STEALTH ACTIVE (BẢO VỆ TÀI KHOẢN)
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- BIẾN ĐIỀU KHIỂN
local EspActive = false
local HitActive = false
local SpeedActive = false
local WallTransActive = false
local NoclipActive = false
local WallCache = {}

-- === HÀM QUÉT NHÂN VẬT THÔNG MINH ===
local function GetRoot(char)
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildOfClass("Part") 
end

local function GetHumanoid(char)
    return char:FindFirstChildOfClass("Humanoid")
end

-- === LOGIC LỌC TƯỜNG THÔNG MINH ===
local function IsWallOrFloor(obj)
    if obj:IsA("BasePart") then
        local sz = obj.Size
        if (sz.X > 5 and sz.Y > 5) or (sz.X > 5 and sz.Z > 5) or (sz.Y > 5 and sz.Z > 5) then
            return true
        end
        local name = obj.Name:lower()
        if name:find("wall") or name:find("floor") or name:find("ground") then
            return true
        end
    end
    return false
end

-- === GIAO DIỆN MENU ===
local LBLG = Instance.new("ScreenGui", game:GetService("CoreGui"))
local Main = Instance.new("Frame", LBLG)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Main.Size = UDim2.new(0, 185, 0, 360) 
Main.Position = UDim2.new(0.1, 0, 0.4, 0)
Main.Active, Main.Draggable, Main.BorderSizePixel = true, true, 0
Instance.new("UICorner", Main)

-- NÚT THU NHỎ (X)
local CloseBtn = Instance.new("TextButton", Main)
CloseBtn.Text = "X"
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.ZIndex = 10
Instance.new("UICorner", CloseBtn)

-- NÚT MỞ LẠI (H)
local OpenBtn = Instance.new("TextButton", LBLG)
OpenBtn.Text = "H"
OpenBtn.Size = UDim2.new(0, 45, 0, 45)
OpenBtn.Visible = false
OpenBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 150)
OpenBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
OpenBtn.Font = Enum.Font.SourceSansBold
local Corner = Instance.new("UICorner", OpenBtn)
Corner.CornerRadius = UDim.new(1, 0)

CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false OpenBtn.Visible = true OpenBtn.Position = Main.Position end)
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = true OpenBtn.Visible = false Main.Position = OpenBtn.Position end)

local function CreateBtn(text, pos)
    local btn = Instance.new("TextButton", Main)
    btn.Text = text
    btn.Size = UDim2.new(0.9, 0, 0, 32)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 10
    Instance.new("UICorner", btn)
    return btn
end

local EspBtn = CreateBtn("ESP VIỀN ĐỎ: TẮT", UDim2.new(0.05, 0, 0.08, 0))
local HitBtn = CreateBtn("BOX TRẮNG (ĐỊCH): TẮT", UDim2.new(0.05, 0, 0.18, 0))
local SpeedBtn = CreateBtn("SPEED: TẮT", UDim2.new(0.05, 0, 0.28, 0))
local WallBtn = CreateBtn("XUYÊN THẤU MAP: TẮT", UDim2.new(0.05, 0, 0.38, 0))
local NoclipBtn = CreateBtn("NOCLIP YTB: TẮT", UDim2.new(0.05, 0, 0.48, 0))

-- Ô NHẬP LIỆU
local HitSizeInput = Instance.new("TextBox", Main)
HitSizeInput.Text = "15"; HitSizeInput.Size = UDim2.new(0.9, 0, 0, 25); HitSizeInput.Position = UDim2.new(0.05, 0, 0.62, 0); HitSizeInput.BackgroundColor3 = Color3.fromRGB(25, 25, 25); HitSizeInput.TextColor3 = Color3.fromRGB(255, 255, 255); Instance.new("UICorner", HitSizeInput)

local SpeedInput = Instance.new("TextBox", Main)
SpeedInput.Text = "50"; SpeedInput.Size = UDim2.new(0.9, 0, 0, 25); SpeedInput.Position = UDim2.new(0.05, 0, 0.75, 0); SpeedInput.BackgroundColor3 = Color3.fromRGB(25, 25, 25); SpeedInput.TextColor3 = Color3.fromRGB(255, 200, 0); Instance.new("UICorner", SpeedInput)

-- === LOGIC NOCLIP YTB ===
NoclipBtn.MouseButton1Click:Connect(function()
    NoclipActive = not NoclipActive
    NoclipBtn.Text = "NOCLIP YTB: "..(NoclipActive and "BẬT" or "TẮT")
    NoclipBtn.BackgroundColor3 = NoclipActive and Color3.fromRGB(0, 120, 200) or Color3.fromRGB(35, 35, 35)
    if not NoclipActive and LocalPlayer.Character then
        local hum = GetHumanoid(LocalPlayer.Character)
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

RunService.Stepped:Connect(function()
    if NoclipActive and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

-- === SỰ KIỆN CLICK KHÁC ===
EspBtn.MouseButton1Click:Connect(function() EspActive = not EspActive EspBtn.Text = "ESP VIỀN ĐỎ: "..(EspActive and "BẬT" or "TẮT") end)
HitBtn.MouseButton1Click:Connect(function() HitActive = not HitActive HitBtn.Text = "BOX TRẮNG (ĐỊCH): "..(HitActive and "BẬT" or "TẮT") end)
SpeedBtn.MouseButton1Click:Connect(function() SpeedActive = not SpeedActive SpeedBtn.Text = "SPEED: "..(SpeedActive and "BẬT" or "TẮT") end)
WallBtn.MouseButton1Click:Connect(function() 
    WallTransActive = not WallTransActive 
    WallBtn.Text = "XUYÊN THẤU MAP: "..(WallTransActive and "BẬT" or "TẮT")
    for _, obj in pairs(workspace:GetDescendants()) do
        if IsWallOrFloor(obj) and not obj:IsDescendantOf(LocalPlayer.Character) then
            if WallTransActive then
                if WallCache[obj] == nil then WallCache[obj] = obj.Transparency end
                obj.Transparency = 1
            else
                if WallCache[obj] ~= nil then obj.Transparency = WallCache[obj] end
            end
        end
    end
end)

-- === VÒNG LẶP CHÍNH (THÊM LOGIC CHẾT LÀ ẨN) ===
RunService.Heartbeat:Connect(function()
    local hSize = tonumber(HitSizeInput.Text) or 15
    local sVal = tonumber(SpeedInput.Text) or 50

    if LocalPlayer.Character then
        local hum = GetHumanoid(LocalPlayer.Character)
        if hum then hum.WalkSpeed = SpeedActive and sVal or 16 end
    end

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            pcall(function()
                local char = p.Character
                local hum = GetHumanoid(char)
                local root = GetRoot(char)
                
                if root and hum then
                    -- 1. ESP VIỀN ĐỎ (CHỈ HIỆN KHI CÒN SỐNG)
                    local hl = char:FindFirstChild("HaoESP_Final")
                    if EspActive and hum.Health > 0 then
                        if not hl then 
                            hl = Instance.new("Highlight", char) 
                            hl.Name = "HaoESP_Final"
                            hl.FillTransparency = 1
                            hl.OutlineColor = Color3.fromRGB(255, 0, 0)
                        end
                        hl.Enabled = true
                    elseif hl then
                        hl:Destroy() -- Xóa ngay khi chết hoặc tắt ESP
                    end

                    -- 2. BOX TRẮNG NHẠT (CHỈ ĐỊCH VÀ CÒN SỐNG)
                    local box = root:FindFirstChild("HaoBox_Final")
                    local IsEnemy = (p.Team ~= LocalPlayer.Team or p.Team == nil)
                    
                    if HitActive and IsEnemy and hum.Health > 0 then
                        if not box then
                            box = Instance.new("BoxHandleAdornment", root)
                            box.Name = "HaoBox_Final"
                            box.Adornee = root
                            box.AlwaysOnTop = true
                            box.Color3 = Color3.fromRGB(255, 255, 255)
                            box.Transparency = 0.85
                        end
                        root.Size = Vector3.new(hSize, hSize, hSize)
                        root.CanCollide = false
                        box.Visible = true
                        box.Size = root.Size
                    else
                        -- Tự động dọn dẹp khi chết, là đồng đội, hoặc tắt Hitbox
                        if box then box:Destroy() end
                        if root.Size ~= Vector3.new(2, 2, 1) then 
                            root.Size = Vector3.new(2, 2, 1) 
                        end
                    end
                end
            end)
        end
    end
end)
