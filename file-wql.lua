--[[============================================================
	VENICE HUB  |  DELTA EDITION  |  100% NÚT BẤM
	Aim: Head / Torso / Root / Nearest Part / Prediction / Snap / Sticky / Silent
	ESP: Drawing (box, tên, khoảng cách, thanh máu, tracer)
	FOV: tùy chỉnh màu / dày / đặc / núm kéo trực tiếp
============================================================]]--

if not game:IsLoaded() then game.Loaded:Wait() end

if getgenv().VeniceHub then
	pcall(function() getgenv().VeniceHub.Unload() end)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local EXECUTOR = (identifyexecutor and identifyexecutor()) or "Unknown"

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if workspace.CurrentCamera then Camera = workspace.CurrentCamera end
end)

local CONNS = {}
local function addConn(c) table.insert(CONNS, c) end

local CFG_PATH = "VeniceHub/delta_cfg.json"

--==================== CONFIG ====================--
local Cfg = {
	ESP = false, Box = true, Name = true, Distance = true, Health = true, Tracer = false,
	TeamCheck = true, MaxDist = 900, Color = { 0, 190, 255 },

	Aim = false, Mode = "Head", Priority = "Tâm ngắm",
	FOV = 140, Smooth = 0.12, AimDist = 1000, WallCheck = false,
	FOVCircle = true, FOVColor = { 0, 190, 255 }, FOVThick = 1.5,
	FOVFill = false, FOVHandle = true,
}

local function cfgColor()
	return Color3.fromRGB(Cfg.Color[1], Cfg.Color[2], Cfg.Color[3])
end

local function fovColor()
	return Color3.fromRGB(Cfg.FOVColor[1], Cfg.FOVColor[2], Cfg.FOVColor[3])
end

local Sticky = { target = nil }
local prevMouse = nil

local function getChar(plr)
	local c = plr.Character
	if not c then return nil end
	local hum = c:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	return c, hum
end

local function sameTeam(plr)
	return plr.Team ~= nil and LP.Team ~= nil and plr.Team == LP.Team
end

local function hudParent()
	return (gethui and gethui()) or CoreGui
end

--==================== HUD ====================--
local hud = Instance.new("ScreenGui")
hud.Name = "VeniceHUD"
hud.IgnoreGuiInset = true
hud.ResetOnSpawn = false
hud.DisplayOrder = 10
hud.Parent = hudParent()

local fovCircle = Drawing and Drawing.new("Circle") or nil
if fovCircle then
	fovCircle.NumSides = 72
	fovCircle.Transparency = 1
	fovCircle.Visible = false
end

-- Núm kéo chỉnh FOV
local fovGrip = Instance.new("Frame")
fovGrip.Size = UDim2.fromOffset(26, 26)
fovGrip.AnchorPoint = Vector2.new(0.5, 0.5)
fovGrip.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
fovGrip.BackgroundTransparency = 0.15
fovGrip.BorderSizePixel = 0
fovGrip.Visible = false
fovGrip.Parent = hud
Instance.new("UICorner", fovGrip).CornerRadius = UDim.new(1, 0)
local fovGripStroke = Instance.new("UIStroke", fovGrip)
fovGripStroke.Color = fovColor()
fovGripStroke.Thickness = 2

local fovGripDot = Instance.new("Frame")
fovGripDot.Size = UDim2.fromOffset(8, 8)
fovGripDot.AnchorPoint = Vector2.new(0.5, 0.5)
fovGripDot.Position = UDim2.fromScale(0.5, 0.5)
fovGripDot.BackgroundColor3 = fovColor()
fovGripDot.BorderSizePixel = 0
fovGripDot.Parent = fovGrip
Instance.new("UICorner", fovGripDot).CornerRadius = UDim.new(1, 0)

local elFov

local function syncFOV()
	if fovCircle then
		fovCircle.Color = fovColor()
		fovCircle.Thickness = Cfg.FOVThick
		fovCircle.Filled = Cfg.FOVFill
		fovCircle.Transparency = Cfg.FOVFill and 0.85 or 1
		fovCircle.Radius = Cfg.FOV
		fovCircle.Position = Camera.ViewportSize / 2
		fovCircle.Visible = Cfg.Aim and Cfg.FOVCircle
	end

	fovGrip.Visible = Cfg.Aim and Cfg.FOVHandle
	fovGrip.Position = UDim2.fromOffset(
		Camera.ViewportSize.X / 2 + Cfg.FOV,
		Camera.ViewportSize.Y / 2
	)
	fovGripStroke.Color = fovColor()
	fovGripDot.BackgroundColor3 = fovColor()
end

--==================== NÚT MỞ MENU (vuông bo tròn) ====================--
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.fromOffset(56, 56)
openBtn.Position = UDim2.fromOffset(16, 120)
openBtn.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
openBtn.BackgroundTransparency = 0.08
openBtn.Text = ""
openBtn.BorderSizePixel = 0
openBtn.AutoButtonColor = false
openBtn.Parent = hud
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 18)

local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Color = cfgColor()
openStroke.Thickness = 1.2
openStroke.Transparency = 0.35

-- Icon 3 gạch
for i = 1, 3 do
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(22, 2.5)
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.new(0.5, 0, 0.5, (i - 2) * 7)
	bar.BackgroundColor3 = cfgColor()
	bar.BorderSizePixel = 0
	bar.Parent = openBtn
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
end

local function recolorOpenBtn()
	openStroke.Color = cfgColor()
	for _, bar in ipairs(openBtn:GetChildren()) do
		if bar:IsA("Frame") then bar.BackgroundColor3 = cfgColor() end
	end
end

-- Nút AIM
local aimBtn = Instance.new("TextButton")
aimBtn.Size = UDim2.fromOffset(88, 88)
aimBtn.AnchorPoint = Vector2.new(1, 0.5)
aimBtn.Position = UDim2.new(1, -18, 0.5, -30)
aimBtn.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
aimBtn.BackgroundTransparency = 0.25
aimBtn.TextColor3 = cfgColor()
aimBtn.Font = Enum.Font.GothamBold
aimBtn.TextSize = 15
aimBtn.Text = "AIM"
aimBtn.BorderSizePixel = 0
aimBtn.AutoButtonColor = false
aimBtn.Parent = hud
Instance.new("UICorner", aimBtn).CornerRadius = UDim.new(1, 0)
local aimStroke = Instance.new("UIStroke", aimBtn)
aimStroke.Color = cfgColor()
aimStroke.Thickness = 1.5
aimStroke.Transparency = 0.35

local aimModeBtn = Instance.new("TextButton")
aimModeBtn.Size = UDim2.fromOffset(88, 26)
aimModeBtn.AnchorPoint = Vector2.new(1, 0.5)
aimModeBtn.Position = UDim2.new(1, -18, 0.5, 40)
aimModeBtn.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
aimModeBtn.BackgroundTransparency = 0.25
aimModeBtn.TextColor3 = Color3.fromRGB(170, 178, 190)
aimModeBtn.Font = Enum.Font.GothamBold
aimModeBtn.TextSize = 11
aimModeBtn.Text = "KIỂU: GIỮ"
aimModeBtn.BorderSizePixel = 0
aimModeBtn.AutoButtonColor = false
aimModeBtn.Parent = hud
Instance.new("UICorner", aimModeBtn).CornerRadius = UDim.new(0, 8)

local aimTouchMode = "Giữ"

--==================== ESP (DRAWING) ====================--
local espData = {}
local espReady = Drawing ~= nil

local function newBox()
	local b = Drawing.new("Square")
	b.Thickness = 1
	b.Filled = false
	b.Visible = false
	return b
end

local function newText(size)
	local t = Drawing.new("Text")
	t.Size = size
	t.Center = true
	t.Outline = true
	t.OutlineColor = Color3.new(0, 0, 0)
	t.Visible = false
	return t
end

local function destroyESP(plr)
	local d = espData[plr]
	if not d then return end
	for _, o in pairs(d) do
		pcall(function() o:Remove() end)
	end
	espData[plr] = nil
end

local function ensureESP(plr)
	local d = espData[plr]
	if d then return d end
	if not espReady then return nil end

	d = {
		Box = newBox(),
		HpBg = newBox(),
		HpFill = Drawing.new("Square"),
		Name = newText(13),
		Dist = newText(11),
		Trace = Drawing.new("Line"),
	}
	d.HpFill.Filled = true
	d.HpFill.Thickness = 0
	d.HpFill.Visible = false
	d.Trace.Thickness = 1.5
	d.Trace.Visible = false

	local c = cfgColor()
	d.Box.Color = c
	d.HpBg.Color = Color3.new(0, 0, 0)
	d.HpBg.Thickness = 1
	d.Name.Color = c
	d.Dist.Color = Color3.new(1, 1, 1)
	d.Trace.Color = c

	espData[plr] = d
	return d
end

local function recolorESP()
	local c = cfgColor()
	for _, d in pairs(espData) do
		d.Box.Color = c
		d.Name.Color = c
		d.Trace.Color = c
	end
end

local function renderESP()
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")

	if not Cfg.ESP or not espReady then
		for plr in pairs(espData) do destroyESP(plr) end
		return
	end

	for plr, d in pairs(espData) do
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not char or not hrp or not hum or hum.Health <= 0 or plr == LP then
			destroyESP(plr)
			continue
		end

		local hide = (Cfg.TeamCheck and sameTeam(plr))
		local dist = myRoot and (myRoot.Position - hrp.Position).Magnitude or 0
		if dist > Cfg.MaxDist then hide = true end

		if hide then
			d.Box.Visible = false
			d.Name.Visible = false
			d.Dist.Visible = false
			d.HpBg.Visible = false
			d.HpFill.Visible = false
			d.Trace.Visible = false
			continue
		end

		local top = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.4, 0))
		local bottom = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.4, 0))
		local height = math.abs(bottom.Y - top.Y)
		local width = height * 0.55

		if top.Z <= 0 or bottom.Z <= 0 or height < 4 then
			d.Box.Visible = false
			d.Name.Visible = false
			d.Dist.Visible = false
			d.HpBg.Visible = false
			d.HpFill.Visible = false
			d.Trace.Visible = false
			continue
		end

		local x = math.min(top.X, bottom.X) - width / 2
		local y = math.min(top.Y, bottom.Y)

		d.Box.Visible = Cfg.Box
		d.Box.Position = Vector2.new(x, y)
		d.Box.Size = Vector2.new(width, height)

		d.Name.Visible = Cfg.Name
		d.Name.Position = Vector2.new(x + width / 2, y - 16)
		d.Name.Text = plr.Name

		d.Dist.Visible = Cfg.Distance
		d.Dist.Position = Vector2.new(x + width / 2, y + height + 4)
		d.Dist.Text = math.floor(dist) .. "m"

		local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		local barH = height * pct
		d.HpBg.Visible = Cfg.Health
		d.HpBg.Position = Vector2.new(x - 6, y)
		d.HpBg.Size = Vector2.new(3, height)
		d.HpFill.Visible = Cfg.Health
		d.HpFill.Position = Vector2.new(x - 6, y + height - barH)
		d.HpFill.Size = Vector2.new(3, barH)
		d.HpFill.Color = Color3.fromRGB(
			math.floor(255 * (1 - pct) + 70 * pct),
			math.floor(70 * (1 - pct) + 230 * pct),
			90
		)

		if Cfg.Tracer then
			d.Trace.Visible = true
			d.Trace.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
			d.Trace.To = Vector2.new(x + width / 2, y + height)
		else
			d.Trace.Visible = false
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and not espData[plr] and plr.Character then
			ensureESP(plr)
		end
	end
end

--==================== AIM ENGINE ====================--
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function resolvePart(char)
	local mode = Cfg.Mode
	if mode == "Torso" then
		return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	elseif mode == "Root" then
		return char:FindFirstChild("HumanoidRootPart")
	elseif mode == "Nearest Part" then
		local center = Camera.ViewportSize / 2
		local best, bestPx = nil, math.huge
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				local p, on = Camera:WorldToViewportPoint(d.Position)
				if on then
					local px = (Vector2.new(p.X, p.Y) - center).Magnitude
					if px < bestPx then bestPx, best = px, d end
				end
			end
		end
		return best or char:FindFirstChild("Head")
	end
	return char:FindFirstChild("Head")
end

local function getTarget()
	if Sticky.target then
		local ch = getChar(Sticky.target)
		local h = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
		if h and (Camera.CFrame.Position - h.Position).Magnitude <= Cfg.AimDist then
			return Sticky.target, h
		end
		Sticky.target = nil
	end

	local center = Camera.ViewportSize / 2
	local origin = Camera.CFrame.Position
	local bestPlr, bestPart, bestMetric = nil, nil, math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == LP then continue end
		if Cfg.TeamCheck and sameTeam(plr) then continue end

		local char, hum = getChar(plr)
		if not char then continue end

		local part = resolvePart(char)
		if not part then continue end

		local dist = (origin - part.Position).Magnitude
		if dist > Cfg.AimDist then continue end

		local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
		if not onScreen then continue end

		local px = (Vector2.new(pos.X, pos.Y) - center).Magnitude
		if px > Cfg.FOV then continue end

		if Cfg.WallCheck then
			rayParams.FilterDescendantsInstances = { char, LP.Character }
			if workspace:Raycast(origin, part.Position - origin, rayParams) then continue end
		end

		local metric
		if Cfg.Priority == "Khoảng cách" then metric = dist
		elseif Cfg.Priority == "Máu" then metric = hum.Health
		else metric = px end

		if metric < bestMetric then
			bestMetric, bestPlr, bestPart = metric, plr, part
		end
	end

	if Cfg.Mode == "Sticky" and bestPlr then Sticky.target = bestPlr end
	return bestPlr, bestPart
end

local function setSilent(state)
	if state then
		prevMouse = UserInputService.MouseBehavior
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	elseif prevMouse then
		UserInputService.MouseBehavior = prevMouse
		prevMouse = nil
	end
end

local elAim
local function setAim(state)
	Cfg.Aim = state
	if not state then Sticky.target = nil end
	if Cfg.Mode == "Silent" then setSilent(state) end

	aimBtn.Text = state and "AIM ON" or "AIM"
	aimBtn.BackgroundColor3 = state and Color3.fromRGB(24, 54, 36) or Color3.fromRGB(20, 22, 27)
	aimBtn.TextColor3 = state and Color3.fromRGB(130, 255, 175) or cfgColor()
	aimStroke.Color = state and Color3.fromRGB(70, 230, 130) or cfgColor()

	if elAim then pcall(function() elAim:Change(state) end) end
	syncFOV()
end

--==================== CHẠM: NÚT AIM / KIỂU / NÚM FOV ====================--
aimModeBtn.MouseButton1Click:Connect(function()
	if aimTouchMode == "Giữ" then
		aimTouchMode = "Bật"
		aimModeBtn.Text = "KIỂU: BẬT/TẮT"
	else
		aimTouchMode = "Giữ"
		aimModeBtn.Text = "KIỂU: GIỮ"
		setAim(false)
	end
end)

aimBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		if aimTouchMode == "Giữ" then
			setAim(true)
		else
			setAim(not Cfg.Aim)
		end
	end
end)

aimBtn.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		if aimTouchMode == "Giữ" then setAim(false) end
	end
end)

-- Kéo núm để đổi FOV
local gripDrag, gripStartX, gripStartFov
fovGrip.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		gripDrag = true
		gripStartX = input.Position.X
		gripStartFov = Cfg.FOV
	end
end)
addConn(UserInputService.InputChanged:Connect(function(input)
	if not gripDrag then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement
	or input.UserInputType == Enum.UserInputType.Touch then
		Cfg.FOV = math.clamp(math.floor(gripStartFov + (input.Position.X - gripStartX)), 20, 700)
		if elFov then pcall(function() elFov:Change(Cfg.FOV) end) end
		syncFOV()
	end
end))
addConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		gripDrag = false
	end
end))

--==================== FLUX UI ====================--
local Flux = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/UI-Libs/main/fluxlib.txt"))()
local win = Flux:Window("VENICE HUB", "Delta • " .. EXECUTOR, cfgColor(), Enum.KeyCode.RightControl)

local tabVisual = win:Tab("Visual", "rbxassetid://6023426915")
local tabAim = win:Tab("Aim", "rbxassetid://6022668888")
local tabMisc = win:Tab("Misc", "rbxassetid://6023426926")

--==================== VISUAL ====================--
local elEsp = tabVisual:Toggle("ESP tổng", "Bật/tắt toàn bộ ESP", false, function(s) Cfg.ESP = s end)
tabVisual:Toggle("Khung Box", "Khung quanh nhân vật", true, function(s) Cfg.Box = s end)
tabVisual:Toggle("Hiện tên", "Tên người chơi", true, function(s) Cfg.Name = s end)
tabVisual:Toggle("Khoảng cách", "Số mét tới mục tiêu", true, function(s) Cfg.Distance = s end)
tabVisual:Toggle("Thanh máu", "Máu trên đầu mục tiêu", true, function(s) Cfg.Health = s end)
tabVisual:Toggle("Tracer", "Đường nối tới mục tiêu", false, function(s) Cfg.Tracer = s end)
tabVisual:Toggle("Bỏ qua đồng đội", "Không ESP người cùng team", true, function(s) Cfg.TeamCheck = s end)
tabVisual:Slider("Tầm ESP (studs)", "Giới hạn khoảng cách", 100, 5000, 900, function(v) Cfg.MaxDist = v end)
tabVisual:Colorpicker("Màu ESP", cfgColor(), function(c)
	Cfg.Color = { math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255) }
	recolorOpenBtn()
	if not Cfg.Aim then
		aimBtn.TextColor3 = c
		aimStroke.Color = c
	end
	recolorESP()
end)

--==================== AIM ====================--
elAim = tabAim:Toggle("Bật Aim", "Bấm công tắc để khóa mục tiêu", false, function(s)
	if s ~= Cfg.Aim then setAim(s) end
end)

tabAim:Dropdown("Kiểu Aim", {
	"Head", "Torso", "Root", "Nearest Part", "Prediction", "Snap", "Sticky", "Silent",
}, function(mode)
	local wasSilent = (Cfg.Mode == "Silent")
	Cfg.Mode = mode
	Sticky.target = nil
	if wasSilent and mode ~= "Silent" then setSilent(false) end
	if mode == "Silent" and Cfg.Aim then setSilent(true) end
end)

tabAim:Dropdown("Ưu tiên mục tiêu", { "Tâm ngắm", "Khoảng cách", "Máu" }, function(p) Cfg.Priority = p end)
tabAim:Slider("Độ mượt", "Càng nhỏ khóa càng nhanh", 2, 80, 12, function(v) Cfg.Smooth = v / 100 end)
tabAim:Slider("Tầm aim (studs)", "Bỏ qua mục tiêu xa hơn", 100, 3000, 1000, function(v) Cfg.AimDist = v end)
tabAim:Toggle("Check tường", "Chỉ aim mục tiêu nhìn thấy", false, function(s) Cfg.WallCheck = s end)

tabAim:Line()
tabAim:Label("FOV")
elFov = tabAim:Slider("Bán kính FOV", "Hoặc kéo núm trên vòng FOV", 20, 700, 140, function(v)
	Cfg.FOV = v
	syncFOV()
end)
tabAim:Colorpicker("Màu FOV", fovColor(), function(c)
	Cfg.FOVColor = { math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255) }
	syncFOV()
end)
tabAim:Slider("Độ dày FOV", "Độ đậm nét viền", 1, 8, 2, function(v) Cfg.FOVThick = v; syncFOV() end)
tabAim:Toggle("FOV đặc mờ", "Tô mờ bên trong vòng", false, function(s) Cfg.FOVFill = s; syncFOV() end)
tabAim:Toggle("Hiện vòng FOV", "Vẽ vòng tròn tâm màn hình", true, function(s) Cfg.FOVCircle = s; syncFOV() end)
tabAim:Toggle("Núm kéo FOV", "Hiện núm chỉnh bán kính", true, function(s) Cfg.FOVHandle = s; syncFOV() end)

--==================== MISC ====================--
local guiScale = 1
local applyScale

tabMisc:Button("Reset tỉ lệ GUI", "Về kích thước chuẩn", function()
	guiScale = 1
	if applyScale then applyScale() end
end)

tabMisc:Button("Lưu cấu hình", "Ghi vào " .. CFG_PATH, function()
	if not writefile then return end
	if makefolder then pcall(makefolder, "VeniceHub") end
	pcall(writefile, CFG_PATH, HttpService:JSONEncode(Cfg))
	Flux:Notification("Đã lưu cấu hình.", "OK")
end)

tabMisc:Button("Tải cấu hình", "Đọc lại cấu hình đã lưu", function()
	if not (isfile and readfile and isfile(CFG_PATH)) then
		Flux:Notification("Chưa có file cấu hình.", "OK")
		return
	end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CFG_PATH)) end)
	if not ok or type(data) ~= "table" then return end
	for k, v in pairs(data) do
		if Cfg[k] ~= nil and type(v) == type(Cfg[k]) then Cfg[k] = v end
	end
	pcall(function() elEsp:Change(Cfg.ESP) end)
	pcall(function() elFov:Change(Cfg.FOV) end)
	setAim(Cfg.Aim)
	recolorOpenBtn()
	recolorESP()
	syncFOV()
	Flux:Notification("Đã tải cấu hình.", "OK")
end)

tabMisc:Label("Chạm ô vuông góc trái để mở / đóng menu.")
tabMisc:Label("Chạm nút AIM để ngắm, kéo núm trên vòng FOV để chỉnh.")
tabMisc:Button("UNLOAD", "Tắt script và dọn sạch", function()
	if getgenv().VeniceHub then getgenv().VeniceHub.Unload() end
end)

--==================== FIT MOBILE + ZOOM ====================--
task.spawn(function()
	local sg
	for _ = 1, 50 do
		sg = CoreGui:FindFirstChild("FluxLib") or (LP.PlayerGui and LP.PlayerGui:FindFirstChild("FluxLib"))
		if sg then break end
		task.wait(0.1)
	end
	if not sg then return end

	local main = sg:FindFirstChild("MainFrame", true)
	if not main then return end

	local scaleObj = Instance.new("UIScale")
	scaleObj.Parent = main

	local base = 1
	local function fit()
		local vp = Camera.ViewportSize
		base = math.min(vp.X / 740, vp.Y / 520, 1) * 0.95
		if base <= 0 then base = 1 end
	end
	applyScale = function()
		scaleObj.Scale = math.clamp(base * guiScale, 0.3, 1.6)
	end
	fit()
	applyScale()

	addConn(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		fit()
		applyScale()
	end))

	local function zoomBtn(text, y, delta)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(26, 26)
		b.Position = UDim2.new(1, -32, 0, y)
		b.BackgroundColor3 = Color3.fromRGB(30, 32, 38)
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 16
		b.Text = text
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.ZIndex = 50
		b.Parent = main
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
		b.MouseButton1Click:Connect(function()
			guiScale = math.clamp(guiScale + delta, 0.6, 1.6)
			applyScale()
		end)
	end
	zoomBtn("+", 46, 0.15)
	zoomBtn("−", 76, -0.15)

	local grip = Instance.new("TextButton")
	grip.Size = UDim2.fromOffset(26, 26)
	grip.Position = UDim2.new(1, -32, 1, -76)
	grip.BackgroundTransparency = 1
	grip.Text = "◢"
	grip.TextColor3 = Color3.fromRGB(200, 205, 215)
	grip.TextSize = 16
	grip.AutoButtonColor = false
	grip.ZIndex = 51
	grip.Parent = main

	local holding, startY, startScale
	grip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
			holding = true
			startY = input.Position.Y
			startScale = guiScale
		end
	end)
	addConn(UserInputService.InputChanged:Connect(function(input)
		if not holding then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
			guiScale = math.clamp(startScale + (input.Position.Y - startY) / 400, 0.6, 1.6)
			applyScale()
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
			holding = false
		end
	end))

	openBtn.MouseButton1Click:Connect(function()
		main.Visible = not main.Visible
	end)

	local dragging, dragStart, startPos
	openBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = openBtn.Position
		end
	end)
	addConn(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
			local d = input.Position - dragStart
			openBtn.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end)

--==================== LOOPS ====================--
addConn(RunService.RenderStepped:Connect(function(dt)
	renderESP()
	syncFOV()

	if not Cfg.Aim then return end

	local _, part = getTarget()
	if not part then return end

	local goal = part.Position
	if Cfg.Mode == "Prediction" then
		local ping = 0.06
		pcall(function() ping = LP:GetNetworkPing() end)
		goal = goal + part.AssemblyLinearVelocity * math.clamp(ping + 0.06, 0.02, 0.45)
	end

	if Cfg.Mode == "Silent" then
		if not mousemoverel then return end
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		local p, on = Camera:WorldToViewportPoint(goal)
		if on then
			local d = Vector2.new(p.X, p.Y) - Camera.ViewportSize / 2
			mousemoverel(d.X * 0.45, d.Y * 0.45)
		end
		return
	end

	local alpha = (Cfg.Mode == "Snap") and 1
		or (1 - math.exp(-dt / math.max(Cfg.Smooth, 0.01)))
	Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, goal), alpha)
end))

--==================== EVENTS ====================--
local function hookPlayer(plr)
	addConn(plr.CharacterAdded:Connect(function()
		task.wait(0.4)
		destroyESP(plr)
	end))
end

for _, plr in ipairs(Players:GetPlayers()) do hookPlayer(plr) end
addConn(Players.PlayerAdded:Connect(hookPlayer))
addConn(Players.PlayerRemoving:Connect(destroyESP))
addConn(LP.CharacterAdded:Connect(function()
	Sticky.target = nil
end))

--==================== UNLOAD ====================--
local function unload()
	for plr in pairs(espData) do destroyESP(plr) end
	if fovCircle then pcall(function() fovCircle:Remove() end) end
	setSilent(false)
	for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
	hud:Destroy()
	local sg = CoreGui:FindFirstChild("FluxLib") or (LP.PlayerGui and LP.PlayerGui:FindFirstChild("FluxLib"))
	if sg then sg:Destroy() end
	getgenv().VeniceHub = nil
end

getgenv().VeniceHub = { Unload = unload }

syncFOV()
if not espReady then
	Flux:Notification("Thiếu Drawing API — ESP sẽ trống.", "Delta")
end