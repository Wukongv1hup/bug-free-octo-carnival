--// Wokong Menu | Rainbow | Fix Lag | Ô nhập số | ID: 123794436165112 //--

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local LocalPlayer      = Players.LocalPlayer

local MENU_ID = "123794436165112"
local TOGGLE_KEY = Enum.KeyCode.M   -- phím bật/tắt menu

local C = {
	bg   = Color3.fromRGB(15, 15, 19),
	side = Color3.fromRGB(22, 22, 27),
	card = Color3.fromRGB(31, 31, 37),
	box  = Color3.fromRGB(18, 18, 23),
	on   = Color3.fromRGB(255, 205, 74),
	off  = Color3.fromRGB(54, 54, 62),
	sub  = Color3.fromRGB(183, 181, 174),
}
local WHITE = Color3.new(1, 1, 1)

-- ================= BANANA LOGIC (cấu hình + trạng thái) =================
local BananaLogic = {}

BananaLogic.Config = {
	AutoFarm = false,
	AutoQuest = false,
	AutoBoss = false,
	SeaEvent = false,
	AutoStats = false,
	Performance = true,
}

BananaLogic.State = {
	Running = false,
	CurrentSea = 1,
	CurrentTask = "None",
	CurrentTarget = nil,
}

function BananaLogic:SetFeature(name, enabled)
	if self.Config[name] == nil then
		return false
	end
	self.Config[name] = enabled
	return true
end

function BananaLogic:UpdateSea(sea)
	if sea < 1 or sea > 3 then
		return false
	end
	self.State.CurrentSea = sea
	return true
end

function BananaLogic:StopAll()
	for name in pairs(self.Config) do
		if type(self.Config[name]) == "boolean" then
			self.Config[name] = false
		end
	end
	self.State.Running = false
end

local Config = BananaLogic.Config
getgenv().Config = Config
Config.InputNumber = Config.InputNumber or 0

-- ================= FIX LAG (chạy 1 lần) =================
local fpsDone = false
local function BoostFps()
	if fpsDone then return end
	fpsDone = true
	pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
	Lighting.GlobalShadows = false
	for _, v in ipairs(Lighting:GetChildren()) do
		if v:IsA("PostEffect") or v:IsA("Atmosphere") then pcall(function() v.Enabled = false end) end
	end
	task.spawn(function()
		local n = 0
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
				pcall(function() v.Enabled = false end)
			elseif v:IsA("Decal") or v:IsA("Texture") then
				pcall(function() v.Transparency = 1 end)
			elseif v:IsA("BasePart") then
				pcall(function() v.Material = Enum.Material.SmoothPlastic; v.CastShadow = false end)
			end
			n += 1
			if n % 400 == 0 then task.wait() end
		end
	end)
end

-- ================= GUI =================
local parentGui = LocalPlayer:WaitForChild("PlayerGui")
pcall(function()
	local ok, p = pcall(function() return gethui and gethui() end)
	if ok and p then parentGui = p end
end)
pcall(function() if parentGui:FindFirstChild("WokongMenu") then parentGui.WokongMenu:Destroy() end end)

local Gui = Instance.new("ScreenGui")
Gui.Name, Gui.ResetOnSpawn, Gui.DisplayOrder, Gui.IgnoreGuiInset = "WokongMenu", false, 999, true
Gui.Parent = parentGui

local W, H = 1040, 690
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(W, H)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.BackgroundColor3 = C.bg
Main.BackgroundTransparency = 0.12
Main.BorderSizePixel = 0
Main.Visible = false
Main.Parent = Gui
local DEFAULT_POS = UDim2.fromScale(0.5, 0.5)
Main.Draggable = true
local MainCorner = Instance.new("UICorner"); MainCorner.CornerRadius = UDim.new(0, 14); MainCorner.Parent = Main
local MainPadding = Instance.new("UIPadding")
MainPadding.PaddingBottom = UDim.new(0, 10)
MainPadding.Parent = Main
local MainScale = Instance.new("UIScale")
local MainConstraint = Instance.new("UISizeConstraint")
MainConstraint.MinSize = Vector2.new(420, 300)
MainConstraint.MaxSize = Vector2.new(1040, 690)
MainConstraint.Parent = Main
local camera = workspace.CurrentCamera
if camera then
    local function updateMenuScale()
        local vp = camera.ViewportSize
        MainScale.Scale = math.clamp(math.min(vp.X / 1180, vp.Y / 780), 0.40, 1)
    end
    updateMenuScale()
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateMenuScale)
end
MainScale.Parent = Main

-- viền rainbow
local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 1.5
Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
Stroke.Color = Color3.fromRGB(225, 174, 55)
Stroke.Parent = Main

-- header
local Header = Instance.new("TextLabel")
Header.Name = "BananaCatHeader"
Header.Size = UDim2.new(1, -24, 0, 48)
Header.Position = UDim2.fromOffset(12, 2)
Header.BackgroundTransparency = 1
Header.Text = "🍌  BANANA CAT HUB  |  Wokong V2 - Blox Fruit"
Header.TextColor3 = C.on
Header.Font = Enum.Font.GothamBold
Header.TextSize = 19
Header.TextXAlignment = Enum.TextXAlignment.Center
Header.Parent = Main

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(28, 26)
CloseBtn.Position = UDim2.new(1, -42, 0, 10)
CloseBtn.BackgroundColor3 = C.side
CloseBtn.Text = "X"
CloseBtn.TextColor3 = WHITE
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Main
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local FixLagBtn = Instance.new("TextButton")
FixLagBtn.Size = UDim2.fromOffset(92, 26)
FixLagBtn.Position = UDim2.new(1, -146, 0, 10)
FixLagBtn.BackgroundColor3 = C.card
FixLagBtn.Text = "Fix Lag"
FixLagBtn.TextColor3 = WHITE
FixLagBtn.Font = Enum.Font.GothamBold
FixLagBtn.TextSize = 12
FixLagBtn.Parent = Main
FixLagBtn.MouseButton1Click:Connect(BoostFps)

local ResetBtn = Instance.new("TextButton")
ResetBtn.Size = UDim2.fromOffset(60, 26)
ResetBtn.Position = UDim2.new(1, -212, 0, 10)
ResetBtn.BackgroundColor3 = C.card
ResetBtn.Text = "Reset"
ResetBtn.TextColor3 = WHITE
ResetBtn.Font = Enum.Font.GothamBold
ResetBtn.TextSize = 12
ResetBtn.Parent = Main

local StopBtn = Instance.new("TextButton")
StopBtn.Size = UDim2.fromOffset(64, 26)
StopBtn.Position = UDim2.new(1, -294, 0, 10)
StopBtn.BackgroundColor3 = C.card
StopBtn.Text = "Dừng hết"
StopBtn.TextColor3 = WHITE
StopBtn.Font = Enum.Font.GothamBold
StopBtn.TextSize = 11
StopBtn.Parent = Main

-- ================= NÚT FPS (bật/tắt bộ đếm FPS) =================
local FpsGui = Instance.new("ScreenGui")
FpsGui.Name, FpsGui.ResetOnSpawn, FpsGui.DisplayOrder = "WokongFps", false, 1000
FpsGui.Enabled = false
FpsGui.Parent = Gui.Parent

local FpsLabel = Instance.new("TextLabel")
FpsLabel.Size = UDim2.fromOffset(100, 24)
FpsLabel.Position = UDim2.fromOffset(10, 10)
FpsLabel.BackgroundColor3 = C.box
FpsLabel.BackgroundTransparency = 0.2
FpsLabel.Text = "FPS: --"
FpsLabel.TextColor3 = WHITE
FpsLabel.Font = Enum.Font.GothamBold
FpsLabel.TextSize = 13
FpsLabel.Parent = FpsGui
local FpsCorner = Instance.new("UICorner"); FpsCorner.CornerRadius = UDim.new(0, 6); FpsCorner.Parent = FpsLabel

local fpsFrames, fpsElapsed, fpsValue = 0, 0, 0
RunService.RenderStepped:Connect(function(dt)
	fpsFrames += 1
	fpsElapsed += dt
	if fpsElapsed >= 0.5 then
		fpsValue = math.floor(fpsFrames / fpsElapsed + 0.5)
		fpsFrames, fpsElapsed = 0, 0
		if FpsGui.Enabled then FpsLabel.Text = "FPS: " .. fpsValue end
	end
end)

local FpsBtn = Instance.new("TextButton")
FpsBtn.Size = UDim2.fromOffset(56, 26)
FpsBtn.Position = UDim2.new(1, -360, 0, 10)
FpsBtn.BackgroundColor3 = C.off
FpsBtn.Text = "FPS"
FpsBtn.TextColor3 = WHITE
FpsBtn.Font = Enum.Font.GothamBold
FpsBtn.TextSize = 12
FpsBtn.Parent = Main
FpsBtn.MouseButton1Click:Connect(function()
	FpsGui.Enabled = not FpsGui.Enabled
	FpsBtn.BackgroundColor3 = FpsGui.Enabled and C.on or C.off
end)

-- ô nhập số
local InputRow = Instance.new("Frame")
InputRow.Size = UDim2.new(1, -28, 0, 34)
InputRow.Position = UDim2.fromOffset(14, 62)
InputRow.BackgroundColor3 = C.box
InputRow.BorderSizePixel = 0
InputRow.Parent = Main

local InputLabel = Instance.new("TextLabel")
InputLabel.Size = UDim2.new(0, 110, 1, 0)
InputLabel.Position = UDim2.fromOffset(8, 0)
InputLabel.BackgroundTransparency = 1
InputLabel.Text = "Nhập số:"
InputLabel.TextColor3 = C.sub
InputLabel.Font = Enum.Font.Gotham
InputLabel.TextSize = 12
InputLabel.TextXAlignment = Enum.TextXAlignment.Left
InputLabel.Parent = InputRow

local NumberBox = Instance.new("TextBox")
NumberBox.Size = UDim2.new(1, -130, 0, 22)
NumberBox.Position = UDim2.new(0, 120, 0.5, -11)
NumberBox.BackgroundColor3 = C.card
NumberBox.Text = tostring(Config.InputNumber)
NumberBox.PlaceholderText = "Nhập giá trị..."
NumberBox.TextColor3 = WHITE
NumberBox.Font = Enum.Font.Gotham
NumberBox.TextSize = 12
NumberBox.ClearTextOnFocus = false
NumberBox.Parent = InputRow
NumberBox.FocusLost:Connect(function()
	local n = tonumber(NumberBox.Text)
	if n then
		Config.InputNumber = n
	else
		NumberBox.Text = tostring(Config.InputNumber)
	end
end)

-- ô tìm kiếm chức năng
local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(0, 320, 0, 42)
SearchBox.Position = UDim2.fromOffset(14, 104)
SearchBox.BackgroundColor3 = C.box
SearchBox.PlaceholderText = "Tìm chức năng..."
SearchBox.Text = ""
SearchBox.TextColor3 = WHITE
SearchBox.PlaceholderColor3 = C.sub
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 12
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = Main
local SearchCorner = Instance.new("UICorner")
SearchCorner.CornerRadius = UDim.new(0, 9)
SearchCorner.Parent = SearchBox

-- cột tab + nội dung
local SIDE_W = 270
local Side = Instance.new("ScrollingFrame")
Side.Size = UDim2.new(0, SIDE_W, 1, -166)
Side.Position = UDim2.fromOffset(14, 154)
Side.BackgroundColor3 = C.side
Side.BorderSizePixel = 0
Side.ScrollBarThickness = 3
Side.CanvasSize = UDim2.new(0, 0, 0, 0)
Side.AutomaticCanvasSize = Enum.AutomaticSize.Y
Side.Parent = Main
local SideCorner = Instance.new("UICorner")
SideCorner.CornerRadius = UDim.new(0, 10)
SideCorner.Parent = Side
local SideLayout = Instance.new("UIListLayout"); SideLayout.Padding = UDim.new(0, 8); SideLayout.Parent = Side

local Page = Instance.new("ScrollingFrame")
Page.Size = UDim2.new(1, -(SIDE_W + 42), 1, -166)
Page.Position = UDim2.fromOffset(SIDE_W + 28, 154)
Page.BackgroundColor3 = C.box
Page.BorderSizePixel = 0
Page.ScrollBarThickness = 4
Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
Page.CanvasSize = UDim2.new(0, 0, 0, 0)
Page.Parent = Main
local PageCorner = Instance.new("UICorner")
PageCorner.CornerRadius = UDim.new(0, 10)
PageCorner.Parent = Page
local PageLayout = Instance.new("UIListLayout"); PageLayout.Padding = UDim.new(0, 9); PageLayout.Parent = Page

-- ================= NỘI DUNG TAB (theo danh sách bạn cung cấp) =================
local Tabs = {
	{"Shop", {
		"Đổi mã", "Mua khóa đá lửa kép", "Mua pháo", "Cuộc đua lại", "Mua Cyborg đua", "Mua ma cà rồng đua",
		"võ Chân đen", "Điện", "Karate Người Cá", "Hơi thở rồng", "siêu nhân", "Bước chết", "Móng vuốt điện",
		"Karate cá mập", "nhà rồng", "Thiên Chúa con người", "nghệ thuật lạc quan",
		"Abilities Shop Skyjump ($10.000 Mua)", "Buso Haki (Mua $25,000)", "Câu hỏi (100.000 đô la Beli)",
		"Haki quan sát ($750.000 Mua)",
	}},
	{"Thông tin", {
		"Tham gia thư rác", "Sao chép mà công việc", "Máy chủ hợp tác", "Máy chủ họp ít người hơn",
	}},
	{"LocalPlayer", {
		"Dùng Tween", "Sửa lỗi trò chơi nút UI", "Tải cấu hình trong Web", "Hiển thị mục",
		"Mở cửa hàng trái ác quỷ", "Mở cửa hàng trái ác quỷ Mirage", "Thống kê tự động",
		"Dịch chuyển đến Npc", "Dịch chuyển đến đảo", "Ảo ảnh dịch chuyển", "Dịch chuyển đảo thời tiền sử",
	}},
	{"Chiến đấu", {
		"Sử dụng Kỹ năng + M1 (Trái Blox)", "Sát thương gấp đôi (Quả Blox)", "Tấn công không có hoạt hình",
		"Chỉ giết núi lửa Aura", "Nhấp chuột tự động", "Tiêu diệt hào quang bằng DragonStorm",
		"Nhanh chóng tiêu diệt Aura Dragon Storm (RỦI RO)", "Tự động bật Buso", "Tự động bật quan sát",
		"Tự động bật V3", "Tự động bật V4", "Dịch chuyển Y nếu máu thấp", "Dịch chuyển khoảng cách Y",
		"Tween Safe nếu có Vật phẩm", "Sử dụng Cổng Dịch chuyển", "Sử dụng Dịch chuyển tại nhà",
		"Mang theo đám đông", "FastTween (rủi ro)", "Sử dụng kỹ năng nhanh không giữ",
	}},
	{"Setting Farm", {}},
	{"Farming", {
		"Ignore Summon and Attack Katakuri", "Ignore Summon and Attack Tyrant of the sky",
		"Hop Find Katakuri", "Hop Find Less Eyes for Tyrant",
		"Auto Quest (Katakuri/Bone/Tyrant)", "Start Farm",
		"Nhiệm vụ tự động (Katakuri/Xương/Bạo chúa)", "Bắt đầu trang trại", "Làm chủ trang trại",
		"Vật liệu trang trại",
	}},
	{"Stack Farming", {
		"Ô tô thế giới mới", "Ô tô thế giới thứ ba", "Dịch chuyển đến trái cây",
		"Thu thập trái cây ngay lập tức (RỦI RO)", "Dịch chuyển đến trái cây (Chỉ sinh sản tự nhiên)",
		"Nhà máy ô tô", "Tự động đột kích cướp biển", "Thợ săn ưu tú tự động",
		"Thợ săn tinh nhuệ của máy chủ Hop", "Bàn phím cảm ứng tự động Haki", "Tự động triệu hồi Rip Indra",
		"Tấn công Rip Indra", "Tấn công linh hồn Reaper", "Triệu hồi linh hồn Reaper",
		"Tấn công vua bột", "Triệu hồi vua bột", "Tấn công râu đen", "Triệu hồi râu đen",
	}},
	{"Computer Vision", {
        "OpenCV image detection",
    }},
	{"Farming Khác", {
		"Giá trị thu thập rương để nhảy 30", "Nhảy ngực tự động", "Dịch chuyển tức thời (Rủi ro)",
		"Rương tự động", "Mua chip và tấn công tự động", "Tự động quan sát UP V2", "Quan sát trang trại",
		"Quan sát trang trại (Hop Server)", "Độ trễ quan sát trang trại 5", "Làm mới ông chủ",
		"Giết Boss", "Nhận nhiệm vụ Boss", "Giết tất cả ông chủ", "Hop Server Tìm Boss",
	}},
	{"Trái & Raid", {
		"Trái ác quỷ ngẫu nhiên", "Cửa hàng trái cây tự động", "Tự động đóng giao diện Gacha",
		"Nhận trái cây trong kho ở mức thấp Beli", "Tự động đột kích", "Đảo Instantkill 4-5 Đột kích",
		"Tự động đánh thức trái cây",
	}},
	{"Sea Event", {
		"Select Zone", "Sử dụng Dragonstorm cho sự kiện trên biển", "Sử dụng Guitar Click M1 Skull cho sự kiện trên biển",
		"Tự động thay đổi Dragonstorm với Skull Guitar", "Sử dụng Click M1 Fruit cho sự kiện biển",
		"Đặt lại nhân vật Mua Thuyền", "Kỹ năng né tránh khủng bố tự động", "Kỹ năng tự động né tránh Seabeast",
		"Thuyền dịch chuyển CFrame khác nếu biển động", "Sự kiện Tween Until Have Sea",
		"Sẽ quay lại khi đi được hơn 15km", "Sự Kiện Auto Sea Cùng Bạn Bè", "Sửa chữa tàu Ur",
		"Sự kiện biển tự động", "Tự động tìm ảo ảnh", "Dịch chuyển đến đảo Kitsune",
		"Đảo Kitsune tự động sinh sản", "Tự động triệu hồi Soul Ember", "Tự động thu thập Soul Ember",
		"Giao dịch tự động Azure Ember", "Mua gián điệp", "Dịch chuyển thuyền đến vị trí hiện tại",
		"Gián điệp mua tự động", "Auto Mua Thuyền Beast Hunter", "Tự động ngồi lên thuyền trống của bạn",
		"Đa Tìm Leviathan", "Tự động tìm Leviathan", "Phá hủy đá", "Tự động hủy IDK",
		"Tự động khởi động Leviathan", "Tấn công đa phân đoạn Leviathan 3000", "Tự động tấn công Leviathan",
		"Sử dụng Click M1 Fruit Leviathan", "Sử dụng DragonStorm Leviathan",
		"Sử dụng Đàn Guitar Leviathan Click M1 Skull", "Lái tàu cao tốc tự động 300", "Lái Thuyền Đến Tiki",
		"Lái Thuyền Tới Hydra", "Thuyền bay", "Bảo vệ thuyền", "Đổi tàu cao tốc", "FastTweenBoat (rủi ro)",
	}},
}

-- ================= BUILD UI =================
local function MakeToggle(parent, label, order)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -14, 0, 66)
	row.LayoutOrder = order
	row.BackgroundColor3 = C.card
    row.BackgroundTransparency = 0.08
	row.Text = ""
	row.AutoButtonColor = true
	row.Parent = parent
    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 9)
    rowCorner.Parent = row

	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -100, 1, 0)
	txt.Position = UDim2.fromOffset(18, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = WHITE
	txt.Font = Enum.Font.Gotham
	txt.TextSize = 17
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.TextTruncate = Enum.TextTruncate.AtEnd
	txt.Parent = row

	local state = Instance.new("TextLabel")
	state.Size = UDim2.fromOffset(42, 42)
	state.Position = UDim2.new(1, -58, 0.5, -21)
	state.TextColor3 = WHITE
	state.Font = Enum.Font.GothamBold
	state.TextSize = 14
	state.Parent = row
	local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 6); sc.Parent = state

	local function refresh()
		local on = Config[label] == true
		state.Text = on and "✓" or ""
		state.BackgroundColor3 = on and C.on or C.off
        state.BorderSizePixel = 2
        state.BorderColor3 = Color3.fromRGB(245, 202, 86)
	end
	refresh()

	row.MouseButton1Click:Connect(function()
		Config[label] = not (Config[label] == true)
		refresh()
	end)
end

local currentItems = {}
local function ShowTab(items)
	currentItems = items
	for _, c in ipairs(Page:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	local filter = string.lower(SearchBox.Text)
	local order = 0
	for _, name in ipairs(items) do
		if filter == "" or string.find(string.lower(name), filter, 1, true) then
			order += 1
			MakeToggle(Page, name, order)
		end
	end
    if items == Tabs[5][2] then
        local methods = {
            "Level Farm",
            "Farm Bones",
            "Farm Katakuri",
            "Farm Tyrant of the Skies",
            "Aura Farm"
        }
        Config.FarmMethod = Config.FarmMethod or methods[1]

        local sectionTitle = Instance.new("TextLabel")
        sectionTitle.Size = UDim2.new(1, -14, 0, 42)
        sectionTitle.LayoutOrder = 1
        sectionTitle.BackgroundTransparency = 1
        sectionTitle.Text = "SETTING FARM"
        sectionTitle.TextColor3 = C.on
        sectionTitle.Font = Enum.Font.GothamBold
        sectionTitle.TextSize = 18
        sectionTitle.TextXAlignment = Enum.TextXAlignment.Left
        sectionTitle.Parent = Page

        local methodButton = Instance.new("TextButton")
        methodButton.Name = "SelectMethodFarm"
        methodButton.Size = UDim2.new(1, -14, 0, 54)
        methodButton.LayoutOrder = 2
        methodButton.BackgroundColor3 = C.card
        methodButton.TextColor3 = WHITE
        methodButton.Font = Enum.Font.GothamBold
        methodButton.TextSize = 16
        methodButton.Text = "Select Method Farm:  " .. Config.FarmMethod .. "   ▼"
        methodButton.Parent = Page
        local methodCorner = Instance.new("UICorner")
        methodCorner.CornerRadius = UDim.new(0, 9)
        methodCorner.Parent = methodButton
        local methodStroke = Instance.new("UIStroke")
        methodStroke.Color = C.on
        methodStroke.Thickness = 1
        methodStroke.Parent = methodButton

        local optionsFrame = Instance.new("Frame")
        optionsFrame.Name = "FarmMethodOptions"
        optionsFrame.Size = UDim2.new(1, -14, 0, #methods * 43)
        optionsFrame.LayoutOrder = 3
        optionsFrame.BackgroundColor3 = C.box
        optionsFrame.Visible = false
        optionsFrame.Parent = Page
        local optionsCorner = Instance.new("UICorner")
        optionsCorner.CornerRadius = UDim.new(0, 8)
        optionsCorner.Parent = optionsFrame
        local optionsStroke = Instance.new("UIStroke")
        optionsStroke.Color = C.on
        optionsStroke.Thickness = 1
        optionsStroke.Parent = optionsFrame
        local optionsLayout = Instance.new("UIListLayout")
        optionsLayout.Padding = UDim.new(0, 1)
        optionsLayout.Parent = optionsFrame

        for index, methodName in ipairs(methods) do
            local option = Instance.new("TextButton")
            option.Name = "FarmMethod_" .. tostring(index)
            option.Size = UDim2.new(1, 0, 0, 42)
            option.LayoutOrder = index
            option.BackgroundColor3 = methodName == Config.FarmMethod and C.on or C.card
            option.TextColor3 = WHITE
            option.Font = Enum.Font.Gotham
            option.TextSize = 16
            option.Text = methodName
            option.Parent = optionsFrame
            option.MouseButton1Click:Connect(function()
                Config.FarmMethod = methodName
                methodButton.Text = "Select Method Farm:  " .. methodName .. "   ▼"
                optionsFrame.Visible = false
                for _, child in ipairs(optionsFrame:GetChildren()) do
                    if child:IsA("TextButton") then
                        child.BackgroundColor3 = child.Text == methodName and C.on or C.card
                    end
                end
            end)
        end

        methodButton.MouseButton1Click:Connect(function()
            optionsFrame.Visible = not optionsFrame.Visible
        end)

        local function makeNumberSetting(labelText, configKey, defaultValue, minValue, maxValue, order)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -14, 0, 58)
            row.LayoutOrder = order
            row.BackgroundColor3 = C.card
            row.Parent = Page
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 9)
            corner.Parent = row

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -190, 1, 0)
            label.Position = UDim2.fromOffset(16, 0)
            label.BackgroundTransparency = 1
            label.Text = labelText
            label.TextColor3 = WHITE
            label.Font = Enum.Font.GothamBold
            label.TextSize = 15
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = row

            Config[configKey] = tonumber(Config[configKey]) or defaultValue
            local box = Instance.new("TextBox")
            box.Size = UDim2.fromOffset(150, 40)
            box.Position = UDim2.new(1, -164, 0.5, -20)
            box.BackgroundColor3 = C.box
            box.TextColor3 = WHITE
            box.PlaceholderText = tostring(defaultValue)
            box.Text = tostring(Config[configKey])
            box.ClearTextOnFocus = false
            box.Font = Enum.Font.GothamBold
            box.TextSize = 16
            box.Parent = row
            box.FocusLost:Connect(function()
                local value = tonumber(box.Text)
                if value and value >= minValue and value <= maxValue then
                    Config[configKey] = value
                else
                    box.Text = tostring(Config[configKey])
                end
            end)
        end

        makeNumberSetting("Distance Farm Aura", "DistanceFarmAura", 300, 0, 2000, 4)
        makeNumberSetting("Max Missing Tyrant Eyes", "MaxMissingTyrantEyes", 0, 0, 100, 5)
    end

    if items == Tabs[8][2] then
        local remote = game:GetService("ReplicatedStorage"):FindFirstChild("WokongCVRemote")
        local cvInfo = Instance.new("TextLabel")
        cvInfo.Size = UDim2.new(1, -14, 0, 76)
        cvInfo.LayoutOrder = 200
        cvInfo.BackgroundColor3 = C.card
        cvInfo.TextColor3 = WHITE
        cvInfo.Font = Enum.Font.Gotham
        cvInfo.TextSize = 15
        cvInfo.TextWrapped = true
        cvInfo.Text = "OpenCV bridge: waiting. Run the Python service and the Studio server script."
        cvInfo.Parent = Page

        local cvButton = Instance.new("TextButton")
        cvButton.Size = UDim2.new(1, -14, 0, 54)
        cvButton.LayoutOrder = 201
        cvButton.BackgroundColor3 = C.off
        cvButton.TextColor3 = WHITE
        cvButton.Font = Enum.Font.GothamBold
        cvButton.TextSize = 16
        cvButton.Text = "Start image scan"
        cvButton.Parent = Page

        local cvEnabled = false
        cvButton.MouseButton1Click:Connect(function()
            remote = game:GetService("ReplicatedStorage"):FindFirstChild("WokongCVRemote")
            if not remote then
                cvInfo.Text = "Bridge RemoteFunction missing. Add WokongCV_Server.server.lua to ServerScriptService."
                return
            end
            local ok, result = pcall(function()
                return remote:InvokeServer(cvEnabled and "disable" or "enable")
            end)
            if ok and result and result.ok then
                cvEnabled = not cvEnabled
                cvButton.Text = cvEnabled and "Stop image scan" or "Start image scan"
                cvButton.BackgroundColor3 = cvEnabled and C.on or C.off
                cvInfo.Text = result.message
            else
                cvInfo.Text = "Cannot connect to Python. Check localhost, token and HTTP settings."
            end
        end)

        task.spawn(function()
            while cvInfo.Parent do
                remote = game:GetService("ReplicatedStorage"):FindFirstChild("WokongCVRemote")
                if remote then
                    local ok, result = pcall(function()
                        return remote:InvokeServer("status")
                    end)
                    if ok and result then
                        local targetLine = result.found
                            and ("FOUND at " .. tostring(result.x) .. ", " .. tostring(result.y))
                            or "Target not found"
                        cvInfo.Text = tostring(result.message) .. "\\n" .. targetLine
                            .. " | confidence: " .. tostring(result.confidence)
                    end
                end
                task.wait(1)
            end
        end)
    end
end

local sideButtons = {}
for i, tab in ipairs(Tabs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -12, 0, 48)
	b.LayoutOrder = i
	b.BackgroundColor3 = C.card
	b.Text = tab[1]
	b.TextColor3 = WHITE
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.Parent = Side
	sideButtons[i] = b
	b.MouseButton1Click:Connect(function()
		for _, sb in ipairs(sideButtons) do sb.BackgroundColor3 = C.card end
		b.BackgroundColor3 = C.off
		ShowTab(tab[2])
	end)
end
sideButtons[1].BackgroundColor3 = C.off
ShowTab(Tabs[1][2])

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	ShowTab(currentItems)
end)

StopBtn.MouseButton1Click:Connect(function()
	BananaLogic:StopAll()
	ShowTab(currentItems)
end)

-- Performance = true thì chạy Fix Lag ngay khi mở
if Config.Performance then BoostFps() end

-- ================= RAINBOW =================
local hue = 0
RunService.Heartbeat:Connect(function(dt)
	hue = (hue + dt * 0.25) % 1
	Stroke.Color = Color3.fromRGB(225, 174, 55)
end)

-- ================= ẨN / HIỆN + GIỮ MENU TRONG MÀN HÌNH =================
local function keepMenuInside()
	local screen = Gui.AbsoluteSize
	local size = Main.AbsoluteSize
	if screen.X == 0 or size.X == 0 then return end
	local x = Main.AbsolutePosition.X
	local y = Main.AbsolutePosition.Y
	local nx = math.clamp(x, 0, math.max(0, screen.X - size.X))
	local ny = math.clamp(y, 0, math.max(0, screen.Y - size.Y))
	if nx ~= x or ny ~= y then
		Main.Position = UDim2.fromOffset(nx + size.X / 2, ny + size.Y / 2)
	end
end

local function resetMenuPosition()
	Main.Position = DEFAULT_POS
end

local function toggleMenu()
	Main.Visible = not Main.Visible
	if Main.Visible then keepMenuInside() end
end

ResetBtn.MouseButton1Click:Connect(resetMenuPosition)
Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(keepMenuInside)

-- sau khi thả chuột/ngón tay (kết thúc kéo) thì kiểm tra lại vị trí
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		keepMenuInside()
	end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == TOGGLE_KEY then toggleMenu() end
end)

-- hiện menu lần đầu
Main.Visible = true
resetMenuPosition()
keepMenuInside()
