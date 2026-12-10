local VD_LOADER=[==[
-- VuDong: file nạp menu tự động (do script tự tạo, đừng sửa)
local MAIN_FILE = "VuDongScript.lua"
local FLAG_FILE = "VuDong_AutoBatLai.txt"
if not game:IsLoaded() then game.Loaded:Wait() end
local okFlag, flag = pcall(function()
	if isfile and readfile and isfile(FLAG_FILE) then return readfile(FLAG_FILE) end
end)
if okFlag and type(flag) == "string" and string.find(string.lower(flag), "off", 1, true) then
	return
end
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
while not lp do
	task.wait(0.1)
	lp = Players.LocalPlayer
end
if lp:GetAttribute("VuDongLoader") then
	return -- đã có một file nạp khác chạy rồi (autoexec + hẹn giờ chạy trùng nhau)
end
lp:SetAttribute("VuDongLoader", true)
local function queueSelf()
	local q = queue_on_teleport or (syn and syn.queue_on_teleport)
	if q then
		q('local ok, s = pcall(readfile, "VuDong_Loader.lua") if ok and type(s) == "string" then local f = loadstring(s) if f then f() end end')
	end
end
pcall(queueSelf)
pcall(function()
	lp.OnTeleport:Connect(function(state)
		if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then pcall(queueSelf) end
	end)
end)
local pg = lp:WaitForChild("PlayerGui", 30)
task.wait(1.5)
local okSrc, src = pcall(function() return readfile(MAIN_FILE) end)
if not okSrc or type(src) ~= "string" or src == "" then
	warn("[VuDong Loader] Không đọc được file " .. MAIN_FILE)
	return
end
if pg then
	pcall(function()
		local old = pg:FindFirstChild("VuDongScriptUI")
		if old then old:Destroy() end
	end)
end
local fn, err = loadstring(src)
if not fn then
	warn("[VuDong Loader] Lỗi nạp menu: " .. tostring(err))
	return
end
local ok, e = pcall(fn)
if not ok then warn("[VuDong Loader] Lỗi chạy menu: " .. tostring(e)) end
]==]local VD_BODY=[=====[
--[[
	Vu Dong Script – Menu giao diện (chỉ UI) cho Roblox Studio
	Cách dùng:
	  1. Studio → StarterGui → Insert Object → LocalScript
	  2. Dán toàn bộ code này vào LocalScript
	  3. Gắn logic game CỦA BẠN vào bảng Callbacks bên dưới
	Mỗi tab ở thanh bên trái là MỘT TRANG RIÊNG: Thông Tin, Player,
	ESP, Cài Đặt. Bấm tab nào thì chỉ hiện nội dung của tab đó.
	Phím RightShift: ẩn / hiện menu. Kéo thanh tiêu đề để di chuyển.
	Nút TRÒN bên trái màn hình (ảnh avatar phủ kín nút): bấm để ẩn / hiện menu chính, kéo để đổi vị trí.
	Cài Đặt → Chuẩn Đoán: bảng FPS / Ping / bộ nhớ / vị trí / máu, log console, chép đường dẫn vật, quét Remote - giúp viết & gỡ lỗi script.
	Cài Đặt → Quét Map: đọc & liệt kê TOÀN BỘ vật trong map (tên, loại, đường dẫn, vị trí, kích thước), lọc theo loại / bán kính, hiện nhãn 3D, sao chép / lưu file .txt / in console - để viết script dễ hơn.
	Cài Đặt → Quét Vật Phẩm: tìm vật nhặt được (Prompt / Click / chạm), Tool rơi trong map, vật có tên giống vật phẩm (coin, gem, potion...), đồ trong Túi Đồ và kho ReplicatedStorage; lọc theo loại / bán kính, nhãn 3D, chép từng phần / lưu file .txt / in console.
	Chữ menu: TOÀN BỘ chữ đổi 7 màu cầu vồng nhấp nháy (đỏ, cam, vàng, lục, lam, chàm, tím). Bật / tắt ở Cài Đặt → Chữ 7 Màu Nhấp Nháy; chỉnh tốc độ TEXT_STEP, kiểu TEXT_WAVE ở cuối file.
	Cài Đặt: có thêm công tắc Tăng FPS 120 (giảm đồ họa + mở khóa 120 FPS nếu executor hỗ trợ setfpscap).
	Player: God Mode, Speed Hack (thanh trượt SPEED_MIN..SPEED_MAX), Jump Power (thanh trượt JUMP_MIN..JUMP_MAX), Full Health, Tàn Hình, Đi Xuyên Tường (Noclip), Bay (Fly - chuyển từ FlyGuiV3 của XNEO: thanh trượt Tốc Độ Bay + 2 nút nổi ▲ ▼ để lên / xuống) đã hoạt động.
Bản Script Để Quét: ĐÃ XÓA 3 bản (Bản Tiếng Việt, Bản V2, Bản V1), hiện chưa có nút "Khởi Chạy" nào. Mỗi bản dùng kèm sau khi lên menu có 1 tab vuông ẨN / HIỆN RIÊNG (mang icon của bản đó, kéo thả được, nằm dưới tab 🧩); tab 🧩 ẩn / hiện TẤT CẢ. Thêm bản mới bằng addLauncher(...) trong khối Tab: Bản Script Để Quét.
Các Chức Năng Quét (gọn cho điện thoại): chia TAB theo từng bản dùng kèm (icon + số chức năng), lưới 2 cột, BẤM VÀO CẢ Ô để bấm hộ, chia trang bằng nút to, ô tìm có ✕, nút 🔄 Quét Lại / 🧪 Quét Sâu ngay hàng tab; chỉnh SC.PAGE / SC.COLS / SC.CELL_H.
DỊCH TÊN CHỨC NĂNG: tên chức năng quét được mà là tiếng Anh thì tự dịch sang tiếng Việt trên ô (tên tiếng Việt giữ nguyên). Từ điển có sẵn bảng SC.D (tự thêm từ), tên còn từ lạ thì hỏi Google Translate nếu executor có request. Bật / tắt ở Quét Kèm → "Dịch Chức Năng Sang Tiếng Việt" và "Dịch Online Tên Lạ (Google)"; ô tìm gõ tiếng Anh hay tiếng Việt đều tìm ra.
DỊCH MENU KÈM TIẾNG ANH: công tắc Quét Kèm → "Dịch Menu Kèm Sang Tiếng Việt" (mặc định BẬT) đổi THẲNG chữ trên chính các menu kèm tiếng Anh (V2, V1) sang tiếng Việt, kể cả chữ tạo thêm về sau; chữ ngắn dịch bằng từ điển SC.D, câu dài / từ lạ hỏi Google (cần "Dịch Online Tên Lạ"); tắt công tắc là trả lại chữ gốc; ô nhập số / chữ không bị đụng; Bản Tiếng Việt được bỏ qua (SC.T.SKIP).
CÔNG TẮC BẬT / TẮT: mỗi ô chức năng đã quét có 1 công tắc bên phải cho biết đang BẬT hay TẮT (xanh = BẬT, xám = TẮT, ? = chưa biết, mờ + ? sau chữ = ước đoán do tự đếm lần bấm). Đọc từ chữ ON/OFF, BẬT/TẮT, ✔/✘ hoặc màu của nút gốc.
Quét Kèm: tab điều khiển (Quét, Quét Sâu cho giao diện tự vẽ, tự quét lại mỗi 3 giây). TỰ QUÉT KHI BẬT KÈM: bấm Khởi Chạy một bản dùng kèm là menu tự quét nền (kèm Quét Sâu), không cần mở tab Quét Kèm; tắt bằng 2 công tắc "Tự Quét Khi Bật Kèm" / "Quét Sâu Khi Bật Kèm" (thông số SC.AUTO_STEP / AUTO_STABLE / AUTO_MAX). Các Chức Năng Quét: tab chứa MỌI chức năng quét được từ menu kèm (có ô tìm), bấm "Bấm" để BẤM HỘ nút gốc (getconnections / firesignal).
THANH TRƯỢT / Ô SỐ (TĂNG - GIẢM PHẠM VI): bộ quét menu kèm nhận thêm THANH TRƯỢT và Ô NHẬP SỐ (tầm, FOV, tốc độ, kích thước...). Mỗi cái là 1 ô ở tab Các Chức Năng Quét, bên phải có nút − giá trị + (bấm 1 lần = 1 bước, GIỮ để tự lặp). Chỉnh ở Quét Kèm: công tắc quét, Bước Thanh Trượt, Bước Ô Số, Kéo Thật Bằng Chuột Ảo (thông số SC.STEP_PCT / SC.NSTEP / SC.REAL).
Chỉnh cỡ menu: W, H (khung), SIDE_W (thanh bên), ROW_H (độ cao mỗi chức năng). BẢN GỌN: khung nhỏ hơn, header / footer / lề / khoảng cách thu lại, menu chỉ chiếm ~85% màn hình (MENU_FIT trong hàm rescale).
Menu TỰ KÉO DÀI theo màn hình: chiều dài tối thiểu là W, tối đa LEN_MAX, rút ngắn bằng LEN_FIT (trong hàm rescale, cạnh khai báo uiScale).
Chỉnh cỡ chữ menu chính: TEXT_SCALE (đang là 3 = to gấp 3 lần cỡ gốc; Roblox giới hạn tối đa 100).
Thông báo chào mừng: ở cuối file, chỉnh WELCOME_TEXT / WELCOME_TIME / WELCOME_EVERY_OPEN. Tắt trong Cài Đặt → Hiển Thị Thông Báo.
GIAO DIỆN ĐẸP HƠN (v2): nền chuyển sắc ngả theo Cài Đặt → Giao Diện Màu, vạch sáng ở tab đang chọn, công tắc & thanh trượt chuyển sắc, hàng chức năng sáng viền khi rê chuột, chuyển trang mượt, thanh cuộn gọn. Tắt mọi chuyển động ở Cài Đặt → Hiệu Ứng Đẹp.
BẢN MỀM MẠI (v3): bo tròn nhiều hơn, màu pastel dịu, viền mảnh & mờ, chuyển động chậm, menu mở ra nảy nhẹ, chữ 7 màu CHẢY MƯỢT (không còn nháy gắt; chỉnh TEXT_FLOW / TEXT_SPREAD / TEXT_STROKE ở cuối file).
AVATAR nút Ẩn / Hiện menu (nút TRÒN bên trái, ảnh phủ kín nút, nhãn ẨN / HIỆN nhỏ ở mép dưới): ảnh avatar Vu Dong Roblox NHÚNG THẲNG trong file (base64, 128x128), bo tròn, viền cầu vồng. Cần executor có writefile + getcustomasset (ghi ra file VuDongAvatar.jpg trong thư mục workspace rồi hiện lên). Không có thì tự thử ảnh theo AVATAR_ID trên Roblox, rồi ảnh đại diện người chơi mang ID đó, cuối cùng là biểu tượng 👑.
HÌNH NỀN MENU CHÍNH: ảnh banner Vu Dong Roblox NHÚNG THẲNG trong file (base64 BG_B64, JPEG 800x450), nằm dưới cùng menu, bo góc theo khung. Cần executor có writefile + getcustomasset, không có thì giữ nền màu cũ. Bật / tắt ở Cài Đặt → Hình Nền Menu; chỉnh độ rõ BG_TRANSP, độ tối BG_TINT (khối HÌNH NỀN MENU CHÍNH, gần cuối file).
LOGO MENU CHÍNH: ảnh Vu Dong Roblox hình tròn nhúng trong file (base64 LOGO_B64, 256x256) thay cho 👑 ở đầu menu; không nạp được ảnh thì giữ 👑.
TAB HƯỚNG DẪN SỬ DỤNG (📖, đứng sau Thông Tin): hướng dẫn từng bước - vào tab Bản Script Để Quét → Khởi Chạy → dùng Menu Vudongroblox hoặc Menu Phụ (nên dùng Menu Phụ vì dễ hơn). Sửa chữ ở khối Tab: Hướng Dẫn Sử Dụng.
CHỮ TAB CÂN ĐỐI: các tab ở thanh bên trái dùng CHUNG một cỡ chữ (tự đo để tên dài nhất như "Các Chức Năng Quét" vẫn vừa), icon nằm cột riêng nên mọi tab thẳng hàng (khối Thanh bên: NAV_TEXT / NAV_ICON).
CHỮ HỢP HÌNH NỀN: 7 màu chữ tươi & sáng hơn (hợp tông banner: vàng vương miện, xanh ngọc "Roblox"), viền chữ xanh navy rõ hơn cho dễ đọc trên nền trời xanh; chỉnh TEXT_STROKE (độ đậm viền) / TEXT_OUTLINE (màu viền) / TEXT_COLORS ở khối Chữ 7 Màu cuối file.
KHUNG NỀN ĐEN TRONG SUỐT: thẻ (card), hàng chức năng, thanh trượt, thanh bên, khung chữ và ô quét đã để TRONG SUỐT (BackgroundTransparency 0.65 - 0.75) để thấy hình nền; công tắc, nút chọn, ô tìm giữ nguyên nền đặc cho dễ bấm. Muốn đặc lại thì giảm số BackgroundTransparency ở hàm card / row / slider / textPanel, khung side và SC.res.
TAB CORE (⚙️, đứng sau Player): Tự Động Mở Rương = tự BAY tới rương gần nhất (không giới hạn phạm vi), GIỮ nút mở (ProximityPrompt) tới khi mở xong, CHỈ mở rương KHÔNG khóa (bỏ qua rương có NÚT / Ổ KHÓA nổi trên rương, rương khóa / đã mở / nút đang tắt). Quét Đường Thẳng: khi chưa có rương mở được thì bay THẲNG từ điểm xuất phát (map chỉ mở / hiện rương khi đi tới), gặp rương thì bay đi nhặt rồi QUAY LẠI đúng điểm trên đường và bay tiếp; chọn Hướng Quét (Hướng Camera / Dò Đường Ray / +X -X +Z -Z), chỉnh Tốc Độ Quét và Tốc Độ Bay Rương. Chỉnh trong khối Core: SCAN_MAX (quãng đường quét tối đa), CORE_CHEST_WORDS, CORE_LOCK_IMAGES, CORE_ANY_ICON_IS_LOCK, coreExtraLocked. Lý do bỏ qua rương in ở console (tiền tố [VuDong Core]).
TỰ BẬT LẠI MENU (DELTA X): chạy file 1 lần, script tự lưu menu vào workspace (VuDongScript.lua), tự hẹn nạp lại khi chuyển map / về sảnh (queue_on_teleport) và thử cài file nạp nhỏ vào thư mục Autoexecute của Delta X. Bật / tắt ở Cài Đặt → Tự Bật Lại Menu (Delta X): TẮT thì lần vào game sau file nạp không nạp menu; chạy tay thì menu vẫn hiện.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

-- Link kênh Telegram (hiện ở trang Thông Tin)
local TELEGRAM_URL = "https://t.me/VVDHackroblox"
local TELEGRAM_SHORT = "t.me/VVDHackroblox"

-- TikTok & thông tin ủng hộ (hiện ở trang Thông Tin)
local TIKTOK_URL = "https://www.tiktok.com/@vudongroblox"
local TIKTOK_SHORT = "tiktok.com/@vudongroblox"
local BANK_NAME = "Techcombank"
local BANK_NUMBER = "0336005854"

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

----------------------------------------------------------------
-- SỬA LỖI MENU KHÔNG HIỆN: Luau chỉ cho tối đa 200 biến local ở cấp ngoài cùng,
-- file gốc có ~250 nên script lỗi biên dịch. Toàn bộ logic nhân vật / ESP / FPS
-- được gói trong khối do ... end bên dưới; chỉ các biến phần giao diện cần dùng
-- mới khai báo trước ở đây.
----------------------------------------------------------------
local SPEED_MIN, SPEED_MAX, SPEED_DEFAULT
local JUMP_MIN, JUMP_MAX, JUMP_DEFAULT
local getHumanoid, setSpeedValue, setJumpValue
local ESP_COLOR_NAMES, ESP_COLORS, espColor
local Callbacks, FlyAPI
do
----------------------------------------------------------------
-- LOGIC NHÂN VẬT: God Mode (Bất Tử) & Speed Hack (Tốc Độ)
----------------------------------------------------------------
local GOD_HP = 1e9 -- máu "vô hạn" (dùng số lớn thay vì math.huge để thanh máu không bị lỗi NaN)
SPEED_MIN, SPEED_MAX, SPEED_DEFAULT = 4, 200, 100 -- khoảng tốc độ của thanh trượt (Roblox mặc định là 16); mặc định 100

local godOn, speedOn = false, true -- Speed Hack MẶC ĐỊNH BẬT (Chạy Nhanh 100)
local speedValue = SPEED_DEFAULT
local baseMaxHealth, baseWalkSpeed = 100, 16 -- giá trị gốc của game, dùng để trả lại khi tắt
local godConns, speedConn = {}, nil

JUMP_MIN, JUMP_MAX, JUMP_DEFAULT = 10, 300, 100 -- khoảng sức nhảy của thanh trượt (Roblox mặc định JumpPower = 50)
local jumpOn, fullOn = false, false
local jumpValue = JUMP_DEFAULT
local baseUseJump, baseJumpPower, baseJumpHeight = true, 50, 7.2 -- giá trị gốc của game
local jumpConns, fullConn = {}, nil

local invisOn = false -- Tàn Hình
local invisConns, invisOrig = {}, {} -- kết nối sự kiện / Transparency gốc của từng phần thân
local baseDisplayDist = Enum.HumanoidDisplayDistanceType.Viewer -- kiểu hiện tên + thanh máu gốc

local noclipOn = true -- Đi Xuyên Tường - MẶC ĐỊNH BẬT
local noclipConn = nil -- kết nối Stepped (chạy mỗi khung hình vật lý)
local noclipOrig = setmetatable({}, { __mode = "k" }) -- các phần thân đã bị tắt CanCollide (để trả lại khi tắt)

function getHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function clearGodConns()
	for _, c in ipairs(godConns) do c:Disconnect() end
	table.clear(godConns)
end

local function startGod(hum)
	clearGodConns()
	if hum.MaxHealth < GOD_HP then baseMaxHealth = hum.MaxHealth end
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) -- không cho nhân vật chết
	if not hum.Parent:FindFirstChild("VuDongGodFF") then
		local ff = Instance.new("ForceField") -- chặn sát thương, ẩn hiệu ứng
		ff.Name, ff.Visible = "VuDongGodFF", false
		ff.Parent = hum.Parent
	end
	hum.MaxHealth = GOD_HP
	hum.Health = GOD_HP
	table.insert(godConns, hum.HealthChanged:Connect(function(h)
		if godOn and h < hum.MaxHealth then hum.Health = hum.MaxHealth end -- bị trừ máu thì hồi lại ngay
	end))
	table.insert(godConns, hum:GetPropertyChangedSignal("MaxHealth"):Connect(function()
		if godOn and hum.MaxHealth ~= GOD_HP then
			hum.MaxHealth = GOD_HP
			hum.Health = GOD_HP
		end
	end))
end

local function stopGod(hum)
	clearGodConns()
	if hum and hum.Parent then
		local ff = hum.Parent:FindFirstChild("VuDongGodFF")
		if ff then ff:Destroy() end
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
		hum.MaxHealth = baseMaxHealth
		hum.Health = baseMaxHealth
	end
end

local function startSpeed(hum)
	if speedConn then speedConn:Disconnect() end
	baseWalkSpeed = hum.WalkSpeed
	hum.WalkSpeed = speedValue
	speedConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if speedOn and hum.WalkSpeed ~= speedValue then hum.WalkSpeed = speedValue end -- game đổi tốc độ thì đặt lại
	end)
end

local function stopSpeed(hum)
	if speedConn then
		speedConn:Disconnect()
		speedConn = nil
	end
	if hum and hum.Parent then hum.WalkSpeed = baseWalkSpeed end
end

-- thanh trượt gọi hàm này; đang bật Speed Hack thì áp dụng ngay
function setSpeedValue(v)
	speedValue = math.clamp(math.floor(v + 0.5), SPEED_MIN, SPEED_MAX)
	if speedOn then
		local hum = getHumanoid()
		if hum then hum.WalkSpeed = speedValue end
	end
end

local function clearJumpConns()
	for _, c in ipairs(jumpConns) do c:Disconnect() end
	table.clear(jumpConns)
end

local function startJump(hum)
	clearJumpConns()
	baseUseJump, baseJumpPower, baseJumpHeight = hum.UseJumpPower, hum.JumpPower, hum.JumpHeight
	hum.UseJumpPower = true -- game dùng JumpHeight thì chuyển sang JumpPower để thanh trượt có tác dụng
	hum.JumpPower = jumpValue
	local function keep() -- game đổi lại thì đặt lại theo thanh trượt
		if not jumpOn then return end
		if not hum.UseJumpPower then hum.UseJumpPower = true end
		if hum.JumpPower ~= jumpValue then hum.JumpPower = jumpValue end
	end
	table.insert(jumpConns, hum:GetPropertyChangedSignal("JumpPower"):Connect(keep))
	table.insert(jumpConns, hum:GetPropertyChangedSignal("UseJumpPower"):Connect(keep))
end

local function stopJump(hum)
	clearJumpConns()
	if hum and hum.Parent then
		hum.UseJumpPower = baseUseJump
		hum.JumpPower = baseJumpPower
		hum.JumpHeight = baseJumpHeight
	end
end

-- thanh trượt gọi hàm này; đang bật Jump Power thì áp dụng ngay
function setJumpValue(v)
	jumpValue = math.clamp(math.floor(v + 0.5), JUMP_MIN, JUMP_MAX)
	if jumpOn then
		local hum = getHumanoid()
		if hum then hum.JumpPower = jumpValue end
	end
end

local function startFull(hum)
	if fullConn then fullConn:Disconnect() end
	if hum.Health > 0 then hum.Health = hum.MaxHealth end
	fullConn = hum.HealthChanged:Connect(function(h)
		if fullOn and h > 0 and h < hum.MaxHealth then hum.Health = hum.MaxHealth end -- mất máu là hồi đầy ngay
	end)
end

local function stopFull()
	if fullConn then
		fullConn:Disconnect()
		fullConn = nil
	end
end

-- Tàn Hình: đặt Transparency = 1 cho mọi phần thân, phụ kiện, mặt (Decal) và ẩn tên / thanh máu trên đầu.
-- Lưu giá trị gốc để trả lại khi tắt. Đồ mới xuất hiện (phụ kiện, tool cầm lên) cũng tự được ẩn.
-- LƯU Ý: LocalScript chỉ đổi phía người chơi này; muốn người khác cũng không thấy thì cần Script + RemoteEvent phía server.
local function clearInvisConns()
	for _, c in ipairs(invisConns) do c:Disconnect() end
	table.clear(invisConns)
end

local function hideInvisPart(inst)
	if invisOrig[inst] ~= nil then return end -- đã xử lý rồi
	local isPart = inst:IsA("BasePart") and inst.Name ~= "HumanoidRootPart"
	if not (isPart or inst:IsA("Decal")) then return end -- Decal gồm cả Texture / mặt nhân vật
	invisOrig[inst] = inst.Transparency
	inst.Transparency = 1
	table.insert(invisConns, inst:GetPropertyChangedSignal("Transparency"):Connect(function()
		if invisOn and inst.Transparency ~= 1 then inst.Transparency = 1 end -- game đổi lại thì ẩn tiếp
	end))
end

local function startInvis(char, hum)
	clearInvisConns()
	table.clear(invisOrig)
	for _, d in ipairs(char:GetDescendants()) do
		hideInvisPart(d)
	end
	table.insert(invisConns, char.DescendantAdded:Connect(function(d)
		if invisOn then hideInvisPart(d) end
	end))
	if hum then
		baseDisplayDist = hum.DisplayDistanceType
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None -- ẩn tên + thanh máu
	end
end

local function stopInvis(hum)
	clearInvisConns() -- ngắt kết nối trước rồi mới trả lại giá trị gốc
	for inst, t in pairs(invisOrig) do
		if inst.Parent then inst.Transparency = t end
	end
	table.clear(invisOrig)
	if hum and hum.Parent then hum.DisplayDistanceType = baseDisplayDist end
end

-- Đi Xuyên Tường (Noclip): tắt CanCollide của mọi phần thân mỗi khung hình vật lý (Humanoid hay tự bật lại
-- nên phải đặt lại liên tục). Chỉ ghi nhớ những phần mà script đã tắt, để trả đúng trạng thái khi tắt.
-- Vòng lặp tự đọc player.Character mỗi lần nên khi hồi sinh vẫn hoạt động, không cần gắn lại.
local function startNoclip()
	if noclipConn then noclipConn:Disconnect() end
	noclipConn = RunService.Stepped:Connect(function()
		local char = player.Character
		if not (noclipOn and char) then return end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide then
				noclipOrig[d] = true
				d.CanCollide = false
			end
		end
	end)
end

local function stopNoclip()
	if noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
	for part in pairs(noclipOrig) do
		if part.Parent then part.CanCollide = true end
	end
	table.clear(noclipOrig)
end

----------------------------------------------------------------
-- LOGIC ESP: nhìn thấy người chơi khác xuyên tường
-- (Highlight viền + tô màu, và Tên / Máu / Khoảng cách trên đầu)
-- LƯU Ý: chỉ chạy phía người chơi này. Roblox chỉ vẽ tối đa ~31 Highlight cùng lúc.
----------------------------------------------------------------
ESP_COLOR_NAMES = { "Đỏ", "Xanh Lá", "Vàng", "Xanh Dương", "Trắng" }
ESP_COLORS = {
	["Đỏ"] = Color3.fromRGB(255, 60, 60),
	["Xanh Lá"] = Color3.fromRGB(60, 230, 90),
	["Vàng"] = Color3.fromRGB(255, 220, 50),
	["Xanh Dương"] = Color3.fromRGB(50, 170, 255),
	["Trắng"] = Color3.fromRGB(255, 255, 255),
}
espColor = ESP_COLORS["Đỏ"]

local espHL, espName, espHP, espDist = false, false, false, false -- 4 công tắc ESP
local espObjs = {} -- espObjs[plr] = { hl = Highlight, gui = BillboardGui, txt = TextLabel }
local espPlrConns = {} -- espPlrConns[plr] = kết nối CharacterAdded của người đó
local espGlobalConns = {} -- PlayerAdded / PlayerRemoving
local espBeat, espLast = nil, 0

local function espClear(plr)
	local o = espObjs[plr]
	if o then
		if o.hl then o.hl:Destroy() end
		if o.gui then o.gui:Destroy() end
		espObjs[plr] = nil
	end
end

local function espBuild(plr)
	espClear(plr)
	local char = plr.Character
	if not char then return end
	local head = char:FindFirstChild("Head") or char:WaitForChild("Head", 5)
	if not head or plr.Character ~= char then return end

	local hl = Instance.new("Highlight")
	hl.Name = "VuDongESP"
	hl.Adornee = char
	hl.FillColor, hl.OutlineColor = espColor, Color3.new(1, 1, 1)
	hl.FillTransparency, hl.OutlineTransparency = 0.6, 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- hiện xuyên tường
	hl.Enabled = espHL
	hl.Parent = char

	local gui = Instance.new("BillboardGui")
	gui.Name = "VuDongESPInfo"
	gui.Adornee = head
	gui.AlwaysOnTop = true
	gui.Size = UDim2.fromOffset(220, 70)
	gui.StudsOffset = Vector3.new(0, 3, 0)
	gui.Enabled = espName or espHP or espDist
	gui.Parent = head

	local txt = Instance.new("TextLabel")
	txt.BackgroundTransparency = 1
	txt.Size = UDim2.fromScale(1, 1)
	txt.Font = Enum.Font.SourceSansBold
	txt.TextSize = 16
	txt.RichText = true
	txt.TextColor3 = espColor
	txt.TextStrokeTransparency = 0.3
	txt.Text = ""
	txt.Parent = gui

	espObjs[plr] = { hl = hl, gui = gui, txt = txt }
end

-- cập nhật bật/tắt từng phần + nội dung chữ (gọi ~10 lần/giây)
local function espUpdate()
	local myHum = getHumanoid()
	local myRoot = myHum and myHum.RootPart
	local showGui = espName or espHP or espDist
	for plr, o in pairs(espObjs) do
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and o.gui.Parent then
			o.hl.Enabled = espHL
			o.hl.FillColor = espColor
			o.gui.Enabled = showGui
			if showGui then
				o.txt.TextColor3 = espColor
				local lines = {}
				if espName then
					table.insert(lines, plr.DisplayName)
				end
				if espHP then
					local ratio = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 0
					local col = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 230, 90), ratio)
					table.insert(lines, '<font color="#' .. col:ToHex() .. '">❤ ' .. math.floor(hum.Health) .. "</font>")
				end
				if espDist and myRoot and hum.RootPart then
					table.insert(lines, math.floor((hum.RootPart.Position - myRoot.Position).Magnitude) .. " m")
				end
				o.txt.Text = table.concat(lines, "\n")
			end
		end
	end
end

local function espHook(plr)
	if plr == player or espPlrConns[plr] then return end
	espPlrConns[plr] = plr.CharacterAdded:Connect(function()
		task.spawn(espBuild, plr)
	end)
	if plr.Character then task.spawn(espBuild, plr) end
end

local function espStopAll()
	for _, c in ipairs(espGlobalConns) do c:Disconnect() end
	table.clear(espGlobalConns)
	for _, c in pairs(espPlrConns) do c:Disconnect() end
	table.clear(espPlrConns)
	for plr in pairs(espObjs) do espClear(plr) end
	if espBeat then
		espBeat:Disconnect()
		espBeat = nil
	end
end

-- mỗi lần bật/tắt công tắc ESP thì gọi hàm này: còn công tắc nào bật thì chạy, tắt hết thì dọn sạch
local function espRefresh()
	if espHL or espName or espHP or espDist then
		if not espBeat then
			for _, p in ipairs(Players:GetPlayers()) do espHook(p) end
			table.insert(espGlobalConns, Players.PlayerAdded:Connect(espHook))
			table.insert(espGlobalConns, Players.PlayerRemoving:Connect(function(plr)
				local c = espPlrConns[plr]
				if c then
					c:Disconnect()
					espPlrConns[plr] = nil
				end
				espClear(plr)
			end))
			espBeat = RunService.Heartbeat:Connect(function()
				local now = os.clock()
				if now - espLast < 0.1 then return end
				espLast = now
				espUpdate()
			end)
		end
		espUpdate()
	else
		espStopAll()
	end
end

----------------------------------------------------------------
-- LOGIC ESP RƯƠNG: đánh dấu TẤT CẢ rương trong map (viền vàng + tên + khoảng cách, xuyên tường)
-- Cách nhận biết: đối tượng (Model / Part) có tên chứa một trong CHEST_KEYWORDS.
-- >>> Rương trong game của bạn tên khác thì sửa CHEST_KEYWORDS cho đúng tên đó. <<<
-- LƯU Ý: nếu game bật StreamingEnabled thì rương ở xa (chưa tải) sẽ chưa hiện cho tới khi lại gần.
----------------------------------------------------------------
local CHEST_KEYWORDS = { "chest", "rương", "ruong" } -- viết thường; tìm theo kiểu "có chứa"
local CHEST_IGNORE = { "plate", "armor", "armour" } -- bỏ qua tên chứa các từ này (vd: ChestPlate = áo giáp)
local CHEST_COLOR = Color3.fromRGB(255, 200, 40)

local chestOn = false
local chestObjs = {} -- chestObjs[inst] = { hl = Highlight, gui = BillboardGui, txt = TextLabel, part = BasePart }
local chestConns = {}
local chestBeat, chestLast = nil, 0

local function chestMatch(name)
	local l = string.lower(name)
	for _, bad in ipairs(CHEST_IGNORE) do
		if string.find(l, bad, 1, true) then return false end
	end
	for _, kw in ipairs(CHEST_KEYWORDS) do
		if string.find(l, kw, 1, true) then return true end
	end
	return false
end

local function chestClear(inst)
	local o = chestObjs[inst]
	if o then
		if o.hl then o.hl:Destroy() end
		if o.gui then o.gui:Destroy() end
		chestObjs[inst] = nil
	end
end

local function chestAdd(inst)
	if chestObjs[inst] then return end
	if not (inst:IsA("Model") or inst:IsA("BasePart")) then return end
	if not chestMatch(inst.Name) then return end
	-- nằm trong một rương đã đánh dấu rồi (vd: nắp rương) thì bỏ qua để khỏi trùng
	local a = inst.Parent
	while a and a ~= workspace do
		if chestObjs[a] then return end
		a = a.Parent
	end
	-- không đánh dấu đồ nằm trên người chơi
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and inst:IsDescendantOf(plr.Character) then return end
	end
	local part = inst:IsA("BasePart") and inst or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
	if not part then return end

	local hl = Instance.new("Highlight")
	hl.Name = "VDMark"
	hl.Adornee = inst
	hl.FillColor, hl.OutlineColor = CHEST_COLOR, Color3.new(1, 1, 1)
	hl.FillTransparency, hl.OutlineTransparency = 0.5, 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- hiện xuyên tường
	hl.Parent = inst

	local gui = Instance.new("BillboardGui")
	gui.Name = "VDMarkInfo"
	gui.Adornee = part
	gui.AlwaysOnTop = true
	gui.Size = UDim2.fromOffset(200, 50)
	gui.StudsOffset = Vector3.new(0, 3, 0)
	gui.Parent = part

	local txt = Instance.new("TextLabel")
	txt.BackgroundTransparency = 1
	txt.Size = UDim2.fromScale(1, 1)
	txt.Font = Enum.Font.SourceSansBold
	txt.TextSize = 16
	txt.TextColor3 = CHEST_COLOR
	txt.TextStrokeTransparency = 0.3
	txt.Text = "📦 " .. inst.Name
	txt.Parent = gui

	chestObjs[inst] = { hl = hl, gui = gui, txt = txt, part = part }
end

-- cập nhật khoảng cách (~4 lần/giây) và dọn rương đã biến mất
local function chestUpdate()
	local myHum = getHumanoid()
	local myRoot = myHum and myHum.RootPart
	for inst, o in pairs(chestObjs) do
		if inst.Parent and o.part.Parent then
			local t = "📦 " .. inst.Name
			if myRoot then
				t = t .. "\n" .. math.floor((o.part.Position - myRoot.Position).Magnitude) .. " m"
			end
			o.txt.Text = t
		else
			chestClear(inst)
		end
	end
end

local function chestStop()
	for _, c in ipairs(chestConns) do c:Disconnect() end
	table.clear(chestConns)
	if chestBeat then
		chestBeat:Disconnect()
		chestBeat = nil
	end
	for inst in pairs(chestObjs) do chestClear(inst) end
end

local function chestRefresh()
	if chestOn then
		if chestBeat then return end
		table.insert(chestConns, workspace.DescendantAdded:Connect(function(d)
			if chestOn then chestAdd(d) end
		end))
		table.insert(chestConns, workspace.DescendantRemoving:Connect(function(d)
			if chestObjs[d] then chestClear(d) end
		end))
		chestBeat = RunService.Heartbeat:Connect(function()
			local now = os.clock()
			if now - chestLast < 0.25 then return end
			chestLast = now
			chestUpdate()
		end)
		-- quét toàn bộ map (chia nhỏ để không bị giật)
		task.spawn(function()
			local n = 0
			for _, d in ipairs(workspace:GetDescendants()) do
				if not chestOn then return end
				chestAdd(d)
				n += 1
				if n % 1500 == 0 then task.wait() end
			end
		end)
	else
		chestStop()
	end
end

----------------------------------------------------------------
-- LOGIC: Bay (Fly) - chuyển từ FlyGuiV3 (XNEO)
-- Giữ nguyên cách bay của bản gốc: BodyGyro + BodyVelocity giữ nhân vật lơ lửng và quay theo camera,
-- tắt các trạng thái Humanoid + đứng yên animation, đi theo hướng MoveDirection, UP / DOWN dịch
-- HumanoidRootPart lên / xuống, thanh trượt = số "speeds" (1 = bản gốc mặc định).
-- Khác bản gốc: không dùng biến global, chỉ MỘT vòng Heartbeat (bản gốc đẻ thêm vòng lặp mỗi lần bấm +/-),
-- dùng dt nên tốc độ không đổi khi bật Tăng FPS 120, gắn vào HumanoidRootPart (R6 / R15 đều dùng chung),
-- trả lại đúng trạng thái Humanoid cũ khi tắt, và tự bay lại sau khi hồi sinh.
----------------------------------------------------------------
local fly = { on = false, speed = 1, up = false, down = false, conn = nil, bg = nil, bv = nil, saved = {} }
local FLY_MIN, FLY_MAX, FLY_DEFAULT = 1, 20, 1 -- khoảng tốc độ của thanh trượt (1 = tốc độ gốc của FlyGuiV3)
local FLY_STATES = {
	Enum.HumanoidStateType.Climbing, Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Flying,
	Enum.HumanoidStateType.Freefall, Enum.HumanoidStateType.GettingUp, Enum.HumanoidStateType.Jumping,
	Enum.HumanoidStateType.Landed, Enum.HumanoidStateType.Physics, Enum.HumanoidStateType.PlatformStanding,
	Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Running, Enum.HumanoidStateType.RunningNoPhysics,
	Enum.HumanoidStateType.Seated, Enum.HumanoidStateType.StrafingNoPhysics, Enum.HumanoidStateType.Swimming,
}
fly.speed = FLY_DEFAULT

local function flyClean() -- gỡ BodyGyro / BodyVelocity
	if fly.bg then fly.bg:Destroy() fly.bg = nil end
	if fly.bv then fly.bv:Destroy() fly.bv = nil end
end

local function flyTracks(hum, speed) -- đứng yên / trả lại animation đang chạy
	pcall(function()
		for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:AdjustSpeed(speed) end
	end)
end

local function startFly(char, hum)
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	flyClean()
	for _, s in ipairs(FLY_STATES) do
		if fly.saved[s] == nil then fly.saved[s] = hum:GetStateEnabled(s) end -- nhớ trạng thái gốc của game
		hum:SetStateEnabled(s, false)
	end
	local animate = char:FindFirstChild("Animate")
	if animate then animate.Disabled = true end
	flyTracks(hum, 0)
	fly.bg = Instance.new("BodyGyro")
	fly.bg.Name, fly.bg.P = "VuDongFlyGyro", 9e4
	fly.bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	fly.bg.CFrame = root.CFrame
	fly.bg.Parent = root
	fly.bv = Instance.new("BodyVelocity")
	fly.bv.Name = "VuDongFlyVel"
	fly.bv.Velocity = Vector3.zero
	fly.bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	fly.bv.Parent = root
	hum.PlatformStand = true
	hum:ChangeState(Enum.HumanoidStateType.Swimming)
end

local function stopFly(hum)
	flyClean()
	fly.up, fly.down = false, false
	if hum and hum.Parent then
		for s, was in pairs(fly.saved) do hum:SetStateEnabled(s, was) end
		hum.PlatformStand = false
		local animate = hum.Parent:FindFirstChild("Animate")
		if animate then animate.Disabled = false end
		flyTracks(hum, 1)
		hum:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
	end
	table.clear(fly.saved)
end

-- một vòng Heartbeat duy nhất: đi theo MoveDirection, giữ hướng camera, UP / DOWN
local function flyLoop(run)
	if fly.conn then fly.conn:Disconnect() fly.conn = nil end
	if not run then return end
	fly.conn = RunService.Heartbeat:Connect(function(dt)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not (fly.on and hum and root and hum.Health > 0) then return end
		local k = math.min(dt * 60, 4) -- chuẩn hóa theo 60 FPS (bản gốc dịch cố định mỗi khung hình)
		local move = hum.MoveDirection
		if move.Magnitude > 0 then
			char:TranslateBy(move * fly.speed * k)
		end
		local vert = (fly.up and 1 or 0) - (fly.down and 1 or 0)
		if vert ~= 0 then
			root.CFrame = root.CFrame + Vector3.new(0, vert * k, 0)
		end
		local cam = workspace.CurrentCamera
		if fly.bg and cam then fly.bg.CFrame = cam.CFrame end
	end)
end

FlyAPI = {
	MIN = FLY_MIN, MAX = FLY_MAX, DEFAULT = FLY_DEFAULT,
	setSpeed = function(v) fly.speed = math.clamp(math.floor(v + 0.5), FLY_MIN, FLY_MAX) end, -- thanh trượt gọi
	hold = function(dir, on) -- nút nổi ▲ (dir = 1) / ▼ (dir = -1): giữ để lên / xuống
		if dir > 0 then fly.up = on else fly.down = on end
	end,
	onChange = nil, -- phần giao diện gắn vào để hiện / ẩn nút nổi
}

-- chết / hồi sinh: tự áp dụng lại cho nhân vật mới
player.CharacterAdded:Connect(function(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	if godOn then startGod(hum) end
	if speedOn then startSpeed(hum) end
	if jumpOn then startJump(hum) end
	if fullOn then startFull(hum) end
	if invisOn then startInvis(char, hum) end
	if fly.on then -- đang bật Bay thì bay lại cho nhân vật mới
		table.clear(fly.saved)
		flyClean()
		char:WaitForChild("HumanoidRootPart", 5)
		char:WaitForChild("Animate", 3)
		if fly.on and player.Character == char then startFly(char, hum) end
	end
end)

-- Mặc định bật Chạy Nhanh 100: áp dụng ngay cho nhân vật hiện tại khi vừa chạy script
task.spawn(function()
	local hum = getHumanoid()
	if not hum and player.Character then hum = player.Character:WaitForChild("Humanoid", 10) end
	if hum and speedOn then startSpeed(hum) end
end)

-- Mặc định bật Đi Xuyên Tường: chạy vòng Noclip ngay khi vừa chạy script (vòng tự đọc nhân vật mỗi khung hình nên hồi sinh vẫn hoạt động)
if noclipOn then startNoclip() end


----------------------------------------------------------------
-- LOGIC: Tăng FPS 120 (giảm đồ họa nặng + mở khóa giới hạn 120 FPS)
----------------------------------------------------------------
local Lighting = game:GetService("Lighting")
local FPS_TARGET = 120
local fpsOn = false
local fpsSaved = { effects = setmetatable({}, { __mode = "k" }), particles = setmetatable({}, { __mode = "k" }) }
local fpsConn, fpsLightingOrig, fpsQualityOrig = nil, nil, nil
local FPS_EFFECT_CLASSES = { "BlurEffect", "BloomEffect", "SunRaysEffect", "ColorCorrectionEffect", "DepthOfFieldEffect", "Atmosphere" }
local FPS_PARTICLE_CLASSES = { "ParticleEmitter", "Trail", "Smoke", "Fire", "Sparkles" }

local function fpsIsClass(obj, list)
	for _, c in ipairs(list) do
		if obj:IsA(c) then return true end
	end
	return false
end

local function fpsStrip(obj)
	if fpsIsClass(obj, FPS_EFFECT_CLASSES) then
		if fpsSaved.effects[obj] == nil then fpsSaved.effects[obj] = obj.Enabled end
		pcall(function() obj.Enabled = false end)
	elseif fpsIsClass(obj, FPS_PARTICLE_CLASSES) then
		if fpsSaved.particles[obj] == nil then fpsSaved.particles[obj] = obj.Enabled end
		pcall(function() obj.Enabled = false end)
	end
end

local function fpsCap(n)
	pcall(function()
		if setfpscap then setfpscap(n) end
	end)
end

local function startFps()
	-- 1) Mở khóa giới hạn FPS (chỉ chạy khi executor hỗ trợ setfpscap)
	fpsCap(FPS_TARGET)
	-- 2) Giảm đồ họa: tắt bóng đổ, hiệu ứng hậu kỳ, hạt/khói/lửa
	fpsLightingOrig = fpsLightingOrig or { shadows = Lighting.GlobalShadows }
	pcall(function() Lighting.GlobalShadows = false end)
	pcall(function()
		fpsQualityOrig = fpsQualityOrig or settings().Rendering.QualityLevel
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	for _, d in ipairs(Lighting:GetDescendants()) do fpsStrip(d) end
	for _, d in ipairs(workspace:GetDescendants()) do fpsStrip(d) end
	-- 3) Hiệu ứng mới xuất hiện trong lúc đang bật cũng bị tắt luôn
	if fpsConn then fpsConn:Disconnect() end
	fpsConn = workspace.DescendantAdded:Connect(function(d)
		if fpsOn then fpsStrip(d) end
	end)
end

local function stopFps()
	if fpsConn then fpsConn:Disconnect() fpsConn = nil end
	fpsCap(60)
	if fpsLightingOrig then
		pcall(function() Lighting.GlobalShadows = fpsLightingOrig.shadows end)
		fpsLightingOrig = nil
	end
	if fpsQualityOrig then
		pcall(function() settings().Rendering.QualityLevel = fpsQualityOrig end)
		fpsQualityOrig = nil
	end
	for obj, was in pairs(fpsSaved.effects) do
		if obj.Parent then pcall(function() obj.Enabled = was end) end
	end
	for obj, was in pairs(fpsSaved.particles) do
		if obj.Parent then pcall(function() obj.Enabled = was end) end
	end
	table.clear(fpsSaved.effects)
	table.clear(fpsSaved.particles)
end


----------------------------------------------------------------
-- GẮN LOGIC TẠI ĐÂY (tên = chữ trên nút, on = true/false)
----------------------------------------------------------------
Callbacks = {
	["Jump Power"] = function(on)
		jumpOn = on
		local hum = getHumanoid()
		if on then
			if hum then startJump(hum) end
		else
			stopJump(hum)
		end
	end,
	["Full Health"] = function(on)
		fullOn = on
		local hum = getHumanoid()
		if on then
			if hum then startFull(hum) end
		else
			stopFull()
		end
	end,
	["God Mode"] = function(on)
		godOn = on
		local hum = getHumanoid()
		if on then
			if hum then startGod(hum) end
		else
			stopGod(hum)
		end
	end,
	["Speed Hack"] = function(on)
		speedOn = on
		local hum = getHumanoid()
		if on then
			if hum then startSpeed(hum) end
		else
			stopSpeed(hum)
		end
	end,
	["Tàn Hình"] = function(on)
		invisOn = on
		local char = player.Character
		if on then
			if char then startInvis(char, getHumanoid()) end
		else
			stopInvis(getHumanoid())
		end
	end,
	["Tăng FPS 120"] = function(on)
		fpsOn = on
		if on then startFps() else stopFps() end
	end,
	["Đi Xuyên Tường"] = function(on)
		noclipOn = on
		if on then
			startNoclip()
		else
			stopNoclip()
		end
	end,
	["Bay (Fly)"] = function(on)
		fly.on = on
		local char, hum = player.Character, getHumanoid()
		if on then
			if char and hum then startFly(char, hum) end
			flyLoop(true)
		else
			flyLoop(false)
			stopFly(hum)
		end
		if FlyAPI.onChange then FlyAPI.onChange(on) end
	end,
	["ESP Người Chơi"] = function(on)
		espHL = on
		espRefresh()
	end,
	["ESP Tên"] = function(on)
		espName = on
		espRefresh()
	end,
	["ESP Máu"] = function(on)
		espHP = on
		espRefresh()
	end,
	["ESP Khoảng Cách"] = function(on)
		espDist = on
		espRefresh()
	end,
	["ESP Rương"] = function(on)
		chestOn = on
		chestRefresh()
	end,
	-- ["Support"] = function() print("Nút ủng hộ kênh") end,
}
end -- hết khối logic

----------------------------------------------------------------
-- LOGIC: Nhìn Xuyên Bóng Tối (Fullbright) - MẶC ĐỊNH BẬT
-- Ép ánh sáng luôn sáng, xóa sương mù; game đổi lại thì đặt lại ngay. Tắt thì trả về như cũ.
----------------------------------------------------------------
do
	local Lt = game:GetService("Lighting")
	local nightOn = true -- mặc định bật
	local nightConns, nightOrig, nightApplying = {}, nil, false
	local NIGHT_SET = {
		Brightness = 2,
		ClockTime = 14,
		FogEnd = 1e6,
		Ambient = Color3.fromRGB(190, 190, 190),
		OutdoorAmbient = Color3.fromRGB(190, 190, 190),
	}

	local function nightApply()
		nightApplying = true
		for k, v in pairs(NIGHT_SET) do
			pcall(function() if Lt[k] ~= v then Lt[k] = v end end)
		end
		nightApplying = false
	end

	local function nightDisconnect()
		for _, c in ipairs(nightConns) do c:Disconnect() end
		table.clear(nightConns)
	end

	local function startNight()
		if not nightOrig then -- lưu giá trị gốc của game để trả lại khi tắt
			nightOrig = {}
			for k in pairs(NIGHT_SET) do
				pcall(function() nightOrig[k] = Lt[k] end)
			end
		end
		nightDisconnect()
		nightApply()
		for k in pairs(NIGHT_SET) do
			table.insert(nightConns, Lt:GetPropertyChangedSignal(k):Connect(function()
				if nightOn and not nightApplying then nightApply() end -- game đổi sáng / tối thì đặt lại
			end))
		end
	end

	local function stopNight()
		nightDisconnect()
		if nightOrig then
			for k, v in pairs(nightOrig) do
				pcall(function() Lt[k] = v end)
			end
			nightOrig = nil
		end
	end

	Callbacks["Nhìn Xuyên Bóng Tối"] = function(on)
		nightOn = on
		if on then startNight() else stopNight() end
	end

	task.spawn(startNight) -- bật sẵn ngay khi chạy script
end

local State = {} -- State["God Mode"] = true/false
local Groups = {} -- Groups["Player"] = { "God Mode", "Speed Hack", ... }

----------------------------------------------------------------
-- Màu & font
----------------------------------------------------------------
local PANEL = Color3.fromRGB(20, 28, 68)
local ROW = Color3.fromRGB(28, 38, 86)
local ROWLINE = Color3.fromRGB(125, 150, 235)
local OFF = Color3.fromRGB(56, 68, 118)
local TEXT = Color3.fromRGB(232, 240, 255)
local MUTED = Color3.fromRGB(184, 202, 238) -- chữ phụ: sáng hơn để đọc rõ trên hình nền
local LINE = Color3.fromRGB(40, 62, 130)

local F_REG, F_MED, F_BOLD = Enum.Font.SourceSans, Enum.Font.SourceSansSemibold, Enum.Font.SourceSansBold

-- Cỡ chữ menu chính: TEXT_SCALE = 3 → mọi chữ trong menu chính to gấp 3 lần cỡ gốc.
-- Roblox giới hạn TextSize tối đa là 100 nên chữ nào có cỡ gốc trên 33 sẽ dừng ở 100.
local TEXT_SCALE = 3
local function ts(n)
	return math.min(100, math.floor(n * TEXT_SCALE + 0.5))
end
local SMALL = ts(22) -- cỡ phần chú thích trong tiêu đề, vd "(Cày)"

local THEME_NAMES = { "Xanh Dương", "Tím", "Xanh Lá", "Hồng" }
local THEMES = {
	["Xanh Dương"] = { Color3.fromRGB(96, 150, 255), Color3.fromRGB(130, 215, 255) },
	["Tím"] = { Color3.fromRGB(160, 120, 250), Color3.fromRGB(210, 190, 255) },
	["Xanh Lá"] = { Color3.fromRGB(72, 205, 140), Color3.fromRGB(150, 240, 190) },
	["Hồng"] = { Color3.fromRGB(245, 110, 170), Color3.fromRGB(252, 180, 215) },
}
local theme = { accent = THEMES["Xanh Dương"][1], accent2 = THEMES["Xanh Dương"][2] }
local themeFns = {}

local function themed(fn)
	fn()
	table.insert(themeFns, fn)
end

local function applyTheme(name)
	local t = THEMES[name]
	theme.accent, theme.accent2 = t[1], t[2]
	for _, fn in ipairs(themeFns) do
		fn()
	end
end

----------------------------------------------------------------
-- Hàm tiện ích
----------------------------------------------------------------
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function corner(o, r)
	return new("UICorner", { CornerRadius = UDim.new(0, math.floor(r * 1.4)) }, o) -- bo tròn thêm 40% cho mềm (UICorner tự kẹp về hình viên thuốc nếu quá lớn)
end

local function stroke(o, color, th, trans)
	return new("UIStroke", { Color = color, Thickness = (th or 1) * 0.8, Transparency = math.min(1, (trans or 0) + 0.1) }, o) -- viền mảnh & mờ hơn
end

local function pad(o, t, r, b, l)
	return new("UIPadding", {
		PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r),
		PaddingBottom = UDim.new(0, b), PaddingLeft = UDim.new(0, l),
	}, o)
end

local function list(o, gap, order)
	return new("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = order or Enum.SortOrder.LayoutOrder }, o)
end

local function label(parent, props, keepSize)
	local p = {
		BackgroundTransparency = 1, Font = F_MED, TextColor3 = TEXT, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in pairs(props) do
		p[k] = v
	end
	if not keepSize then
		p.TextSize = ts(p.TextSize) -- nhân cỡ chữ (keepSize = true thì giữ nguyên)
	end
	return new("TextLabel", p, parent)
end

----------------------------------------------------------------
-- Cửa sổ chính
----------------------------------------------------------------
local W, H = 2000, 1400 -- chiều dài (W), chiều cao (H) menu chính (BẢN GỌN + NGẮN HƠN: W giảm 2200 -> 2000; menu tự thu nhỏ vừa màn hình)
local SIDE_W = 680 -- độ rộng thanh bên
local HEAD, FOOT = 160, 76 -- chiều cao phần đầu / chân menu (gọn: cũ là 200 / 90)
local MARG = 16 -- lề giữa các khối (gọn: cũ là 24)
local BODY_TOP, BOT = HEAD + 14, FOOT + 14

local gui = new("ScreenGui", {
	Name = "VuDongScriptUI", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100,
}, player:WaitForChild("PlayerGui"))

local main = new("Frame", {
	Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(W, H), BackgroundColor3 = Color3.new(1, 1, 1),
}, gui)
corner(main, 44)
new("UIGradient", {
	Rotation = 62,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 40, 94)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(14, 22, 58)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 18, 64)),
	}),
}, main) -- màu thật được ngả theo Giao Diện Màu ở khối GIAO DIỆN ĐẸP HƠN (gần cuối phần giao diện)

-- 7 sắc cầu vồng: đỏ, cam, vàng, lục, lam, chàm, tím (lặp lại đỏ ở cuối để vòng xoay liền mạch)
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 140)),
	ColorSequenceKeypoint.new(1 / 7, Color3.fromRGB(255, 175, 115)),
	ColorSequenceKeypoint.new(2 / 7, Color3.fromRGB(255, 228, 125)),
	ColorSequenceKeypoint.new(3 / 7, Color3.fromRGB(125, 225, 160)),
	ColorSequenceKeypoint.new(4 / 7, Color3.fromRGB(115, 195, 255)),
	ColorSequenceKeypoint.new(5 / 7, Color3.fromRGB(145, 150, 255)),
	ColorSequenceKeypoint.new(6 / 7, Color3.fromRGB(205, 150, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 120, 140)),
})

-- viền menu chính: 7 màu cầu vồng xoay vòng + nhấp nháy
-- (stroke để màu trắng để gradient hiện đúng màu cầu vồng)
local mainStroke = new("UIStroke", {
	Color = Color3.new(1, 1, 1), Thickness = 3, Transparency = 0.6,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, main)
local mainGradient = new("UIGradient", { Color = RAINBOW }, mainStroke)
TweenService:Create(mainGradient, TweenInfo.new(9, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()
TweenService:Create(mainStroke, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.25 }):Play()

-- tự thu nhỏ cho vừa màn hình điện thoại
local uiScale = new("UIScale", {}, main)
local function rescale()
	local v = camera.ViewportSize
	-- KÉO MENU DÀI RA: chiều dài tự giãn theo tỉ lệ màn hình (điện thoại nằm ngang thì menu dài ra phủ hết chiều ngang)
	-- W = chiều dài tối thiểu | LEN_MAX = chiều dài tối đa (tăng số này nếu muốn dài hơn nữa)
	local LEN_MAX = 4000
	-- MENU_FIT: menu chiếm bao nhiêu phần màn hình (1 = kín màn hình, 0.85 = gọn, chừa viền; nhỏ hơn nữa thì menu gọn hơn nhưng chữ cũng nhỏ theo)
	local MENU_FIT = 0.85
	-- LEN_FIT: rút NGẮN chiều dài menu so với bề ngang màn hình (1 = dài hết cỡ, 0.85 = ngắn bớt ~15%, nhỏ hơn nữa thì ngắn hơn nữa; chiều cao & cỡ chữ giữ nguyên)
	local LEN_FIT = 0.85
	local len = math.clamp(H * (v.X - 16) / math.max(v.Y - 16, 1) * LEN_FIT, W, LEN_MAX)
	main.Size = UDim2.fromOffset(len, H)
	local sc = math.clamp(math.min((v.X - 16) / len, (v.Y - 16) / H) * MENU_FIT, 0.1, 1)
	uiScale:SetAttribute("T", sc) -- cỡ đích, để hiệu ứng mở menu biết đường quay về
	uiScale.Scale = sc
end
rescale()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

-- Tab vuông Ẩn / Hiện menu chính (luôn hiển thị, kéo thả được)
local TAB = 56
local TAB_BG = Color3.fromRGB(20, 30, 72)
local toggleTab = new("TextButton", {
	Name = "ToggleTab", Text = "", AutoButtonColor = false, ZIndex = 50,
	Position = UDim2.new(0, 12, 0.5, -TAB / 2), Size = UDim2.fromOffset(TAB, TAB),
	BackgroundColor3 = TAB_BG,
}, gui)
corner(toggleTab, 40) -- bo hết cỡ (40 x 1.4 = 56 >= TAB / 2) nên nút là HÌNH TRÒN

-- viền mỏng 7 màu (stroke để màu trắng để gradient hiện đúng màu cầu vồng)
local tabStroke = new("UIStroke", {
	Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.3,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, toggleTab)
local tabGradient = new("UIGradient", { Color = RAINBOW }, tabStroke)

-- quầng sáng cầu vồng bên ngoài viền, nhấp sáng theo nhịp
local halo = new("Frame", {
	Name = "Halo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 4, 1, 4), BackgroundTransparency = 1, ZIndex = 49,
}, toggleTab)
corner(halo, 40) -- quầng sáng cũng hình tròn, ôm sát nút
local haloStroke = new("UIStroke", {
	Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.85,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, halo)
local haloGradient = new("UIGradient", { Color = RAINBOW }, haloStroke)

-- hiệu ứng: màu cầu vồng xoay vòng liên tục + viền / quầng sáng nhấp nháy
local SPIN = TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)
local PULSE = TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
TweenService:Create(tabGradient, SPIN, { Rotation = 360 }):Play()
TweenService:Create(haloGradient, SPIN, { Rotation = 360 }):Play()
TweenService:Create(tabStroke, PULSE, { Transparency = 0 }):Play()
TweenService:Create(haloStroke, PULSE, { Transparency = 0.35, Thickness = 5 }):Play()

label(toggleTab, { Name = "Crown", Text = "👑", TextSize = 28, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 51, Position = UDim2.fromOffset(0, 0), Size = UDim2.fromScale(1, 1) }, true) -- true = giữ nguyên cỡ chữ (tab nhỏ không nhân)

-- AVATAR của nút Ẩn / Hiện menu: ảnh avatar Vu Dong Roblox NHÚNG THẲNG trong file (chuỗi base64 AV_B64, 128x128).
-- Thứ tự thử: (1) ảnh nhúng - cần executor có writefile + getcustomasset (ghi ra file VuDongAvatar.jpg rồi hiện lên),
--			 (2) ảnh theo AVATAR_ID trên Roblox (ID phải là ID ảnh, không phải ID Decal),
--			 (3) ảnh đại diện của người chơi mang ID đó, (4) biểu tượng 👑 phía sau.
-- Muốn đổi ảnh: thay chuỗi AV_B64, hoặc sửa AVATAR_ID.
-- Đặt trong task.spawn để KHÔNG tốn thêm biến local cấp ngoài (Luau giới hạn 200, file này đã gần chạm mức đó).
task.spawn(function()
	local AVATAR_ID = 1000014808 -- ID ảnh dự phòng trên Roblox (dùng khi executor không hỗ trợ ảnh nhúng)
	local AV_FILE = "VuDongAvatar.jpg"
	local AV_B64 = [[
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
]]

	-- giải mã base64 → chuỗi byte của file ảnh
	local function b64decode(data)
		local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		local rev = {}
		for i = 1, 64 do rev[string.byte(abc, i)] = i - 1 end
		data = string.gsub(data, "[^%w%+/=]", "")
		local out, n = {}, 0
		for i = 1, #data, 4 do
			local c1, c2, c3, c4 = string.byte(data, i, i + 3)
			local v1, v2, v3, v4 = rev[c1], rev[c2], rev[c3], rev[c4] -- '=' không có trong bảng → nil
			local n24 = v1 * 262144 + v2 * 4096 + (v3 or 0) * 64 + (v4 or 0)
			local x1, x2, x3 = math.floor(n24 / 65536), math.floor(n24 / 256) % 256, n24 % 256
			n += 1
			if v3 == nil then
				out[n] = string.char(x1)
			elseif v4 == nil then
				out[n] = string.char(x1, x2)
			else
				out[n] = string.char(x1, x2, x3)
			end
		end
		return table.concat(out)
	end

	-- ghi ảnh nhúng ra file rồi lấy đường dẫn hiển thị (chỉ chạy được trên executor có writefile + getcustomasset)
	local function embedded()
		local wf, gca = writefile, getcustomasset or getsynasset
		if not (wf and gca) then return nil end
		local ok, url = pcall(function()
			wf(AV_FILE, b64decode(AV_B64))
			return gca(AV_FILE)
		end)
		if ok and type(url) == "string" and url ~= "" then return url end
		return nil
	end

	local crown = toggleTab:FindFirstChild("Crown")
	local av = new("ImageLabel", {
		Name = "Avatar", Image = "", BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop, ZIndex = 52, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 1, -8), -- ảnh phủ kín nút, chừa 4px mỗi bên cho viền cầu vồng
	}, toggleTab)
	corner(av, 40) -- bo hết cỡ: ảnh hình tròn
	local ring = stroke(av, theme.accent2, 2, 0)
	themed(function() ring.Color = theme.accent2 end)

	-- ảnh tải xong thì ẩn 👑 phía sau
	local function sync()
		if av.IsLoaded and crown then crown.Visible = false end
	end
	av:GetPropertyChangedSignal("IsLoaded"):Connect(sync)

	local url = embedded()
	if url then
		av.Image = url
	else
		local CP = game:GetService("ContentProvider")
		av.Image = "rbxassetid://" .. AVATAR_ID
		pcall(function() CP:PreloadAsync({ av }) end)
		if not av.IsLoaded then
			local ok, thumb = pcall(function()
				return Players:GetUserThumbnailAsync(AVATAR_ID, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if ok and thumb then
				av.Image = thumb
				pcall(function() CP:PreloadAsync({ av }) end)
			end
		end
	end
	sync()
end)
-- nhãn ẨN / HIỆN: viên thuốc nhỏ nền tối nằm đè lên mép dưới của nút tròn, nằm trên ảnh
local tabText = label(toggleTab, { Text = "ẨN", TextSize = 10, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 53, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(34, 13),
	BackgroundColor3 = Color3.fromRGB(10, 14, 40), BackgroundTransparency = 0.15 }, true)
corner(tabText, 10)

local function paintTab()
	local isOpen = main.Visible
	tabText.Text = isOpen and "ẨN" or "HIỆN"
	tabText.TextColor3 = theme.accent2
	toggleTab.BackgroundColor3 = isOpen and theme.accent:Lerp(TAB_BG, 0.7) or TAB_BG
end
themed(paintTab)

local function setOpen(v)
	main.Visible = v
	paintTab()
	if v and State["Hiệu Ứng Đẹp"] ~= false then
		local tgt = uiScale:GetAttribute("T")
		if tgt then -- mở menu: phình nhẹ từ 93% lên 100%
			uiScale.Scale = tgt * 0.93
			TweenService:Create(uiScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = tgt }):Play()
		end
	end
end

-- giữ tab trong màn hình
local function clampTab(p)
	local v = gui.AbsoluteSize
	toggleTab.Position = UDim2.fromOffset(
		math.clamp(p.X, 0, math.max(0, v.X - TAB)),
		math.clamp(p.Y, 0, math.max(0, v.Y - TAB))
	)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	clampTab(toggleTab.AbsolutePosition)
end)

-- kéo thả tab (di chuyển > 6px thì tính là kéo, không tính là bấm)
local tabDrag, tabMoved, tabInputStart, tabPosStart = false, false, nil, nil
toggleTab.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		tabDrag, tabMoved = true, false
		tabInputStart, tabPosStart = input.Position, toggleTab.AbsolutePosition
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then tabDrag = false end
		end)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if tabDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - tabInputStart
		if d.Magnitude > 6 then tabMoved = true end
		if tabMoved then
			clampTab(tabPosStart + Vector2.new(d.X, d.Y))
		end
	end
end)
toggleTab.Activated:Connect(function()
	if tabMoved then
		tabMoved = false
		return
	end
	setOpen(not main.Visible)
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not main.Visible)
	end
end)

----------------------------------------------------------------
-- Header
----------------------------------------------------------------
local header = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HEAD) }, main)
new("Frame", { Name = "HeadLine", BackgroundColor3 = LINE, BorderSizePixel = 0, Position = UDim2.fromOffset(0, HEAD), Size = UDim2.new(1, 0, 0, 4) }, main)

-- LOGO menu chính: ảnh Vu Dong Roblox hình tròn (nạp ở khối HÌNH NỀN MENU CHÍNH gần cuối file); chưa nạp được ảnh thì hiện 👑 phía sau
label(header, { Name = "LogoCrown", Text = "👑", TextSize = 52, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
	Position = UDim2.fromOffset(30, 20), Size = UDim2.fromOffset(130, 120) })
corner(new("ImageLabel", {
	Name = "Logo", Image = "", BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
	ScaleType = Enum.ScaleType.Crop, ZIndex = 2,
	Position = UDim2.fromOffset(36, 20), Size = UDim2.fromOffset(120, 120),
}, header), 60) -- bo hết cỡ: ảnh hình tròn

local title = label(header, { RichText = true, TextSize = 32, Font = F_BOLD,
	Position = UDim2.fromOffset(176, 0), Size = UDim2.fromOffset(960, 100) })
local subtitle = label(header, { Text = "Chơi Game Thật Dễ - Đỉnh Cao Trải Nghiệm", TextSize = 19,
	Position = UDim2.fromOffset(176, 98), Size = UDim2.fromOffset(1300, 58) })
themed(function()
	title.Text = 'Vu Dong <font color="#' .. theme.accent2:ToHex() .. '">Script</font>'
	subtitle.TextColor3 = theme.accent2
end)

local badge = new("Frame", {
	BackgroundColor3 = Color3.fromRGB(47, 123, 255), BackgroundTransparency = 0.85,
	Position = UDim2.new(1, -1030, 0, 20), Size = UDim2.fromOffset(700, 120),
}, header)
corner(badge, 60)
local badgeStroke = stroke(badge, theme.accent, 3, 0)
themed(function()
	badgeStroke.Color = theme.accent
	badge.BackgroundColor3 = theme.accent
end)
label(badge, { Text = "🚀", TextSize = 30, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
	Position = UDim2.fromOffset(20, 0), Size = UDim2.fromOffset(110, 120) })
label(badge, { Text = "Phiên Bản Mới Nhất", TextSize = 19, Font = F_BOLD,
	Position = UDim2.fromOffset(140, 6), Size = UDim2.fromOffset(550, 54) })
label(badge, { Text = "No Key - Free", TextSize = 18, TextColor3 = MUTED,
	Position = UDim2.fromOffset(140, 62), Size = UDim2.fromOffset(550, 54) })

local function headerBtn(text, x)
	local b = new("TextButton", {
		Text = text, TextSize = ts(36), Font = F_BOLD, BackgroundTransparency = 1,
		Position = UDim2.new(1, -x, 0, 25), Size = UDim2.fromOffset(110, 110),
	}, header)
	themed(function() b.TextColor3 = theme.accent2 end)
	b.Activated:Connect(function() setOpen(false) end)
end
headerBtn("–", 300)
headerBtn("✕", 160)

-- kéo thả cửa sổ
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging, dragStart, startPos = true, input.Position, main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = (input.Position - dragStart) / uiScale.Scale
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

----------------------------------------------------------------
-- Footer + thanh trạng thái
----------------------------------------------------------------
local footer = new("Frame", {
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, FOOT),
}, main)
new("Frame", { Name = "FootLine", BackgroundColor3 = LINE, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 4) }, footer)
local dot = new("Frame", { BackgroundColor3 = Color3.fromRGB(34, 197, 94), Position = UDim2.fromOffset(40, 23), Size = UDim2.fromOffset(30, 30) }, footer)
corner(dot, 15)
-- vòng sáng quanh chấm trạng thái, "thở" nhẹ
TweenService:Create(stroke(dot, Color3.fromRGB(34, 197, 94), 2, 0.2), PULSE, { Thickness = 9, Transparency = 0.85 }):Play()
local statusLabel = label(footer, { RichText = true, TextSize = 21, TextColor3 = MUTED,
	Position = UDim2.fromOffset(92, 0), Size = UDim2.fromOffset(1540, FOOT) })
local tagline = label(footer, { Text = "Chơi thông minh - Thắng dễ dàng!", TextSize = 21, Font = Enum.Font.SourceSansItalic,
	TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -40, 0, 0), Size = UDim2.fromOffset(920, FOOT) })

local statusText, statusToken = "Đã sẵn sàng", 0
local function renderStatus()
	statusLabel.Text = 'Trạng thái: <font color="#' .. theme.accent2:ToHex() .. '">' .. statusText .. "</font>"
	tagline.TextColor3 = theme.accent2
end
themed(renderStatus)

local function setStatus(text)
	statusToken += 1
	local my = statusToken
	statusText = text
	renderStatus()
	task.delay(1.8, function()
		if statusToken == my then
			statusText = "Đã sẵn sàng"
			renderStatus()
		end
	end)
end

----------------------------------------------------------------
-- Thành phần: card, hàng, công tắc, dropdown
----------------------------------------------------------------
-- Khung viền 7 màu cầu vồng: màu xoay vòng liên tục + viền nhấp nháy
-- (stroke để màu trắng để gradient hiện đúng màu cầu vồng)
local function rainbowStroke(o, thickness)
	local st = new("UIStroke", {
		Color = Color3.new(1, 1, 1), Thickness = (thickness or 3) * 0.7, Transparency = 0.55,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, o)
	local g = new("UIGradient", { Color = RAINBOW }, st)
	TweenService:Create(g, TweenInfo.new(8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()
	TweenService:Create(st, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.25 }):Play()
	return st
end

-- đổi viền thẻ chức năng (card) sang khung 7 màu
local function rainbowCard(c)
	local old = c:FindFirstChildOfClass("UIStroke")
	if old then old:Destroy() end
	return rainbowStroke(c, 3)
end

local function card(parent, order, icon, titleRich, subtitleText, color, titleColor)
	local c = new("Frame", {
		BackgroundColor3 = PANEL, BackgroundTransparency = 0.7, LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, parent)
	corner(c, 32)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(176, 186, 226)) }, c)
	stroke(c, color, 3, 0.1)
	pad(c, 22, 24, 22, 24)
	list(c, 14)
	local h = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 180), LayoutOrder = 0 }, c)
	label(h, { Text = icon, TextSize = 40, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromOffset(130, 180) })
	label(h, { RichText = true, Text = titleRich, TextSize = 32, Font = F_BOLD, TextColor3 = titleColor or color,
		Position = UDim2.fromOffset(150, 4), Size = UDim2.new(1, -150, 0, 108) })
	label(h, { Text = subtitleText, TextSize = 19, TextColor3 = MUTED, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(150, 112), Size = UDim2.new(1, -150, 0, 66) })
	return c
end

local ROW_H = 116 -- chiều cao mỗi hàng chức năng (gọn: cũ là 130)

local function row(parent, order, icon, text, rightWidth)
	local r = new("Frame", { BackgroundColor3 = ROW, BackgroundTransparency = 0.75, LayoutOrder = order, Size = UDim2.new(1, 0, 0, ROW_H) }, parent)
	corner(r, 26)
	local rs = stroke(r, ROWLINE, 2, 0.6)
	new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(168, 180, 218)) }, r) -- sáng bên trái, tối dần sang phải
	-- rê chuột vào hàng: viền sáng lên theo màu giao diện
	r.MouseEnter:Connect(function()
		if State["Hiệu Ứng Đẹp"] == false then return end
		TweenService:Create(rs, TweenInfo.new(0.3, Enum.EasingStyle.Sine), { Color = theme.accent2, Transparency = 0.3 }):Play()
	end)
	r.MouseLeave:Connect(function()
		TweenService:Create(rs, TweenInfo.new(0.4, Enum.EasingStyle.Sine), { Color = ROWLINE, Transparency = 0.7 }):Play()
	end)
	label(r, { Text = icon, TextSize = 34, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(120, ROW_H) })
	label(r, { Text = text, TextSize = 28, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(150, 0), Size = UDim2.new(1, -(150 + rightWidth), 1, 0) })
	return r
end

local function toggle(parent, order, icon, text, default, group)
	local r = row(parent, order, icon, text, 240)
	State[text] = default
	if group then
		Groups[group] = Groups[group] or {}
		table.insert(Groups[group], text)
	end
	local sw = new("TextButton", {
		Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -32, 0.5, 0), Size = UDim2.fromOffset(180, 96), BackgroundColor3 = OFF,
	}, r)
	corner(sw, 48)
	-- lớp chuyển sắc (accent → accent2) hiện lên khi công tắc BẬT
	local glow = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 }, sw)
	corner(glow, 48)
	local glowG = new("UIGradient", { Color = ColorSequence.new(theme.accent, theme.accent2) }, glow)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(76, 76), BackgroundColor3 = Color3.new(1, 1, 1) }, sw)
	corner(knob, 38)
	stroke(knob, Color3.new(0, 0, 0), 3, 0.82) -- viền mờ cho nút tròn nổi khối

	local function paint(animate)
		local on = State[text]
		local info = (animate and State["Hiệu Ứng Đẹp"] ~= false) and TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) or TweenInfo.new(0)
		glowG.Color = ColorSequence.new(theme.accent, theme.accent2)
		TweenService:Create(glow, info, { BackgroundTransparency = on and 0 or 1 }):Play()
		TweenService:Create(sw, info, { BackgroundColor3 = on and theme.accent or OFF }):Play()
		TweenService:Create(knob, info, {
			Position = on and UDim2.new(1, -86, 0.5, 0) or UDim2.new(0, 10, 0.5, 0),
			BackgroundColor3 = on and Color3.new(1, 1, 1) or Color3.fromRGB(174, 185, 221),
		}):Play()
	end
	themed(function() paint(false) end)

	sw.Activated:Connect(function()
		State[text] = not State[text]
		paint(true)
		setStatus((State[text] and "Đã bật: " or "Đã tắt: ") .. text)
		local cb = Callbacks[text]
		if cb then task.spawn(cb, State[text]) end
	end)
end

local function dropdown(parent, order, icon, text, options, default, onChange)
	local r = row(parent, order, icon, text, 600)
	local btn = new("TextButton", {
		Text = default .. "  ▾", TextSize = ts(24), Font = F_MED, TextColor3 = TEXT, AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(12, 24, 56), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -24, 0.5, 0), Size = UDim2.fromOffset(520, 104),
	}, r)
	corner(btn, 22)
	stroke(btn, ROWLINE, 2, 0.5)

	local menu = new("Frame", {
		Visible = false, ZIndex = 20, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 0, -8),
		Size = UDim2.fromOffset(520, #options * 104 + 16), BackgroundColor3 = Color3.fromRGB(12, 24, 56),
	}, btn)
	corner(menu, 22)
	local ms = stroke(menu, theme.accent, 2, 0)
	themed(function() ms.Color = theme.accent end)
	pad(menu, 8, 8, 8, 8)
	list(menu, 0)
	for i, o in ipairs(options) do
		local ob = new("TextButton", {
			Text = o, TextSize = ts(24), Font = F_MED, TextColor3 = TEXT, BackgroundTransparency = 1,
			ZIndex = 21, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 104),
		}, menu)
		ob.Activated:Connect(function()
			btn.Text = o .. "  ▾"
			menu.Visible = false
			onChange(o)
		end)
	end
	btn.Activated:Connect(function() menu.Visible = not menu.Visible end)
end

local function slider(parent, order, icon, text, minV, maxV, default, onChange)
	local SH = 240 -- chiều cao hàng: nửa trên = tên + số, nửa dưới = thanh trượt
	local r = new("Frame", { BackgroundColor3 = ROW, BackgroundTransparency = 0.75, LayoutOrder = order, Size = UDim2.new(1, 0, 0, SH) }, parent)
	corner(r, 26)
	local rs = stroke(r, ROWLINE, 2, 0.6)
	new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(168, 180, 218)) }, r)
	r.MouseEnter:Connect(function()
		if State["Hiệu Ứng Đẹp"] == false then return end
		TweenService:Create(rs, TweenInfo.new(0.3, Enum.EasingStyle.Sine), { Color = theme.accent2, Transparency = 0.3 }):Play()
	end)
	r.MouseLeave:Connect(function()
		TweenService:Create(rs, TweenInfo.new(0.4, Enum.EasingStyle.Sine), { Color = ROWLINE, Transparency = 0.7 }):Play()
	end)
	label(r, { Text = icon, TextSize = 34, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(120, 130) })
	label(r, { Text = text, TextSize = 28, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(150, 0), Size = UDim2.new(1, -(150 + 360), 0, 130) })
	local valueLabel = label(r, { Text = tostring(default), TextSize = 30, Font = F_BOLD,
		TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -32, 0, 0), Size = UDim2.fromOffset(320, 130) })
	themed(function() valueLabel.TextColor3 = theme.accent2 end)

	local BTN, CY = 110, 180 -- cỡ nút -/+ và tâm dọc của thanh trượt
	local function stepBtn(txt, anchorX, x)
		local b = new("TextButton", {
			Text = txt, TextSize = ts(30), Font = F_BOLD, TextColor3 = TEXT, AutoButtonColor = false,
			BackgroundColor3 = OFF, BorderSizePixel = 0, AnchorPoint = Vector2.new(anchorX, 0.5),
			Position = UDim2.new(anchorX, x, 0, CY), Size = UDim2.fromOffset(BTN, BTN),
		}, r)
		corner(b, 28)
		stroke(b, ROWLINE, 2, 0.45)
		return b
	end
	local minus = stepBtn("−", 0, 150)
	local plus = stepBtn("+", 1, -32)

	-- vùng chạm (cao hơn thanh để dễ kéo bằng ngón tay)
	local hit = new("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 150 + BTN + 50, 0, CY), Size = UDim2.new(1, -(150 + BTN + 50 + 32 + BTN + 50), 0, 130),
	}, r)
	local track = new("Frame", {
		BackgroundColor3 = OFF, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 28),
	}, hit)
	corner(track, 14)
	local fill = new("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, track)
	corner(fill, 14)
	local knob = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(72, 72),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2,
	}, track)
	corner(knob, 36)
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	local fillG = new("UIGradient", {}, fill)
	local knobRing = stroke(knob, theme.accent2, 4, 0)
	themed(function()
		fillG.Color = ColorSequence.new(theme.accent, theme.accent2)
		knobRing.Color = theme.accent2
	end)

	local value = math.clamp(default, minV, maxV)
	local function render()
		local a = (value - minV) / (maxV - minV)
		fill.Size = UDim2.fromScale(a, 1)
		knob.Position = UDim2.fromScale(a, 0.5)
		valueLabel.Text = tostring(value)
	end
	local function set(v)
		value = math.clamp(math.floor(v + 0.5), minV, maxV)
		render()
		onChange(value)
	end
	render()

	minus.Activated:Connect(function() set(value - 1) end)
	plus.Activated:Connect(function() set(value + 1) end)

	local function setFromX(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		set(minV + a * (maxV - minV))
	end
	local sliding = false
	local scroller = parent:FindFirstAncestorOfClass("ScrollingFrame")
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			if scroller then scroller.ScrollingEnabled = false end -- đang kéo thì không cuộn trang
			setFromX(input.Position.X)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					sliding = false
					if scroller then scroller.ScrollingEnabled = true end
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)
end

----------------------------------------------------------------
-- Các trang: MỖI TAB LÀ MỘT TRANG RIÊNG BIỆT
----------------------------------------------------------------
local TABS = {
	{ "🏠", "Thông Tin" }, { "📖", "Hướng Dẫn Sử Dụng" }, { "👤", "Player" }, { "⚙️", "Core" }, { "👁️", "ESP" }, { "🧩", "Bản Script Để Quét" }, { "🔎", "Quét Kèm" }, { "📋", "Các Chức Năng Quét" }, { "🎚️", "Cài Đặt" },
}

local pages, navByName = {}, {}

local function newPage(name)
	local p = new("ScrollingFrame", {
		Name = name, Visible = false, BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 16,
		ScrollBarImageTransparency = 0.2, TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png", BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Position = UDim2.fromOffset(SIDE_W + MARG * 2, BODY_TOP), Size = UDim2.new(1, -(SIDE_W + MARG * 3), 1, -(BODY_TOP + BOT)),
	}, main)
	pad(p, 4, 30, 4, 4)
	list(p, 20)
	pages[name] = p
	themed(function() p.ScrollBarImageColor3 = theme.accent2 end)
	return p
end

local function showTab(name)
	local page = pages[name]
	local wasVisible = page.Visible
	for n, p in pairs(pages) do
		if n ~= name and p.Visible then
			p:SetAttribute("SavedScrollY", p.CanvasPosition.Y) -- nhớ vị trí đã vuốt của tab sắp rời đi
		end
		p.Visible = (n == name)
	end
	if not wasVisible then
		if State["Hiệu Ứng Đẹp"] ~= false then
			local home = UDim2.fromOffset(SIDE_W + MARG * 2, BODY_TOP)
			page.Position = home + UDim2.fromOffset(0, 20)
			TweenService:Create(page, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = home }):Play()
		end
		-- quay lại tab cũ: trả về đúng vị trí đã vuốt (lần đầu vào tab thì ở đầu trang)
		local y = page:GetAttribute("SavedScrollY") or 0
		page.CanvasPosition = Vector2.new(0, y)
		-- trang vừa hiện có thể chưa tính xong độ dài nội dung nên bị kẹp về 0: đặt lại vài khung hình đầu
		task.spawn(function()
			for _ = 1, 3 do
				task.wait()
				if not page.Visible or math.abs(page.CanvasPosition.Y - y) < 1 then return end
				page.CanvasPosition = Vector2.new(0, y)
			end
		end)
	end
	local ti = (State["Hiệu Ứng Đẹp"] ~= false) and TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) or TweenInfo.new(0)
	for n, b in pairs(navByName) do
		local on = (n == name)
		b:SetAttribute("on", on)
		TweenService:Create(b, ti, { BackgroundTransparency = on and 0.12 or 1 }):Play()
		local bar = b:FindFirstChild("Bar")
		if bar then
			TweenService:Create(bar, ti, {
				BackgroundTransparency = on and 0 or 1,
				Size = UDim2.new(0, 10, on and 0.58 or 0, 0),
			}):Play()
		end
	end
end

-- Tab: Player
local playerCard = card(newPage("Player"), 1, "👤", 'Player <font size="' .. SMALL .. '">(Nhân Vật)</font>', "Tối ưu sức mạnh nhân vật", Color3.fromRGB(34, 211, 160))
rainbowCard(playerCard)
toggle(playerCard, 1, "🛡️", "God Mode", false, "Player")
toggle(playerCard, 2, "🏃", "Speed Hack", true, "Player")
slider(playerCard, 3, "⚡", "Tốc Độ Chạy", SPEED_MIN, SPEED_MAX, SPEED_DEFAULT, function(v)
	setSpeedValue(v)
	setStatus("Tốc độ chạy: " .. v)
end)
toggle(playerCard, 4, "⬆️", "Jump Power", false, "Player")
slider(playerCard, 5, "🦘", "Sức Nhảy", JUMP_MIN, JUMP_MAX, JUMP_DEFAULT, function(v)
	setJumpValue(v)
	setStatus("Sức nhảy: " .. v)
end)
toggle(playerCard, 6, "💚", "Full Health", false, "Player")
toggle(playerCard, 7, "👻", "Tàn Hình", false, "Player")
toggle(playerCard, 8, "🧱", "Đi Xuyên Tường", true, "Player") -- mặc định BẬT
toggle(playerCard, 9, "🕊️", "Bay (Fly)", false, "Player")
slider(playerCard, 10, "🚀", "Tốc Độ Bay", FlyAPI.MIN, FlyAPI.MAX, FlyAPI.DEFAULT, function(v)
	FlyAPI.setSpeed(v)
	setStatus("Tốc độ bay: " .. v)
end)

-- Nút nổi ▲ / ▼ của chế độ Bay (giữ để bay lên / xuống) - chỉ hiện khi bật Bay, vẫn dùng được khi menu đang ẩn.
-- Đặt trong khối do ... end để không thêm biến local ở cấp ngoài cùng.
do
	local flyBox = new("Frame", {
		Name = "VuDongFlyButtons", BackgroundTransparency = 1, Visible = false, ZIndex = 50,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -24, 0.5, 0),
		Size = UDim2.fromOffset(110, 240),
	}, gui)
	list(flyBox, 20)
	local function flyBtn(text, order, dir)
		local b = new("TextButton", {
			Text = text, TextSize = 44, Font = F_BOLD, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
			BackgroundColor3 = theme.accent, BackgroundTransparency = 0.15, LayoutOrder = order,
			Size = UDim2.fromOffset(110, 110), ZIndex = 51,
		}, flyBox)
		corner(b, 26)
		stroke(b, Color3.new(1, 1, 1), 2, 0.5)
		themed(function() b.BackgroundColor3 = theme.accent end)
		local held
		b.InputBegan:Connect(function(input)
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
				held = input
				FlyAPI.hold(dir, true)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if held and (input == held or (held.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseButton1)) then
				held = nil
				FlyAPI.hold(dir, false)
			end
		end)
	end
	flyBtn("▲", 1, 1)
	flyBtn("▼", 2, -1)
	FlyAPI.onChange = function(on)
		flyBox.Visible = on
	end
end

-- Tab: ESP
local espCard = card(newPage("ESP"), 1, "👁️", 'ESP <font size="' .. SMALL .. '">(Nhìn Xuyên)</font>', "Thấy người chơi & rương xuyên tường", Color3.fromRGB(248, 113, 113))
rainbowCard(espCard)
toggle(espCard, 1, "🎯", "ESP Người Chơi", false, "ESP")
toggle(espCard, 2, "🏷️", "ESP Tên", false, "ESP")
toggle(espCard, 3, "❤️", "ESP Máu", false, "ESP")
toggle(espCard, 4, "📏", "ESP Khoảng Cách", false, "ESP")
toggle(espCard, 5, "📦", "ESP Rương", false, "ESP")
dropdown(espCard, 6, "🎨", "Màu ESP", ESP_COLOR_NAMES, "Đỏ", function(name)
	espColor = ESP_COLORS[name]
	setStatus("Màu ESP: " .. name)
end)
toggle(espCard, 7, "🌙", "Nhìn Xuyên Bóng Tối", true, "ESP") -- mặc định BẬT

-- Tab: Core
-- Tự Động Mở Rương: BAY tới rương rồi GIỮ nút mở (ProximityPrompt) cho tới khi mở xong.
--   * Phạm vi KHÔNG giới hạn: quét toàn bộ map, luôn bay tới rương mở được GẦN NHẤT.
--   * CHỈ mở rương KHÔNG bị khóa (bỏ qua rương khóa / đã mở / nút đang tắt).
--   * Bay quét luôn giữ độ cao HOVER stud trên mặt đất / đường ray (không bay dưới đất) - chỉnh HOVER trong hàm linePoint.
--   * Tự Đổi Server: 15 giây liên tục không có rương nào để mở thì sang server khác (chỉnh HOP_AFTER / PLACE / REEXEC trong hàm loop).
--   * ĐỨNG DƯỚI rương khi mở: bay tới điểm ngay dưới nút mở (chỉnh UNDER / DEPTH trong hàm moveTo bên dưới).
--   * Quét Đường Thẳng: khi chưa có rương mở được thì bay thẳng từ điểm xuất phát (map chỉ mở / hiện rương khi đi tới),
--     gặp rương thì bay đi nhặt rồi QUAY LẠI đúng điểm trên đường và bay tiếp.
-- Đặt trong khối do ... end để không thêm biến local cấp ngoài cùng (file đã gần chạm giới hạn 200 local).
-- >>> Rương trong game của bạn tên khác / cách khóa khác thì sửa CORE_CHEST_WORDS và coreExtraLocked bên dưới. <<<
do
	local FLY_MIN, FLY_MAX, FLY_DEFAULT = 20, 10000, 4500 -- chest flight speed (studs / second)
	local instantProximity = true -- always-on instant activation for chest prompts
	-- Always attempt to skip active cutscenes; this remote accepts no arguments.
	task.spawn(function()
		local cutsceneRF
		local ok = pcall(function()
			cutsceneRF = game:GetService("ReplicatedStorage")
				:WaitForChild("Packages")
				:WaitForChild("_Index")
				:WaitForChild("sleitnick_knit@1.4.6")
				:WaitForChild("knit")
				:WaitForChild("Services")
				:WaitForChild("CutSceneService")
				:WaitForChild("RF")
				:WaitForChild("VoteSkip")
		end)
		if not ok or not cutsceneRF then
			warn("[VuDong] Could not find the cutscene skip remote.")
			return
		end
		while true do
			pcall(function() cutsceneRF:InvokeServer() end)
			task.wait(1)
		end
	end)
	local SCAN_MAX = math.huge -- bay quét KHÔNG GIỚI HẠN (muốn giới hạn thì đổi thành số stud, vd 30000: hết thì quay về điểm xuất phát)
	local SCAN_SLICE = 0.3 -- cứ bay quét chừng này giây thì dừng xem có rương mới không
	local DIR_MODES = { "Hướng Camera", "Dò Đường Ray", "+X", "-X", "+Z", "-Z" } -- các kiểu chọn hướng bay quét
	local RECHECK = 120 -- sau khi thử mở 1 rương, giây chờ rồi mới quay lại rương đó (rương hồi lại)
	local CORE_CHEST_WORDS = { "chest", "rương", "ruong", "RƯƠNG" } -- tên (hoặc chữ trên nút) chứa từ này = rương
	local CORE_CHEST_IGNORE = { "plate", "armor", "armour" } -- bỏ qua tên chứa các từ này (vd: ChestPlate = áo giáp)

	-- NÚT / BIỂU TƯỢNG KHÓA nổi trên rương (vd: ổ khóa đỏ): rương có biểu tượng này đang HIỆN thì KHÔNG mở.
	-- Nhận biết: tên GUI chứa "Lock/Khóa", chữ 🔒 / "Locked", hoặc ảnh có id nằm trong CORE_LOCK_IMAGES.
	local CORE_LOCK_IMAGES = {} -- điền id ảnh ổ khóa nếu biết, vd: { ["123456789"] = true }
	-- true = BẤT KỲ biểu tượng ảnh nào đang hiện trên rương (BillboardGui / SurfaceGui) đều coi là nút khóa.
	-- Nếu rương mở được mà bị bỏ qua oan thì đổi thành false.
	local CORE_ANY_ICON_IS_LOCK = true

	-- Móc riêng cho game của bạn: trả về true nếu rương này BỊ KHÓA (root = model rương, prompt = nút mở).
	-- Mặc định không làm gì; ví dụ: return root:FindFirstChild("Padlock") ~= nil
	local function coreExtraLocked(root, prompt)
		return false
	end

	local flySpeed = FLY_DEFAULT
	local scanOn, dirMode, scanSpeed = true, DIR_MODES[2], 2300 -- bay quét đường thẳng: bật / kiểu hướng / tốc độ (stud / giây)
	local line = nil -- đường bay quét: { o = điểm xuất phát, d = hướng (nằm ngang), t = đã bay bao xa, done, home, msg }
	local on, runId = false, 0
	local cand = {} -- cand[prompt] = model/part rương chứa nút đó
	local done = {} -- done[prompt] = thời điểm đã thử mở
	local scanConns = {}
	local stepConn, bv, flying = nil, nil, false
	local colSaved = setmetatable({}, { __mode = "k" }) -- các phần thân bị tắt va chạm khi bay (để trả lại)

	local function has(s, w)
		return string.find(s, w, 1, true) ~= nil
	end

	local function chestMatch(name)
		if type(name) ~= "string" or name == "" then return false end
		local l = string.lower(name)
		for _, bad in ipairs(CORE_CHEST_IGNORE) do
			if has(l, bad) then return false end
		end
		for _, kw in ipairs(CORE_CHEST_WORDS) do
			if has(l, kw) or has(name, kw) then return true end
		end
		return false
	end

	----------------------------------------------------------------
	-- Nhận biết rương KHÓA / đã mở
	----------------------------------------------------------------
	-- chữ báo khóa (trên nút, tên, giá trị chữ). "Unlocked / Đã mở khóa" = KHÔNG khóa.
	local function lockedText(t)
		if type(t) ~= "string" or t == "" then return false end
		local l = string.lower(t)
		if has(l, "unlocked") or has(l, "đã mở khóa") or has(l, "đã mở khoá") or has(t, "ĐÃ MỞ KHÓA") or has(t, "ĐÃ MỞ KHOÁ") then
			return false
		end
		if has(l, "locked") or string.find(l, "%f[%a]lock%f[%A]") or string.find(l, "%f[%a]unlock%f[%A]") or string.find(l, "%f[%a]key%f[%A]") then
			return true
		end
		if has(l, "khóa") or has(l, "khoá") or has(t, "KHÓA") or has(t, "KHOÁ") or has(l, "chìa") or has(t, "CHÌA") then
			return true
		end
		return false
	end

	local function truthy(v)
		local t = typeof(v)
		if t == "boolean" then return v end
		if t == "number" then return v ~= 0 end
		if t == "string" then
			local l = string.lower(v)
			return not (l == "" or l == "false" or l == "0" or l == "no")
		end
		return v ~= nil
	end

	local DONE_NAMES = {
		opened = true, isopened = true, isopen = true, looted = true, islooted = true, claimed = true, isclaimed = true,
		collected = true, iscollected = true, used = true, isused = true, empty = true, isempty = true,
	}

	-- một cặp tên / giá trị (Attribute hoặc BoolValue...) cho biết rương khóa hay đã mở không → trả về tên khớp, hoặc nil
	local function judge(name, value)
		local n = string.lower((string.gsub(name, "[^%w]", "")))
		if n == "" then return nil end
		if has(n, "unlocked") then
			if not truthy(value) then return name end -- Unlocked = false → đang khóa
			return nil
		end
		if n == "lock" or n == "locked" or n == "islocked" or n == "khoa" or n == "dakhoa"
			or string.sub(n, 1, 6) == "locked" or string.sub(n, -6) == "locked" then
			if truthy(value) then return name end
			return nil
		end
		if DONE_NAMES[n] then
			if truthy(value) then return name end
			return nil
		end
		if type(value) == "string" and #value <= 24 and lockedText(value) then return name end
		return nil
	end

	-- xem Attribute và các Value con (BoolValue, StringValue...) của 1 vật
	local function inspect(inst)
		local ok, res = pcall(function()
			for k, v in pairs(inst:GetAttributes()) do
				local r = judge(k, v)
				if r then return r end
			end
			for _, c in ipairs(inst:GetChildren()) do
				if c:IsA("ValueBase") then
					local r = judge(c.Name, c.Value)
					if r then return r end
				end
			end
			return nil
		end)
		if ok then return res end
		return nil
	end

	----------------------------------------------------------------
	-- NÚT / BIỂU TƯỢNG KHÓA nổi trên rương (BillboardGui / SurfaceGui)
	----------------------------------------------------------------
	local function lockWordName(name)
		if type(name) ~= "string" or name == "" then return false end
		local l = string.lower(name)
		if has(l, "unlock") then return false end
		if string.find(name, "Lock") or string.find(l, "%f[%a]lock") or has(l, "padlock") then return true end
		if has(l, "khóa") or has(l, "khoá") or has(name, "KHÓA") or has(name, "KHOÁ") or string.find(l, "%f[%a]khoa") then return true end
		return false
	end

	-- GUI này có đang HIỆN không (nó và mọi cha đều bật)
	local function guiVisible(g)
		local a = g
		while a and a ~= game do
			if a:IsA("GuiObject") and not a.Visible then return false end
			if a:IsA("LayerCollector") and not a.Enabled then return false end
			a = a.Parent
		end
		if (g:IsA("ImageLabel") or g:IsA("ImageButton")) and g.ImageTransparency >= 0.99 then return false end
		return true
	end

	-- phần tử GUI này có phải "nút khóa" không → lý do, hoặc nil
	local function lockGuiWhy(g)
		if lockWordName(g.Name) then return "tên " .. g.Name end
		if g:IsA("TextLabel") or g:IsA("TextButton") then
			local t = g.Text
			if has(t, "🔒") or has(t, "🔐") or lockedText(t) then return "chữ khóa" end
		elseif g:IsA("ImageLabel") or g:IsA("ImageButton") then
			local img = g.Image
			if img ~= "" then
				local id = string.match(img, "%d+")
				if id and CORE_LOCK_IMAGES[id] then return "ảnh khóa " .. id end
				if CORE_ANY_ICON_IS_LOCK then return "biểu tượng " .. g.Name end
			end
		end
		return nil
	end

	local bbs = {} -- các BillboardGui đặt ở PlayerGui (Adornee = vật trong map)
	local function refreshBBs()
		table.clear(bbs)
		local pg = player:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		for _, c in ipairs(pg:GetChildren()) do
			if c:IsA("BillboardGui") then
				table.insert(bbs, c)
			elseif c:IsA("Folder") then
				for _, c2 in ipairs(c:GetChildren()) do
					if c2:IsA("BillboardGui") then table.insert(bbs, c2) end
				end
			end
		end
	end

	local function layerWhy(layer)
		if layer.Name == "VDMarkInfo" or not guiVisible(layer) then return nil end -- VDMarkInfo = nhãn ESP của menu này
		if lockWordName(layer.Name) then return "tên " .. layer.Name end
		for _, g in ipairs(layer:GetDescendants()) do
			if g:IsA("GuiObject") and guiVisible(g) then
				local w = lockGuiWhy(g)
				if w then return w end
			end
		end
		return nil
	end

	-- tìm nút khóa đang hiện trên rương: GUI nằm trong rương, hoặc Billboard ở PlayerGui gắn (Adornee) vào rương
	local function lockIconWhy(root)
		if not root then return nil end
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
				local w = layerWhy(d)
				if w then return w end
			end
		end
		for _, bb in ipairs(bbs) do
			local ad = bb.Adornee
			if ad and (ad == root or ad:IsDescendantOf(root)) then
				local w = layerWhy(bb)
				if w then return w end
			end
		end
		return nil
	end

	-- trả về LÝ DO không được mở (khóa / đã mở / nút đang tắt); nil = mở được
	local function lockReason(p, root)
		if not p.Enabled then return "nút đang tắt" end
		if lockedText(p.ActionText) or lockedText(p.ObjectText) then return "chữ trên nút" end
		if root and lockedText(root.Name) then return "tên rương" end
		local a = p
		while a and a ~= workspace do
			local w = inspect(a)
			if w then return "thuộc tính " .. w end
			if a == root then break end
			a = a.Parent
		end
		local ok, w = pcall(lockIconWhy, root)
		if ok and w then return "nút khóa (" .. w .. ")" end
		local ok2, extra = pcall(coreExtraLocked, root, p)
		if ok2 and extra == true then return "coreExtraLocked" end
		return nil
	end

	local lockCache, seenLock = {}, {} -- nhớ kết quả 2 giây cho nhẹ máy; seenLock để chỉ in log 1 lần
	local function lockReasonCached(p, root, now)
		local c = lockCache[p]
		if c and now - c.t < 2 then return c.why end
		local why = lockReason(p, root)
		lockCache[p] = { t = now, why = why }
		return why
	end

	----------------------------------------------------------------
	-- Tìm rương (nút ProximityPrompt thuộc một rương)
	----------------------------------------------------------------
	local function chestRootOf(p)
		local a, d = p.Parent, 0
		while a and a ~= workspace and d < 4 do
			if (a:IsA("Model") or a:IsA("BasePart")) and chestMatch(a.Name) then
				local r = a
				while r.Parent and r.Parent:IsA("Model") and chestMatch(r.Parent.Name) do r = r.Parent end
				return r
			end
			a, d = a.Parent, d + 1
		end
		if chestMatch(p.Name) or chestMatch(p.ObjectText) or chestMatch(p.ActionText) then
			return p.Parent
		end
		return nil
	end

	local function promptPos(p)
		local a = p.Parent
		if not a then return nil end
		if a:IsA("Attachment") then return a.WorldPosition end
		if a:IsA("BasePart") then return a.Position end
		if a:IsA("Model") then return a:GetPivot().Position end
		return nil
	end

	local function consider(d)
		if not d:IsA("ProximityPrompt") or cand[d] then return end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr.Character and d:IsDescendantOf(plr.Character) then return end -- không đụng nút trên người chơi
		end
		local r = chestRootOf(d)
		if r then cand[d] = r end
	end

	local function startScan(token)
		table.insert(scanConns, workspace.DescendantAdded:Connect(consider))
		table.insert(scanConns, workspace.DescendantRemoving:Connect(function(d)
			cand[d] = nil
			done[d] = nil
			lockCache[d] = nil
			seenLock[d] = nil
		end))
		task.spawn(function() -- quét cả map (chia nhỏ để không giật)
			local n = 0
			for _, d in ipairs(workspace:GetDescendants()) do
				if not on or runId ~= token then return end
				consider(d)
				n += 1
				if n % 1500 == 0 then task.wait() end
			end
		end)
	end

	----------------------------------------------------------------
	-- Bay: giữ nhân vật lơ lửng (BodyVelocity), tắt va chạm khi đang bay, dời CFrame về phía rương
	----------------------------------------------------------------
	local function getRoot()
		local hum = getHumanoid()
		if hum and hum.Health > 0 then return hum.RootPart end
		return nil
	end

	local function engage(root)
		flying = true
		if not bv or bv.Parent ~= root then
			if bv then bv:Destroy() end
			bv = Instance.new("BodyVelocity")
			bv.Name = "VuDongCoreHover"
			bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
			bv.Velocity = Vector3.zero
			bv.Parent = root
		end
	end

	local function release() -- thôi bay: gỡ lực giữ, trả lại va chạm
		flying = false
		if bv then
			bv:Destroy()
			bv = nil
		end
		for part in pairs(colSaved) do
			if part.Parent then part.CanCollide = true end
			colSaved[part] = nil
		end
	end

	local function startStep()
		if stepConn then return end
		stepConn = RunService.Stepped:Connect(function()
			if not flying then return end
			local char = player.Character
			if not char then return end
			for _, part in ipairs(char:GetChildren()) do
				if part:IsA("BasePart") and part.CanCollide then
					colSaved[part] = true
					part.CanCollide = false
				end
			end
		end)
	end

	-- bay tới điểm getTarget() (cách <= stopDist stud) với tốc độ flySpeed; true nếu tới nơi
	local function moveToPos(token, getTarget, stopDist)
		local deadline
		while on and runId == token do
			local dt = math.min(RunService.Heartbeat:Wait(), 0.1)
			local root = getRoot()
			local target = getTarget()
			if not root or not target then return false end
			engage(root)
			local delta = target - root.Position
			local dist = delta.Magnitude
			deadline = deadline or (os.clock() + dist / math.max(flySpeed, 1) + 10)
			if dist <= stopDist then
				root.AssemblyLinearVelocity = Vector3.zero
				return true
			end
			if os.clock() > deadline then return false end -- kẹt quá lâu: bỏ
			root.CFrame = root.CFrame + delta.Unit * math.min(flySpeed * dt, dist - stopDist * 0.5)
			root.AssemblyLinearVelocity = Vector3.zero
		end
		return false
	end

	-- bay tới nút mở rương p và ĐỨNG Ở DƯỚI rương (ngay dưới vị trí nút, không đứng cạnh / trên mặt rương)
	-- trả về: tới nơi (true / false), và độ sâu đã đứng dưới rương (nil nếu tắt chế độ đứng dưới)
	local function moveTo(token, p, stopDist)
		local UNDER = true -- true = đứng DƯỚI rương để mở; false = như cũ (dừng cách nút vài stud)
		local DEPTH = 3 -- đứng thấp hơn nút bao nhiêu stud (tự giảm nếu tầm bấm của nút nhỏ)
		if not UNDER then
			return moveToPos(token, function()
				if not p.Parent then return nil end
				return promptPos(p)
			end, stopDist)
		end
		local depth = math.clamp(DEPTH, 1, math.max(1, p.MaxActivationDistance - 2))
		local ok = moveToPos(token, function()
			if not p.Parent then return nil end
			local pos = promptPos(p)
			return pos and (pos - Vector3.new(0, depth, 0))
		end, 1)
		return ok, depth
	end

	----------------------------------------------------------------
	-- BAY QUÉT ĐƯỜNG THẲNG: từ điểm xuất phát bay thẳng theo 1 hướng để mở map / hiện rương.
	-- Có rương mở được thì bay đi nhặt, xong thì QUAY LẠI đúng điểm trên đường rồi bay tiếp.
	----------------------------------------------------------------
	-- dò hướng đường ray: lấy vài phần "rail / track" gần nhất, chọn phần DÀI nhất, dùng trục dài của nó (chỉ theo phương ngang),
	-- quay về cùng phía với hướng đang nhìn
	local function railDir(pos, facing)
		local found, n = {}, 0
		for _, d in ipairs(workspace:GetDescendants()) do
			n += 1
			if n % 3000 == 0 then task.wait() end
			if d:IsA("BasePart") then
				local l = string.lower(d.Name)
				if (has(l, "rail") or has(l, "track") or has(l, "đường ray") or has(l, "duongray"))
					and not has(l, "railing") and not has(l, "guardrail") and not has(l, "handrail") then
					table.insert(found, { part = d, dist = (d.Position - pos).Magnitude })
				end
			end
		end
		if #found == 0 then return nil end
		table.sort(found, function(x, y) return x.dist < y.dist end)
		local best, bestLen
		for i = 1, math.min(#found, 8) do
			local s = found[i].part.Size
			local len = math.max(s.X, s.Y, s.Z)
			if not bestLen or len > bestLen then best, bestLen = found[i].part, len end
		end
		local s, cf = best.Size, best.CFrame
		local axis
		if s.X >= s.Y and s.X >= s.Z then
			axis = cf.RightVector
		elseif s.Z >= s.Y then
			axis = cf.LookVector
		else
			return nil -- trục dài nhất thẳng đứng: không dùng được
		end
		axis = Vector3.new(axis.X, 0, axis.Z)
		if axis.Magnitude < 0.1 then return nil end
		axis = axis.Unit
		if axis:Dot(facing) < 0 then axis = -axis end
		return axis
	end

	local function pickDir(root)
		local cam = workspace.CurrentCamera
		local look = cam and cam.CFrame.LookVector or root.CFrame.LookVector
		local facing = Vector3.new(look.X, 0, look.Z)
		if facing.Magnitude < 0.05 then
			local rl = root.CFrame.LookVector
			facing = Vector3.new(rl.X, 0, rl.Z)
		end
		if facing.Magnitude < 0.05 then facing = Vector3.new(0, 0, -1) end
		facing = facing.Unit
		if dirMode == "+X" then return Vector3.new(1, 0, 0) end
		if dirMode == "-X" then return Vector3.new(-1, 0, 0) end
		if dirMode == "+Z" then return Vector3.new(0, 0, 1) end
		if dirMode == "-Z" then return Vector3.new(0, 0, -1) end
		if dirMode == "Dò Đường Ray" then
			local d = railDir(root.Position, facing)
			if d then return d end
		end
		return facing -- "Hướng Camera" (hoặc không dò được ray): hướng đang nhìn
	end

	-- tạo đường bay quét mới: điểm xuất phát = chỗ đang đứng lúc này
	local function ensureLine(root)
		if line or not scanOn then return end
		local o = root.Position
		local d = pickDir(root) -- có thể chờ (dò đường ray)
		if line or not scanOn then return end
		line = { o = o, d = d, t = 0, done = false, home = false, msg = 0 }
		print(string.format("[VuDong Core] Bay quét đường thẳng: hướng (%.2f, %.2f)", d.X, d.Z))
	end

	-- điểm đang bay trên đường quét. BAY TRÊN MẶT ĐẤT: dò mặt đất ngay dưới điểm bay, luôn giữ cao hơn mặt đất HOVER stud
	-- (đường lên dốc / có đồi thì tự bay cao lên, không chui xuống dưới đất; hạ xuống từ từ khi đất thấp lại)
	local function linePoint()
		local HOVER = 10 -- cao hơn mặt đất (và đường ray) bao nhiêu stud; muốn bay cao / thấp hơn thì đổi số này
		local DOWN_SPEED = 60 -- tốc độ hạ độ cao tối đa (stud / giây) khi mặt đất thấp xuống
		local p = line.o + line.d * line.t
		local y = line.y or p.Y
		local rp = line.rp
		if not rp then
			rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			pcall(function() rp.RespectCanCollide = true end) -- bỏ qua vật không va chạm (vùng kích hoạt, vách vô hình)
			line.rp = rp
		end
		rp.FilterDescendantsInstances = { player.Character }
		local ty = p.Y -- độ cao đích: ít nhất bằng độ cao lúc bắt đầu quét
		local ok, hit = pcall(function()
			return workspace:Raycast(Vector3.new(p.X, math.max(y, p.Y) + 150, p.Z), Vector3.new(0, -1500, 0), rp)
		end)
		if ok and hit then ty = math.max(ty, hit.Position.Y + HOVER) end
		local now = os.clock()
		local dt = math.min(now - (line.yt or now), 0.2)
		line.yt = now
		if ty >= y then
			y = ty -- cần lên cao thì lên ngay (khỏi chui xuống đất)
		else
			y = math.max(ty, y - DOWN_SPEED * dt) -- cần hạ thì hạ từ từ
		end
		line.y = y
		return Vector3.new(p.X, y, p.Z)
	end

	-- bay tiến dọc đường quét trong dur giây
	local function scanSlice(token, dur)
		local t0 = os.clock()
		while on and runId == token and line and not line.done and os.clock() - t0 < dur do
			local dt = math.min(RunService.Heartbeat:Wait(), 0.1)
			local root = getRoot()
			if not root or not line then return end
			engage(root)
			line.t += math.max(scanSpeed, 1) * dt
			local lp = linePoint()
			root.CFrame = CFrame.lookAt(lp, lp + line.d)
			root.AssemblyLinearVelocity = Vector3.zero
			if os.clock() - line.msg > 1 then
				line.msg = os.clock()
				setStatus("Bay quét đường thẳng: " .. math.floor(line.t) .. " m")
			end
			if line.t >= SCAN_MAX then line.done = true end
		end
	end

	----------------------------------------------------------------
	-- Open chest prompt (optional instant activation)
	----------------------------------------------------------------
	local function openPrompt(p)
		local trig = false
		local c = p.Triggered:Connect(function() trig = true end)
		pcall(function() p.RequiresLineOfSight = false end)
		if instantProximity then
			local fired = false
			if fireproximityprompt then
				fired = pcall(fireproximityprompt, p, 0)
			end
			if not fired then
				local oldHold
				pcall(function() oldHold = p.HoldDuration; p.HoldDuration = 0 end)
				pcall(function() p:InputHoldBegin(); p:InputHoldEnd() end)
				if oldHold ~= nil then pcall(function() p.HoldDuration = oldHold end) end
			end
			task.wait(0.2)
		else
			pcall(function() p:InputHoldBegin() end)
			local need = math.max(p.HoldDuration, 0) + 0.2
			local t0 = os.clock()
			while os.clock() - t0 < need and on and p.Parent do
				task.wait()
			end
			pcall(function() p:InputHoldEnd() end)
			task.wait(0.2)
		end
		-- Fallback if the prompt did not trigger.
		if not trig and p.Parent and p.Enabled and fireproximityprompt then
			pcall(fireproximityprompt, p, 0)
			task.wait(0.2)
		end
		c:Disconnect()
	end

	----------------------------------------------------------------
	-- Vòng lặp chính
	----------------------------------------------------------------
	local function loop(token)
		local idleMsg = 0
		local HOP_AFTER = 15 -- giây liên tục không có rương nào để mở thì tự sang server khác
		local emptySince = nil -- mốc bắt đầu "không có rương để mở"

		-- SANG SERVER KHÁC của game "[⚔️] Drill to Earth's Core" (place id lấy từ link bạn gửi).
		-- Lấy danh sách server công khai (cần executor có game:HttpGet / request), chọn ngẫu nhiên 1 server khác, chưa đầy.
		-- Không lấy được danh sách (hoặc sang server đó không được) thì dùng Teleport thường.
		-- Mỗi bước đều báo ở dòng trạng thái + console (F9) để biết nó dừng ở đâu.
		-- Chuyển server xong script bị tắt: muốn tự chạy lại thì bỏ file vào thư mục autoexec của executor,
		-- hoặc điền REEXEC bên dưới (executor có queue_on_teleport).
		local hopping = false
		local function serverHop()
			if hopping then return end
			hopping = true
			local PLACE = 101906032112547 -- muốn đổi server ngay trong map đang đứng thì đổi thành game.PlaceId
			local PLACE_STR = string.format("%.0f", PLACE) -- viết đủ số (tostring có thể ra dạng 1.019e+14 làm địa chỉ sai)
			local REEXEC = "" -- vd: loadstring(game:HttpGet("https://link-script-cua-ban"))()  (để trống = không tự chạy lại)
			local TS = game:GetService("TeleportService")
			local HS = game:GetService("HttpService")
			local function say(t)
				print("[VuDong Core] " .. t)
				setStatus(t)
			end
			-- tải trang có giới hạn 8 giây (executor treo / chặn thì bỏ, khỏi đứng im mãi)
			local function httpGet(url)
				local result, finished = nil, false
				task.spawn(function()
					local ok, body = pcall(function() return game:HttpGet(url) end)
					if ok and type(body) == "string" and body ~= "" then
						result = body
					else
						local req = (syn and syn.request) or http_request or request
						if req then
							local ok2, res = pcall(req, { Url = url, Method = "GET" })
							if ok2 and type(res) == "table" and type(res.Body) == "string" then result = res.Body end
						end
					end
					finished = true
				end)
				local t0 = os.clock()
				while not finished and os.clock() - t0 < 8 do task.wait(0.1) end
				return result
			end

			say("Đang tìm server khác...")
			if REEXEC ~= "" then
				local q = queue_on_teleport or (syn and syn.queue_on_teleport)
				if q then pcall(q, REEXEC) end
			end
			local failConn = TS.TeleportInitFailed:Connect(function(_, result, msg)
				say("Chuyển server lỗi: " .. tostring(result) .. " - " .. tostring(msg))
			end)
			local pool = {}
			local body = httpGet("https://games.roblox.com/v1/games/" .. PLACE_STR .. "/servers/Public?sortOrder=Asc&limit=100")
			if body then
				local ok, dec = pcall(function() return HS:JSONDecode(body) end)
				if ok and type(dec) == "table" and type(dec.data) == "table" then
					for _, sv in ipairs(dec.data) do
						if sv.id ~= game.JobId and (sv.playing or 0) < (sv.maxPlayers or 0) then
							table.insert(pool, sv.id)
						end
					end
				end
			end
			if #pool > 0 then
				local id = pool[math.random(#pool)]
				say("Sang server " .. string.sub(id, 1, 8) .. "... (" .. #pool .. " server có chỗ)")
				local ok, err = pcall(function() TS:TeleportToPlaceInstance(PLACE, id, player) end)
				if not ok then say("Lỗi TeleportToPlaceInstance: " .. tostring(err)) end
				task.wait(8) -- còn ở đây sau 8 giây = chưa đi được → thử Teleport thường
			else
				say("Không lấy được danh sách server (executor chặn HttpGet / request?)")
			end
			say("Dùng Teleport thường sang server khác")
			local ok, err = pcall(function() TS:Teleport(PLACE, player) end)
			if not ok then say("Lỗi Teleport: " .. tostring(err)) end
			task.wait(10)
			failConn:Disconnect()
			hopping = false
		end

		while on and runId == token do
			local root = getRoot()
			if not root then
				release()
				task.wait(0.5)
				continue
			end

			ensureLine(root) -- bật bay quét: đường bắt đầu từ chỗ đang đứng

			-- chọn rương mở được GẦN NHẤT trong cả map (không giới hạn khoảng cách); rương có nút khóa thì bỏ qua
			refreshBBs()
			local now = os.clock()
			local best, bestD, bestRoot
			local lockedN, lastWhy = 0, nil
			for p, r in pairs(cand) do
				if not p.Parent then
					cand[p] = nil
				elseif not (done[p] and now - done[p] < RECHECK) then
					local pos = promptPos(p)
					if pos then
						local why = lockReasonCached(p, r, now)
						if why then
							lockedN += 1
							lastWhy = (r and r.Name or "rương") .. ": " .. why
							if seenLock[p] ~= why then
								seenLock[p] = why
								print("[VuDong Core] Bỏ qua rương khóa - " .. lastWhy)
							end
						else
							seenLock[p] = nil
							local d = (pos - root.Position).Magnitude
							if not bestD or d < bestD then best, bestD, bestRoot = p, d, r end
						end
					end
				end
			end

			if not best then
				-- After 15 seconds with no available chests, save gear instead of resetting.
				emptySince = emptySince or now
				local saveWhenEmpty = State["Save Gear When No Chests"] ~= false
				local hopWhenEmpty = State["Auto Server Hop"] ~= false
				if (saveWhenEmpty or hopWhenEmpty) and now - emptySince >= HOP_AFTER then
					emptySince = os.clock() + 10 -- prevent repeated calls while the action is processing
					if saveWhenEmpty then
						setStatus("No chests for " .. HOP_AFTER .. " seconds - saving gear...")
						task.spawn(function()
							local ok, err = pcall(function()
								local rf = game:GetService("ReplicatedStorage")
									:WaitForChild("Packages")
									:WaitForChild("_Index")
									:WaitForChild("sleitnick_knit@1.4.6")
									:WaitForChild("knit")
									:WaitForChild("Services")
									:WaitForChild("PlayerService")
									:WaitForChild("RF")
									:WaitForChild("SaveGear")
									return rf:InvokeServer()
							end)
							if ok then
								setStatus("SaveGear remote invoked.")
							else
								warn("[VuDong Core] SaveGear failed: " .. tostring(err))
								setStatus("SaveGear failed - check F9 console.")
							end
						end)
					else
						setStatus("No chests for " .. HOP_AFTER .. " seconds - switching server...")
						task.spawn(serverHop)
					end
				end
				-- không còn rương mở được → bay quét tiếp để mở map / hiện rương
				if scanOn and line then
					if not line.done then
						local lp = linePoint()
						if (lp - root.Position).Magnitude > 6 then -- vừa đi nhặt rương xong: quay lại đúng điểm trên đường
							setStatus("Quay lại đường bay quét")
							moveToPos(token, function() return line and linePoint() end, 4)
						else
							scanSlice(token, SCAN_SLICE)
						end
						continue
					elseif not line.home then -- đã bay hết quãng đường quét: về điểm xuất phát
						setStatus("Hết đường quét - quay về điểm xuất phát")
						moveToPos(token, function() return line and line.o end, 4)
						if line then line.home = true end
						continue
					end
				end
				-- hết đường quét / tắt bay quét: đứng yên chờ rương mới
				release()
				if now - idleMsg > 8 then
					idleMsg = now
					if lockedN > 0 then
						setStatus("Bỏ qua " .. lockedN .. " rương khóa (" .. tostring(lastWhy) .. ")")
					else
						setStatus("Không còn rương nào mở được")
					end
				end
				task.wait(1)
				continue
			end

			emptySince = nil -- có rương để mở: đếm lại từ đầu
			local nm = bestRoot and bestRoot.Name or "rương"
			setStatus("Bay tới: " .. nm .. " (" .. math.floor(bestD) .. " m)" .. (lockedN > 0 and (" · bỏ qua " .. lockedN .. " khóa") or ""))
			local stopDist = math.clamp(best.MaxActivationDistance * 0.5, 2, 6)
			local arrived, underDepth = moveTo(token, best, stopDist)
			if arrived and on and runId == token and best.Parent and not lockReason(best, bestRoot) then
				openPrompt(best)
				setStatus("Đã mở: " .. nm)
				if underDepth then -- mở xong: nhấc nhân vật lên khỏi chỗ đứng dưới rương (khỏi rơi xuống dưới map khi thôi bay)
					local r2 = getRoot()
					if r2 then r2.CFrame = r2.CFrame + Vector3.new(0, underDepth + 5, 0) end
				end
			end
			done[best] = os.clock()
		end
	end

	local function teardown()
		for _, c in ipairs(scanConns) do c:Disconnect() end
		table.clear(scanConns)
		if stepConn then
			stepConn:Disconnect()
			stepConn = nil
		end
		release()
		table.clear(cand)
		table.clear(done)
		table.clear(lockCache)
		table.clear(seenLock)
		line = nil
	end

	Callbacks["Tự Động Mở Rương"] = function(isOn)
		if isOn == on then return end
		runId += 1
		local token = runId
		if isOn then
			on = true
			line = nil -- đường bay quét mới, điểm xuất phát = chỗ đang đứng lúc bật
			startScan(token)
			startStep()
			task.spawn(function()
				loop(token)
				if runId == token then -- vòng lặp tự dừng (không phải do người dùng tắt)
					on = false
					teardown()
				end
			end)
		else
			on = false
			teardown()
		end
	end

	Callbacks["Quét Đường Thẳng"] = function(isOn)
		scanOn = isOn
		line = nil -- bật lại: đường quét mới bắt đầu từ chỗ đang đứng
	end

	-- Core tab UI
	local coreCard = card(newPage("Core"), 1, "⚙️", 'Core <font size="' .. SMALL .. '">(Automation)</font>', "Automation features", Color3.fromRGB(168, 85, 247))
	rainbowCard(coreCard)
	toggle(coreCard, 1, "📦", "Auto Open Chests", true, "Core") -- enabled by default
	Callbacks["Auto Open Chests"] = Callbacks["Tự Động Mở Rương"]
	slider(coreCard, 2, "🚀", "Chest Flight Speed", FLY_MIN, FLY_MAX, FLY_DEFAULT, function(v)
		flySpeed = v
		setStatus("Chest flight speed: " .. v)
	end)
	toggle(coreCard, 3, "➡️", "Straight-Line Scan", true, "Core")
	Callbacks["Straight-Line Scan"] = Callbacks["Quét Đường Thẳng"]
	dropdown(coreCard, 4, "🧭", "Scan Direction", DIR_MODES, DIR_MODES[2], function(name)
		dirMode = name
		line = nil
		setStatus("Scan direction: " .. name)
	end)
	slider(coreCard, 5, "⏩", "Scan Speed", 10, 5000, 2300, function(v)
		scanSpeed = v
		setStatus("Scan speed: " .. v)
	end)
	toggle(coreCard, 6, "🌐", "Auto Server Hop", true, "Core")
	toggle(coreCard, 7, "💾", "Save Gear When No Chests", true, "Core")
	toggle(coreCard, 8, "🔁", "Auto Rejoin Lobby", true, "Core")
	task.spawn(Callbacks["Tự Động Mở Rương"], true) -- start chest automation by default

	----------------------------------------------------------------
	-- Lobby rejoin configuration
	-- Configure the lobby flow below if you use the Auto Rejoin Lobby option.
	----------------------------------------------------------------
	;(function()
		local LOBBY = {
			PLACE_ID = 101906032112547,  -- PlaceId của SẢNH (lấy từ bản quét map)
			MODE = "normal",             -- "normal" = Thông thường | "ranked" = Xếp hạng
			GROUP = 1,                   -- Kích thước nhóm
			FRIENDS_ONLY = false,        -- Chỉ bạn bè: false = TẮT
			KEEP_GEAR = false,           -- hộp "Quay về Phòng Chờ?": true = Lưu trang bị | false = Mất trang bị
			COOLDOWN = 8,                -- giây chờ giữa 2 lần thử chọn thông số / bấm Bắt đầu
			PAD_RETRY = 8,               -- giây chờ giữa 2 lần thử bước lên bệ
			START_WAIT = 25,             -- sau khi bấm Bắt đầu, chờ chừng này giây cho game chuyển trận
			DEBUG = true,                -- in log ra console (F9)
		}
		local WORDS = {
			normal = { "thông thường", "thong thuong", "normal", "casual" },
			ranked = { "xếp hạng", "xep hang", "ranked" },
			group = { "kích thước nhóm", "kich thuoc nhom", "group size", "party size" },
			friends = { "chỉ bạn bè", "chi ban be", "friends only", "friend only" },
			start = { "bắt đầu", "bat dau", "start" },
			back = { "quay về phòng chờ", "quay ve phong cho", "return to lobby", "back to lobby", "return to waiting room", "back to waiting room" },
			keep = { "lưu trang bị", "luu trang bi", "keep gear", "keep equipment", "save gear", "save equipment" },
			lose = { "mất trang bị", "mat trang bi", "lose gear", "lose equipment" },
			minus = { "-", "−", "–", "—" },
			plus = { "+" },
		}

		local function norm(s)
			s = string.gsub(tostring(s or ""), "<[^>]->", "")
			s = string.lower(s)
			s = string.gsub(s, "^%s+", "")
			s = string.gsub(s, "%s+$", "")
			return s
		end

		local function matches(text, list, exact)
			local n = norm(text)
			if n == "" then return false end
			if exact then n = string.gsub(n, "[%s!%.]+$", "") end
			for _, w in ipairs(list) do
				if exact then
					if n == w then return true end
				elseif string.find(n, w, 1, true) then
					return true
				end
			end
			return false
		end

		local function playerGui()
			return player:FindFirstChildOfClass("PlayerGui")
		end

		-- đối tượng đang HIỆN thật sự trên màn hình (mọi cha đều Visible / Enabled)
		local function shown(o)
			local pg = playerGui()
			local x = o
			while x and x ~= pg do
				if x:IsA("GuiObject") and not x.Visible then return false end
				if x:IsA("LayerCollector") and not x.Enabled then return false end
				x = x.Parent
			end
			return x == pg and o.AbsoluteSize.X > 0 and o.AbsoluteSize.Y > 0
		end

		local function isText(o)
			return o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
		end

		local function findText(root, list, exact)
			for _, o in ipairs(root:GetDescendants()) do
				if isText(o) and matches(o.Text, list, exact) and shown(o) then return o end
			end
			return nil
		end

		local function midY(o) return o.AbsolutePosition.Y + o.AbsoluteSize.Y / 2 end
		local function midPt(o) return o.AbsolutePosition + o.AbsoluteSize / 2 end
		local function rowTol(o) return math.max(20, o.AbsoluteSize.Y * 0.6) end

		local function log(t)
			if LOBBY.DEBUG then print("[VuDong Sảnh] " .. t) end
			setStatus(t)
		end

		-- đang ở SẢNH? (đúng PlaceId sảnh, hoặc map có Lobby/Drills)
		local function inLobby()
			if game.PlaceId == LOBBY.PLACE_ID then return true end
			local lb = workspace:FindFirstChild("Lobby")
			return lb ~= nil and lb:FindFirstChild("Drills") ~= nil
		end

		local charAt = 0
		player.CharacterAdded:Connect(function() charAt = os.clock() end)

		-- tìm bảng sảnh: ScreenGui (không phải menu Vu Dong) đang hiện chữ "Kích thước nhóm"
		local cache, lastScan = nil, 0
		local function findLobby(force)
			if cache then
				if cache.group.Parent and shown(cache.group) then return cache end
				cache = nil
			end
			if not force and os.clock() - lastScan < 1.5 then return nil end
			lastScan = os.clock()
			local pg = playerGui()
			if not pg then return nil end
			for _, g in ipairs(pg:GetChildren()) do
				if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "VuDongScriptUI" then
					local lab = findText(g, WORDS.group, false)
					if lab then
						cache = { gui = g, group = lab }
						return cache
					end
				end
			end
			return nil
		end

		----------------------------------------------------------------
		-- BỆ HÀNG CHỜ (workspace.Lobby.Drills ... QueueSpot)
		----------------------------------------------------------------
		local padBad = {} -- bệ -> thời điểm được thử lại

		local function allPads()
			local list = {}
			local lb = workspace:FindFirstChild("Lobby")
			local dr = lb and lb:FindFirstChild("Drills")
			if not dr then return list end
			for _, d in ipairs(dr:GetDescendants()) do
				if d.Name == "QueueSpot" and d:IsA("BasePart") then list[#list + 1] = d end
			end
			return list
		end

		local function occupied(p)
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= player and pl.Character then
					local hr = pl.Character:FindFirstChild("HumanoidRootPart")
					if hr and math.abs(hr.Position.X - p.Position.X) <= p.Size.X / 2
						and math.abs(hr.Position.Z - p.Position.Z) <= p.Size.Z / 2
						and math.abs(hr.Position.Y - p.Position.Y) <= 8 then
						return true
					end
				end
			end
			return false
		end

		-- strict = true: bệ phải State=0, CurrentPlayers=0, chưa DepartureStatus, không ai đứng
		local function padFree(p, strict)
			if p:GetAttribute("DepartureStatus") ~= nil then return false end
			if occupied(p) then return false end
			if strict then
				local cur = p:GetAttribute("CurrentPlayers")
				if type(cur) == "number" and cur > 0 then return false end
				local st = p:GetAttribute("State")
				if st ~= nil and st ~= 0 then return false end
			end
			return true
		end

		local function pickPad(from)
			for _, strict in ipairs({ true, false }) do
				local best, bestD
				for _, d in ipairs(allPads()) do
					if (padBad[d] or 0) < os.clock() and padFree(d, strict) then
						local dist = (d.Position - from).Magnitude
						if not bestD or dist < bestD then best, bestD = d, dist end
					end
				end
				if best then return best end
			end
			return nil
		end

		-- bệ đang đứng lên (nil nếu không đứng trên bệ nào)
		local function curPad()
			local ch = player.Character
			local r = ch and ch:FindFirstChild("HumanoidRootPart")
			if not r then return nil end
			for _, d in ipairs(allPads()) do
				if math.abs(r.Position.X - d.Position.X) <= d.Size.X / 2
					and math.abs(r.Position.Z - d.Position.Z) <= d.Size.Z / 2
					and math.abs(r.Position.Y - d.Position.Y) <= 8 then
					return d
				end
			end
			return nil
		end

		local function stepOnPad(r, pad)
			r.CFrame = CFrame.new(pad.Position + Vector3.new(0, 3.4, 0))
			pcall(function()
				r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				r.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			end)
			task.wait(0.4)
			if firetouchinterest then
				pcall(function()
					firetouchinterest(r, pad, 0)
					task.wait(0.05)
					firetouchinterest(r, pad, 1)
				end)
			end
		end

		-- in chữ đang hiện trên màn hình để biết bảng sảnh thật sự tên gì
		local lastDump = 0
		local function dumpTexts()
			if os.clock() - lastDump < 30 then return end
			lastDump = os.clock()
			local pg = playerGui()
			if not pg then return end
			print("[VuDong Sảnh] Chưa thấy bảng sảnh. Chữ đang hiện trên màn hình:")
			local n = 0
			for _, g in ipairs(pg:GetChildren()) do
				if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "VuDongScriptUI" then
					for _, o in ipairs(g:GetDescendants()) do
						if isText(o) and norm(o.Text) ~= "" and shown(o) then
							n = n + 1
							if n <= 60 then print("  " .. o:GetFullName() .. " | " .. tostring(o.Text)) end
						end
					end
				end
			end
		end

		----------------------------------------------------------------
		-- BẢNG SẢNH: nút, số nhóm, công tắc
		----------------------------------------------------------------
		-- nút bấm được chứa chữ o: chính nó nếu là nút, không thì nút NHỎ NHẤT bao quanh tâm chữ
		local function clickable(o, c)
			if o:IsA("GuiButton") then return o end
			local pt = midPt(o)
			local best, bestArea
			for _, b in ipairs(c.gui:GetDescendants()) do
				if b:IsA("GuiButton") and shown(b) then
					local p, s = b.AbsolutePosition, b.AbsoluteSize
					if pt.X >= p.X and pt.X <= p.X + s.X and pt.Y >= p.Y and pt.Y <= p.Y + s.Y then
						local a = s.X * s.Y
						if not bestArea or a < bestArea then best, bestArea = b, a end
					end
				end
			end
			return best or o
		end

		-- bấm: ưu tiên kích hoạt sự kiện của nút (getconnections / firesignal), không có thì bấm giả bằng VirtualInputManager
		local function press(b)
			if not b then return false end
			local n = 0
			if b:IsA("GuiButton") then
				if getconnections then
					for _, name in ipairs({ "Activated", "MouseButton1Click" }) do
						local ok, cs = pcall(function() return getconnections(b[name]) end)
						if ok and type(cs) == "table" then
							for _, cn in ipairs(cs) do
								if pcall(function() cn:Fire() end) then n = n + 1 end
							end
						end
					end
				elseif firesignal then
					if pcall(function() firesignal(b.Activated) firesignal(b.MouseButton1Click) end) then n = 1 end
				end
			end
			if n == 0 then
				local VIM = nil
				pcall(function() VIM = game:GetService("VirtualInputManager") end)
				if VIM then
					local pt = midPt(b)
					local sg = b:FindFirstAncestorWhichIsA("ScreenGui")
					local inset = (sg and sg.IgnoreGuiInset) and Vector2.new(0, 0) or GuiService:GetGuiInset()
					local x, y = pt.X + inset.X, pt.Y + inset.Y
					local ok = pcall(function()
						VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
						task.wait(0.06)
						VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
					end)
					if ok then n = 1 end
				end
			end
			return n > 0
		end

		-- số đang hiện ở hàng "Kích thước nhóm"
		local function groupValue(c)
			local gy, tol = midY(c.group), rowTol(c.group)
			for _, o in ipairs(c.gui:GetDescendants()) do
				if isText(o) and string.match(tostring(o.Text), "^%s*%d+%s*$") and shown(o) then
					if math.abs(midY(o) - gy) <= tol then
						return tonumber(string.match(o.Text, "%d+"))
					end
				end
			end
			return nil
		end

		-- nút - hoặc + cùng hàng với "Kích thước nhóm"
		local function rowSign(c, list)
			local gy, tol = midY(c.group), rowTol(c.group)
			for _, o in ipairs(c.gui:GetDescendants()) do
				if isText(o) and shown(o) and math.abs(midY(o) - gy) <= tol and matches(o.Text, list, true) then
					return clickable(o, c)
				end
			end
			return nil
		end

		-- công tắc "Chỉ bạn bè": ưu tiên đọc thuộc tính FriendsOnly của bệ đang đứng,
		-- không có thì đoán theo màu (đỏ = TẮT, xanh = BẬT); không chắc thì trả nil (không bấm bừa)
		local function friendsState(c)
			local lab = findText(c.gui, WORDS.friends, false)
			if not lab then return nil, nil end
			local gy, tol = midY(lab), rowTol(lab)
			local sw
			for _, b in ipairs(c.gui:GetDescendants()) do
				if b:IsA("GuiButton") and shown(b) and math.abs(midY(b) - gy) <= tol then
					if not sw or b.AbsolutePosition.X > sw.AbsolutePosition.X then sw = b end
				end
			end
			if not sw then return nil, nil end
			local pad = curPad()
			local attr = pad and pad:GetAttribute("FriendsOnly")
			if type(attr) == "boolean" then return attr, sw end
			local list = { sw }
			for _, d in ipairs(sw:GetDescendants()) do
				if d:IsA("GuiObject") then list[#list + 1] = d end
			end
			for _, d in ipairs(list) do
				if d.BackgroundTransparency < 0.9 then
					local col = d.BackgroundColor3
					if col.R > col.G + 0.2 and col.R > col.B + 0.2 then return false, sw end
					if col.G > col.R + 0.15 and col.G >= col.B then return true, sw end
				end
			end
			return nil, sw
		end

		local busy, lastTry, lastStart, lastPad = false, 0, 0, 0

		local function enterLobby()
			if busy then return end
			busy = true
			lastTry = os.clock()
			local ok, err = pcall(function()
				local c = findLobby(true)
				if not c then return end
				-- 1) chế độ chơi
				local words = (LOBBY.MODE == "ranked") and WORDS.ranked or WORDS.normal
				local m = findText(c.gui, words, false)
				if m then
					press(clickable(m, c))
					log("Chọn chế độ: " .. norm(m.Text))
					task.wait(0.5)
				else
					log("Không thấy nút chế độ - bỏ qua")
				end
				-- 2) kích thước nhóm (bấm - hoặc + tới khi đúng số)
				for _ = 1, 8 do
					local v = groupValue(c)
					if not v or v == LOBBY.GROUP then break end
					local b = rowSign(c, v > LOBBY.GROUP and WORDS.minus or WORDS.plus)
					if not b then break end
					press(b)
					task.wait(0.4)
				end
				-- 3) Chỉ bạn bè (chỉ bấm khi chắc chắn đang sai trạng thái)
				for _ = 1, 2 do
					local st, sw = friendsState(c)
					if st == nil or st == LOBBY.FRIENDS_ONLY then break end
					press(sw)
					task.wait(0.5)
				end
				-- 4) Bắt đầu
				local s = findText(c.gui, WORDS.start, true)
				if s then
					if press(clickable(s, c)) then
						lastStart = os.clock()
						log("Đã bấm Bắt đầu (nhóm " .. tostring(groupValue(c) or "?") .. ")")
					else
						log("Bấm Bắt đầu không được")
					end
				else
					log("Không thấy nút Bắt đầu")
				end
			end)
			if not ok then print("[VuDong Sảnh] Lỗi: " .. tostring(err)) end
			busy = false
		end

		-- bước lên bệ hàng chờ trống để mở bảng sảnh
		local function goToPad()
			if busy then return end
			busy = true
			lastPad = os.clock()
			local ok, err = pcall(function()
				local ch = player.Character
				local r = ch and ch:FindFirstChild("HumanoidRootPart")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if not r or not hum or hum.Health <= 0 then return end
				local pad = pickPad(r.Position)
				if not pad then
					log("Chưa thấy bệ hàng chờ trống - đợi")
					return
				end
				log(string.format("Bước lên bệ hàng chờ (%.0f, %.0f)", pad.Position.X, pad.Position.Z))
				stepOnPad(r, pad)
				for _ = 1, 12 do
					if findLobby(true) then return end
					task.wait(0.5)
				end
				padBad[pad] = os.clock() + 20 -- bệ này không mở được bảng: lần sau thử bệ khác
				dumpTexts()
			end)
			if not ok then print("[VuDong Sảnh] Lỗi: " .. tostring(err)) end
			busy = false
		end

		-- tìm chữ trong MỌI giao diện của game (trừ menu Vu Dong); trả về (chữ, ScreenGui)
		local function findAny(list, exact)
			local pg = playerGui()
			if not pg then return nil end
			for _, g in ipairs(pg:GetChildren()) do
				if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "VuDongScriptUI" then
					local o = findText(g, list, exact)
					if o then return o, g end
				end
			end
			return nil
		end

		-- SAU KHI CHẾT (ở trong trận): bấm "Quay về Phòng Chờ" rồi chọn "Lưu trang bị" / "Mất trang bị".
		-- Không bao giờ bấm "Hồi sinh".
		local deadSince, lastDeath = nil, 0
		local function deathStep()
			local ch = player.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				deadSince = nil
				return
			end
			deadSince = deadSince or os.clock()
			if os.clock() - lastDeath < 2.5 then return end
			-- 1) hộp xác nhận "Quay về Phòng Chờ?"
			local o, g = findAny(LOBBY.KEEP_GEAR and WORDS.keep or WORDS.lose, false)
			if o then
				if press(clickable(o, { gui = g })) then
					lastDeath = os.clock() + 8 -- chờ game chuyển về sảnh
					log("Chọn: " .. norm(o.Text))
				end
				return
			end
			-- 2) màn hình chết: nút "Quay về Phòng Chờ" (khớp nguyên chữ, không dính tiêu đề có dấu ?)
			o, g = findAny(WORDS.back, true)
			if o then
				if press(clickable(o, { gui = g })) then
					lastDeath = os.clock()
					log("Màn hình chết: bấm Quay về Phòng Chờ")
				end
				return
			end
			if os.clock() - deadSince > 8 then dumpTexts() end
		end

		-- mỗi nhịp khi đang ở sảnh
		local function lobbyStep()
			if busy then return end
			local now = os.clock()
			if findLobby() then
				if now - lastTry > LOBBY.COOLDOWN then enterLobby() end
				return
			end
			if now - lastStart < LOBBY.START_WAIT then return end
			if now - lastPad < LOBBY.PAD_RETRY then return end
			if now - charAt < 2 then return end
			goToPad()
		end

		-- tự CHẾT để về sảnh (gọi từ vòng lặp Core khi hết rương)
		Callbacks["__VeSanh"] = function()
			if inLobby() then return end
			local ch = player.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then return end
			if State["God Mode"] or State["Full Health"] then
				print("[VuDong Sảnh] God Mode / Full Health đang BẬT - có thể không chết được, hãy tắt")
			end
			log("Hết rương - tự chết để về sảnh")
			pcall(function() hum.Health = 0 end)
			task.wait(0.4)
			if hum.Health > 0 and ch.Parent then pcall(function() ch:BreakJoints() end) end
			task.wait(0.4)
			if hum.Health > 0 and ch.Parent then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Dead) end) end
		end

		-- vòng canh sảnh
		local paused = false
		task.spawn(function()
			log("Tự Vào Lại Sảnh đã nạp (PlaceId " .. tostring(game.PlaceId) .. ", ở sảnh: " .. tostring(inLobby()) .. ")")
			while true do
				task.wait(0.6)
				local farmOn = State["Auto Open Chests"] ~= false and Callbacks["Tự Động Mở Rương"] ~= nil
				if State["Auto Rejoin Lobby"] ~= false then
					local okL, lobby = pcall(inLobby)
					if okL and lobby then
						if farmOn then
							if not paused then log("Đang ở sảnh - tạm dừng tự mở rương") end
							paused = true
							Callbacks["Tự Động Mở Rương"](false)
						end
						local okS, errS = pcall(lobbyStep)
						if not okS then print("[VuDong Sảnh] Lỗi: " .. tostring(errS)) end
					elseif okL then
						if paused then
							paused = false
							if farmOn then
								log("Đã vào trận - bật lại tự mở rương")
								Callbacks["Tự Động Mở Rương"](true)
							end
						end
						local okD, errD = pcall(deathStep)
						if not okD then print("[VuDong Sảnh] Lỗi: " .. tostring(errD)) end
					end
				elseif paused then
					paused = false
					if farmOn then Callbacks["Tự Động Mở Rương"](true) end
				end
			end
		end)
	end)()
end

-- Tab: Cài Đặt
local setCard = card(newPage("Cài Đặt"), 1, "🎚️", "Cài Đặt", "Tùy chỉnh giao diện & chức năng", Color3.fromRGB(234, 179, 8))
rainbowCard(setCard)
toggle(setCard, 1, "✨", "Hiệu Ứng Đẹp", true, "Cài Đặt")
toggle(setCard, 2, "🔊", "Âm Thanh", true, "Cài Đặt")
toggle(setCard, 3, "🔔", "Hiển Thị Thông Báo", true, "Cài Đặt")
toggle(setCard, 4, "⚡", "Tăng FPS 120", false, "Cài Đặt")

-- Công tắc BẬT / TẮT "Tự Bật Lại Menu (Delta X)": ghi cờ on/off ra file VuDong_AutoBatLai.txt (thư mục workspace).
-- File nạp trong autoexec (do script tự cài) đọc cờ này khi vào game: TẮT thì không nạp menu.
do
	local FLAG_FILE = "VuDong_AutoBatLai.txt"
	local AUTO_NAME = "Tự Bật Lại Menu (Delta X)"
	local startOn = true -- chưa có file cờ = mặc định BẬT
	pcall(function()
		if isfile and readfile and isfile(FLAG_FILE) then
			local txt = readfile(FLAG_FILE)
			if type(txt) == "string" and string.find(string.lower(txt), "off", 1, true) then startOn = false end
		end
	end)
	toggle(setCard, 8, "🔁", AUTO_NAME, startOn, "Cài Đặt")
	Callbacks[AUTO_NAME] = function(on)
		if not writefile then
			setStatus("Executor không hỗ trợ writefile - không lưu được công tắc")
			return
		end
		local ok = pcall(writefile, FLAG_FILE, on and "on" or "off")
		if ok then
			setStatus(on and "Đã BẬT tự bật lại menu khi vào game" or "Đã TẮT tự bật lại menu khi vào game")
		else
			setStatus("Không ghi được file công tắc")
		end
	end
end
dropdown(setCard, 5, "🎨", "Giao Diện Màu", THEME_NAMES, "Xanh Dương", function(name)
	applyTheme(name)
	setStatus("Đổi giao diện: " .. name)
end)

-- Thẻ Chuẩn Đoán (trang Cài Đặt): công cụ giúp viết & gỡ lỗi script
local Stats = game:GetService("Stats")
local LogService = game:GetService("LogService")
local diagMouse = player:GetMouse()

local diagCard = card(setCard.Parent, 2, "🩺", "Chuẩn Đoán", "Công cụ hỗ trợ viết & gỡ lỗi script", Color3.fromRGB(34, 211, 238))
rainbowCard(diagCard)

local diagOn, logOn = false, false
local diagConn, logConn = nil, nil
local diagFps, diagAcc, diagFrames = 0, 0, 0
local LOG_MAX, LOG_SHOW = 80, 14 -- giữ tối đa 80 dòng log, hiện 14 dòng cuối
local logLines = {}
local execRows = nil -- danh sách hàm executor (tính một lần rồi nhớ)
local lastTarget = nil -- vật 3D vừa bấm / chạm gần nhất (không tính bấm trúng menu)

local function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- khung chữ nhiều dòng (tự giãn chiều cao)
local function textPanel(parent, order)
	local f = new("Frame", {
		BackgroundColor3 = Color3.fromRGB(12, 24, 56), BackgroundTransparency = 0.7, LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, parent)
	corner(f, 22)
	stroke(f, ROWLINE, 2, 0.5)
	pad(f, 24, 28, 24, 28)
	return new("TextLabel", {
		BackgroundTransparency = 1, RichText = true, TextWrapped = true, Font = F_MED, TextColor3 = TEXT,
		TextSize = ts(17), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = "",
	}, f)
end

-- hàng có nút bấm bên phải
local function actionRow(parent, order, icon, text, btnText, fn)
	local r = row(parent, order, icon, text, 440)
	local b = new("TextButton", {
		Text = btnText, TextSize = ts(22), Font = F_BOLD, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -32, 0.5, 0), Size = UDim2.fromOffset(380, 96),
	}, r)
	corner(b, 48)
	themed(function() b.BackgroundColor3 = theme.accent end)
	b.Activated:Connect(fn)
	return b
end

----------------------------------------------------------------
-- Tab: Bản Script Để Quét  →  "Bản Tiếng Việt" và "Bản V2 250 chức năng" → bấm "Khởi Chạy" sẽ chạy lệnh loadstring tương ứng
-- ĐỒNG BỘ ẨN / HIỆN: menu (ScreenGui) mới do bản dùng kèm tạo ra sẽ tự ẩn / hiện CÙNG menu Vu Dong
-- (bấm tab ẨN/HIỆN, phím RightShift, nút – hoặc ✕ đều áp dụng cho cả hai).
-- TAB 🧩 ẨN / HIỆN RIÊNG: sau khi bản dùng kèm lên menu, hiện thêm 1 tab vuông 🧩 (ngay dưới tab 👑,
-- kéo thả được) để ẩn / hiện RIÊNG menu của bản dùng kèm, giống tab của menu Vu Dong.
----------------------------------------------------------------
do
	local WATCH_SECS = 25 -- sau khi bấm Khởi Chạy, trong khoảng này ScreenGui nào mới xuất hiện sẽ được ghép vào đồng bộ
	local EXTRA_GUI_NAMES = {} -- muốn ép đồng bộ thêm menu nào thì ghi tên ScreenGui đó vào đây, vd { "TenMenu" }

	local linked, linkedNames = {}, {} -- ScreenGui đã ghép đồng bộ / tên của chúng (hồi sinh tạo lại vẫn ghép được)
	for _, n in ipairs(EXTRA_GUI_NAMES) do linkedNames[n] = true end
	local before, watchUntil, newCount = nil, 0, 0
	local compOn = true -- còn menu kèm nào đang hiện (true) hay tất cả đang ẩn (false); tự cập nhật trong refreshComp

	-- TAB ẨN / HIỆN RIÊNG TỪNG MENU: mỗi bản dùng kèm (Bản Tiếng Việt / V2 / V1...) có 1 tab vuông riêng,
	-- hiện icon của bản đó + chữ ẨN / HIỆN, kéo thả được. Tab 🧩 vẫn ẩn / hiện TẤT CẢ menu kèm cùng lúc.
	-- Gom vào 1 bảng MT để không tốn thêm biến local (Luau giới hạn 200 biến local mỗi khối).
	local MT = {
		list = {},    -- danh sách mục: { icon, title, guis = { [ScreenGui] = true }, btn, text, want }
		byTitle = {}, -- tên bản -> mục (hồi sinh tạo lại menu vẫn dùng lại đúng tab cũ, giữ nguyên vị trí)
		info = {},    -- tên ScreenGui -> { icon, title } (nhớ menu này thuộc bản nào)
		n = 0,        -- số tab đã tạo, dùng để xếp tab mới nằm dưới tab trước
		dirty = false, -- true = có menu mới / cần quét lại ngay (trang "Quét Kèm" đọc cờ này)
		curIcon = nil, curTitle = nil, -- bản vừa bấm Khởi Chạy (menu mới xuất hiện sau đó sẽ thuộc bản này)
		onLaunch = nil,     -- móc nối: addLauncher gọi khi bấm Khởi Chạy (gắn ở khối Quét Kèm bên dưới = tự quét)
		onLaunchFail = nil, -- móc nối: addLauncher gọi khi tải / chạy bản kèm bị lỗi (dừng đợt tự quét)
	}

	-- tab vuông ẩn / hiện riêng cho menu kèm (chỉ hiện khi đã có menu kèm được ghép)
	local compTab = new("TextButton", {
		Name = "CompanionToggleTab", Text = "", AutoButtonColor = false, ZIndex = 50, Visible = false,
		Position = UDim2.new(0, 12 + TAB + 10, 0.5, -TAB / 2), Size = UDim2.fromOffset(TAB, TAB), -- nằm cạnh tab 👑
		BackgroundColor3 = TAB_BG,
	}, gui)
	corner(compTab, 12)
	local compStroke = new("UIStroke", {
		Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, compTab)
	local compGrad = new("UIGradient", { Color = RAINBOW }, compStroke)
	TweenService:Create(compGrad, SPIN, { Rotation = 360 }):Play()
	TweenService:Create(compStroke, PULSE, { Transparency = 0 }):Play()
	label(compTab, { Text = "🧩", TextSize = 26, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 51, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 30) }, true)
	local compText = label(compTab, { Text = "ẨN", TextSize = 13, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 51, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 14) }, true)

	local function paintComp()
		compText.Text = compOn and "ẨN" or "HIỆN"
		compText.TextColor3 = theme.accent2
		compTab.BackgroundColor3 = compOn and theme.accent:Lerp(TAB_BG, 0.7) or TAB_BG
	end
	themed(paintComp)

	local function refreshComp() -- còn menu kèm nào sống thì hiện tab, hết thì ẩn tab; vẽ lại cả tab riêng từng menu
		local any, anyOn = false, false
		for g in pairs(linked) do
			if g.Parent then
				any = true
				if g.Enabled then anyOn = true end
			else
				linked[g] = nil
			end
		end
		compOn = anyOn -- còn menu nào đang hiện thì bấm tab 🧩 sẽ ẩn hết; ẩn hết rồi thì bấm sẽ hiện hết
		-- chỉ có 1 bản dùng kèm thì tab riêng của bản đó đã đủ → ẨN tab 🧩 (tránh hiện 2 nút ẩn / hiện trùng nhau);
		-- từ 2 bản trở lên mới hiện tab 🧩 để ẩn / hiện tất cả
		local aliveEntries = 0
		for _, e in ipairs(MT.list) do
			for g in pairs(e.guis) do
				if g.Parent then
					aliveEntries = aliveEntries + 1
					break
				end
			end
		end
		compTab.Visible = any and aliveEntries >= 2
		paintComp()
		for _, e in ipairs(MT.list) do MT.paint(e) end
	end

	local function applyComp(v) -- ẩn / hiện tất cả menu kèm
		for g in pairs(linked) do
			if g.Parent then pcall(function() g.Enabled = v end) end
		end
		for _, e in ipairs(MT.list) do e.want = v end
		refreshComp()
	end

	-- đang có menu nào của mục (1 bản dùng kèm) hiện không
	function MT.isOn(e)
		for g in pairs(e.guis) do
			if g.Parent and g.Enabled then return true end
		end
		return false
	end

	-- vẽ lại tab riêng: còn menu sống thì hiện tab, đổi chữ ẨN / HIỆN và màu theo trạng thái thật của menu
	function MT.paint(e)
		if not e.btn then return end
		local alive = false
		for g in pairs(e.guis) do
			if g.Parent then alive = true else e.guis[g] = nil end
		end
		e.btn.Visible = alive
		if not alive then return end
		local on = MT.isOn(e)
		e.text.Text = on and "ẨN" or "HIỆN"
		e.text.TextColor3 = theme.accent2
		e.btn.BackgroundColor3 = on and theme.accent:Lerp(TAB_BG, 0.7) or TAB_BG
	end

	-- ẩn / hiện RIÊNG các menu của 1 bản dùng kèm
	function MT.set(e, v)
		e.want = v
		for g in pairs(e.guis) do
			if g.Parent then pcall(function() g.Enabled = v end) end
		end
		refreshComp()
	end

	-- giữ tab trong màn hình
	function MT.clamp(btn, p)
		local v = gui.AbsoluteSize
		btn.Position = UDim2.fromOffset(
			math.clamp(p.X, 0, math.max(0, v.X - TAB)),
			math.clamp(p.Y, 0, math.max(0, v.Y - TAB))
		)
	end

	-- tạo tab vuông cho 1 mục: kéo thả được (di chuyển > 6px thì tính là kéo, không tính là bấm)
	function MT.make(e)
		MT.n = MT.n + 1
		local btn = new("TextButton", {
			Name = "MenuToggleTab", Text = "", AutoButtonColor = false, ZIndex = 50, Visible = false,
			Position = UDim2.new(0, 12, 0.5, TAB / 2 + 12 + (MT.n - 1) * (TAB + 10)), -- nằm dưới tab 👑, mỗi tab cách nhau 10px
			Size = UDim2.fromOffset(TAB, TAB), BackgroundColor3 = TAB_BG,
		}, gui)
		corner(btn, 12)
		local st = new("UIStroke", {
			Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, btn)
		local gr = new("UIGradient", { Color = RAINBOW }, st)
		TweenService:Create(gr, SPIN, { Rotation = 360 }):Play()
		TweenService:Create(st, PULSE, { Transparency = 0 }):Play()
		label(btn, { Text = e.icon, TextSize = 26, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 51, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 30) }, true)
		e.text = label(btn, { Text = "ẨN", TextSize = 13, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 51, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 14) }, true)
		e.btn = btn
		themed(function() MT.paint(e) end)

		local drag, moved, inStart, posStart = false, false, nil, nil
		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				drag, moved = true, false
				inStart, posStart = input.Position, btn.AbsolutePosition
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then drag = false end
				end)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = input.Position - inStart
				if d.Magnitude > 6 then moved = true end
				if moved then MT.clamp(btn, posStart + Vector2.new(d.X, d.Y)) end
			end
		end)
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			MT.clamp(btn, btn.AbsolutePosition)
		end)
		btn.Activated:Connect(function()
			if moved then
				moved = false
				return
			end
			local on = MT.isOn(e)
			MT.set(e, not on)
			setStatus((on and "Đã ẩn " or "Đã hiện ") .. e.title)
		end)
	end

	-- gắn 1 ScreenGui mới vào đúng mục của bản dùng kèm (tạo tab riêng nếu chưa có)
	function MT.bind(g)
		local info = MT.info[g.Name]
		if not info then
			info = { icon = MT.curIcon or "📋", title = MT.curTitle or g.Name }
			MT.info[g.Name] = info
		end
		local e = MT.byTitle[info.title]
		if not e then
			e = { icon = info.icon, title = info.title, guis = {} }
			MT.byTitle[info.title] = e
			table.insert(MT.list, e)
			MT.make(e)
		end
		e.guis[g] = true
		MT.dirty = true
		return e
	end

	-- giữ tab trong màn hình + kéo thả (di chuyển > 6px thì tính là kéo, không tính là bấm)
	local function clampComp(p)
		local v = gui.AbsoluteSize
		compTab.Position = UDim2.fromOffset(
			math.clamp(p.X, 0, math.max(0, v.X - TAB)),
			math.clamp(p.Y, 0, math.max(0, v.Y - TAB))
		)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		clampComp(compTab.AbsolutePosition)
	end)
	local cDrag, cMoved, cInputStart, cPosStart = false, false, nil, nil
	compTab.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			cDrag, cMoved = true, false
			cInputStart, cPosStart = input.Position, compTab.AbsolutePosition
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then cDrag = false end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if cDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - cInputStart
			if d.Magnitude > 6 then cMoved = true end
			if cMoved then
				clampComp(cPosStart + Vector2.new(d.X, d.Y))
			end
		end
	end)
	compTab.Activated:Connect(function()
		if cMoved then
			cMoved = false
			return
		end
		applyComp(not compOn)
	end)

	local function guiRoots() -- nơi các script hay đặt menu: PlayerGui, CoreGui, gethui()
		local roots = {}
		local pg = player:FindFirstChildOfClass("PlayerGui")
		if pg then table.insert(roots, pg) end
		pcall(function() table.insert(roots, game:GetService("CoreGui")) end)
		if gethui then pcall(function() table.insert(roots, gethui()) end) end
		return roots
	end

	local function linkGui(g)
		if g == gui or g.Name == gui.Name or linked[g] then return end
		linked[g] = true
		linkedNames[g.Name] = true
		newCount = newCount + 1
		g.AncestryChanged:Connect(function()
			if not g.Parent then refreshComp() end
		end)
		g:GetPropertyChangedSignal("Enabled"):Connect(refreshComp) -- menu tự ẩn / hiện thì tab đổi chữ theo
		local e = MT.bind(g)
		-- khớp trạng thái hiện tại của menu Vu Dong; menu từng bị ẩn riêng thì hồi sinh vẫn giữ ẩn
		pcall(function() g.Enabled = main.Visible and e.want ~= false end)
		refreshComp()
	end

	-- menu Vu Dong ẩn / hiện thì các menu đã ghép ẩn / hiện theo
	main:GetPropertyChangedSignal("Visible"):Connect(function()
		applyComp(main.Visible)
	end)

	for _, root in ipairs(guiRoots()) do
		root.ChildAdded:Connect(function(c)
			if not c:IsA("ScreenGui") then return end
			if linkedNames[c.Name] or (before and not before[c] and os.clock() < watchUntil) then
				linkGui(c)
			end
		end)
	end

	local viCard = card(newPage("Bản Script Để Quét"), 1, "🧩", "Bản Script Để Quét", "Chạy bản script dùng kèm với menu này", Color3.fromRGB(168, 85, 247))
	rainbowCard(viCard)

	-- thêm 1 hàng "Khởi Chạy" cho 1 bản dùng kèm; mỗi hàng có cờ busy riêng nên bấm bản này không chặn bản kia
	-- muốn thêm bản mới: gọi addLauncher(thứ tự, icon, "Tên hiển thị", "link loadstring", true nếu link gốc có HttpGet(url, true))
	local function addLauncher(order, icon, name, url, noCache)
		local busy = false
		actionRow(viCard, order, icon, name, "Khởi Chạy", function()
			if busy then
				setStatus("Đang tải " .. name .. ", đợi chút...")
				return
			end
			busy = true
			setStatus("Đang tải " .. name .. "...")

			-- chụp danh sách ScreenGui hiện có để nhận ra menu mới của bản dùng kèm
			before = {}
			for _, root in ipairs(guiRoots()) do
				for _, c in ipairs(root:GetChildren()) do before[c] = true end
			end
			watchUntil = os.clock() + WATCH_SECS
			newCount = 0
			MT.curIcon, MT.curTitle = icon, name -- menu mới xuất hiện sau đây sẽ có tab ẩn / hiện riêng mang icon này
			local scanId = MT.onLaunch and MT.onLaunch(name) -- TỰ QUÉT: bắt đầu quét nền ngay, không cần mở tab Quét Kèm

			task.spawn(function() -- chạy ở luồng riêng để tải file không làm đơ menu
				local ok, err = pcall(function()
					local src
					if noCache then
						src = game:HttpGet(url, true) -- giống lệnh gốc: game:HttpGet(url, true)
					else
						src = game:HttpGet(url)
					end
					loadstring(src)()
				end)
				busy = false
				if ok then
					setStatus("Đã khởi chạy " .. name)
				else
					if MT.onLaunchFail then MT.onLaunchFail(scanId) end -- chạy lỗi thì khỏi quét tiếp
					setStatus("Lỗi chạy " .. name .. ": " .. tostring(err))
				end
				task.wait(WATCH_SECS)
				-- quét lần cuối: ScreenGui nào mới mà chưa ghép thì ghép nốt
				if ok then
					for _, root in ipairs(guiRoots()) do
						for _, c in ipairs(root:GetChildren()) do
							if c:IsA("ScreenGui") and not before[c] then linkGui(c) end
						end
					end
					if newCount > 0 then
						setStatus("Đã ghép " .. newCount .. " menu của " .. name .. " - dùng tab vuông bên trái để ẩn / hiện")
					end
				end
			end)
		end)
	end

	-- (đã xóa hết các bản dùng kèm: Bản Tiếng Việt, Bản V2, Bản V1, FN Day Farm - muốn thêm lại thì gọi addLauncher(...) ở đây)

	----------------------------------------------------------------
	-- TRANG "Quét Kèm": quét nút bấm trong các menu kèm → liệt kê vào menu này → BẤM HỘ nút gốc
	-- Cách hoạt động: tìm mọi nút (TextButton / ImageButton) trong ScreenGui của menu kèm, ghi nhận mỗi nút thành 1 mục
	-- (nhóm theo từng bản). Bấm vào ô của mục thì bắn các sự kiện bấm của nút gốc bằng getconnections / firesignal.
	-- GIỚI HẠN: chỉ bấm hộ được - phần xử lý thật vẫn nằm trong script kia (menu kèm đóng thì nút đại diện hết tác dụng);
	-- dropdown thì chưa chép được; THANH TRƯỢT / Ô SỐ thì có nút − / + (xem khối "THANH TRƯỢT / Ô SỐ" bên dưới); nút "tự xử lý chuột" (kiểu Vape) cần bấm "Quét Sâu".
	-- Chấm tròn đầu mỗi ô là màu hiện tại của nút gốc → nhìn màu đổi để biết công tắc bật hay tắt.
	-- Gom hết vào bảng SC để chỉ tốn 1 biến local.
	----------------------------------------------------------------
	local SC = {
		byInst = {},  -- [nút gốc] = mục { inst, kind = "btn" | "mouse", e, name, key, txt, grp, order } (chỉ là dữ liệu, không tạo giao diện riêng)
		deep = {},    -- [ô] = { e } : ô tìm thấy bằng Quét Sâu
		groups = {},  -- [tên bản] = { idx, n, icon, title, names, chip }   (chip = nút tab của bản đó)
		gn = 0, seq = 0, total = 0, MAX = 600, -- đếm nhóm / thứ tự mục / tổng số mục / giới hạn số mục
		filter = "", auto = true, scanning = false, deepBusy = false, last = nil,
		tab = nil,    -- tab đang xem: nil = Tất Cả, hoặc tên bản dùng kèm
		pg = 1,       -- trang đang xem
		PAGE = 12,    -- số chức năng mỗi trang (12 = 6 hàng × 2 cột, vừa khung không phải cuộn). Tăng lên nếu thích cuộn hơn bấm qua trang
		COLS = 2,     -- số cột của lưới
		CELL_H = 112, -- chiều cao mỗi ô
		cells = {},   -- các ô giao diện dùng lại cho mọi trang: { btn, dot, lbl, it }
		RANGE = true,    -- quét THANH TRƯỢT / Ô SỐ của menu kèm để có nút − / + (công tắc ở tab Quét Kèm)
		STEP_PCT = 5,    -- bước thanh trượt: % chiều dài thanh mỗi lần bấm − / + (không nhích thì tự nhân 2, 3, 4 lần)
		NSTEP = 1,       -- bước ô số: hệ số nhân với chữ số cuối của giá trị (18 → 1, 0.5 → 0.1, 0.25 → 0.01)
		REAL = true,     -- cho phép kéo bằng chuột ảo (VirtualInputManager) khi tín hiệu giả không ăn
		OFS = Vector2.new(0, 0), -- chuột ảo bấm lệch chỗ thì chỉnh số này (pixel)
		rej = setmetatable({}, { __mode = "k" }), -- phần tử đã xét mà không phải thanh trượt → khỏi xét lại trong 20 giây
		vb = setmetatable({}, { __mode = "k" }),  -- ô nhập giá trị đã thuộc về 1 thanh trượt → không tính là ô số riêng
	}

	SC.page = newPage("Quét Kèm") -- trang điều khiển: quét lại / quét sâu / thông tin
	SC.page2 = newPage("Các Chức Năng Quét") -- trang kết quả: MỌI chức năng quét được nằm ở tab này
	SC.top = card(SC.page, 1, "🔎", "Quét Kèm", "Quét nút + thanh trượt / ô số trong menu kèm; kết quả ở tab Các Chức Năng Quét", Color3.fromRGB(56, 189, 248))
	rainbowCard(SC.top)
	SC.info = textPanel(SC.top, 1)
	-- khung kết quả gọn: không dùng card() (bỏ phần đầu cao 180px) để dành chỗ cho tab + danh sách
	-- thứ tự trong khung: 1 ô tìm | 2 hàng tab | 3 dòng thông tin | 4 hướng dẫn (khi trống) | 5 lưới chức năng | 6 nút qua trang
	SC.res = new("Frame", {
		BackgroundColor3 = PANEL, BackgroundTransparency = 0.7, LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, SC.page2)
	corner(SC.res, 32)
	pad(SC.res, 24, 24, 24, 24)
	list(SC.res, 16)
	rainbowCard(SC.res)
	SC.empty = textPanel(SC.res, 4) -- hướng dẫn, chỉ hiện khi chưa quét được chức năng nào
	SC.empty.Text = "Chưa có chức năng nào được quét.\n1) Tab Bản Script Để Quét → Khởi Chạy một bản (menu tự quét nền, mất khoảng 10-20 giây).\n2) Quay lại đây, danh sách tự hiện (hoặc bấm Quét ở tab Quét Kèm)."

	function SC.clean(s) -- bỏ thẻ RichText, gộp khoảng trắng
		local t = string.gsub(tostring(s or ""), "<[^>]*>", "")
		t = string.gsub(t, "%s+", " ")
		return (string.match(t, "^%s*(.-)%s*$"))
	end

	-- chữ của nút: chữ của chính nó → chữ nằm bên trong → chữ nằm cạnh (cùng khung cha, trừ khi noSib)
	function SC.textOf(inst, desc, noSib)
		local t = ""
		if inst:IsA("TextButton") or inst:IsA("TextLabel") then t = SC.clean(SC.rd(inst)) end
		if t == "" then
			for _, c in ipairs(desc or inst:GetDescendants()) do
				if c:IsA("TextLabel") or c:IsA("TextButton") then
					local s = SC.clean(SC.rd(c))
					if s ~= "" then t = s; break end
				end
			end
		end
		if t == "" and not noSib and inst.Parent then
			for _, c in ipairs(inst.Parent:GetChildren()) do
				if c ~= inst and c:IsA("TextLabel") then
					local s = SC.clean(SC.rd(c))
					if s ~= "" then t = s; break end
				end
			end
		end
		return string.sub(t, 1, 60)
	end

	function SC.match(name)
		if SC.filter == "" then return true end
		if string.find(SC.lower(name), SC.filter, 1, true) then return true end
		-- đang bật dịch thì gõ tiếng Việt cũng tìm ra tên tiếng Anh
		return SC.VI and string.find(SC.lower(SC.vi(name, true)), SC.filter, 1, true) ~= nil or false
	end

	----------------------------------------------------------------
	-- DỊCH TÊN CHỨC NĂNG TIẾNG ANH → TIẾNG VIỆT (tab Các Chức Năng Quét)
	-- • Tên nào đã là tiếng Việt (có dấu) thì giữ nguyên, chỉ dịch tên tiếng Anh.
	-- • Lớp 1 (luôn chạy, không cần mạng): từ điển có sẵn SC.D, tách tên dính liền (AutoFarm → Auto Farm) rồi dịch từng cụm.
	-- • Lớp 2 (tùy chọn, công tắc "Dịch Online (Từ Lạ)"): tên còn từ lạ thì hỏi Google Translate bằng hàm request của executor,
	--   dịch xong tự cập nhật ô; lỗi / không có request thì tự bỏ qua, vẫn dùng từ điển.
	-- • Chỉ đổi chữ HIỆN TRÊN Ô; nút gốc vẫn bấm hộ bình thường. Ô tìm gõ tiếng Anh hay tiếng Việt đều tìm ra.
	-- • Thêm từ mới: sửa bảng SC.D (khóa viết thường, giá trị viết Hoa Đầu Mỗi Từ); cụm dài thì khóa có dấu cách, vd ["kill aura"].
	----------------------------------------------------------------
	SC.VI, SC.ONLINE = true, true -- 2 công tắc ở tab Quét Kèm (mặc định BẬT)
	SC.viCache, SC.lowCache, SC.unk = {}, {}, {} -- tên gốc → bản dịch / chữ thường / tên còn từ lạ
	SC.netQ, SC.netSeen, SC.netFail, SC.netBusy, SC.netDead = {}, {}, 0, false, false

	SC.D = {
		-- cụm hay gặp (đúng thứ tự tiếng Việt)
		["kill aura"] = "Đánh Xung Quanh", killaura = "Đánh Xung Quanh", autofarm = "Tự Động Cày",
		["god mode"] = "Bất Tử", godmode = "Bất Tử", ["speed hack"] = "Tăng Tốc", ["walk speed"] = "Tốc Độ Chạy",
		walkspeed = "Tốc Độ Chạy", ["jump power"] = "Sức Nhảy", jumppower = "Sức Nhảy", jumpheight = "Độ Cao Nhảy",
		["jump height"] = "Độ Cao Nhảy", ["fly speed"] = "Tốc Độ Bay", ["infinite jump"] = "Nhảy Vô Hạn",
		["infinite money"] = "Tiền Vô Hạn", ["infinite ammo"] = "Đạn Vô Hạn", ["infinite stamina"] = "Thể Lực Vô Hạn",
		["infinite yield"] = "Infinite Yield", ["full health"] = "Đầy Máu", ["no clip"] = "Đi Xuyên Tường",
		["no fall damage"] = "Không Sát Thương Rơi", ["fall damage"] = "Sát Thương Rơi", ["server hop"] = "Đổi Server",
		["anti afk"] = "Chống AFK", ["anti kick"] = "Chống Kick", ["anti void"] = "Chống Rơi Vực",
		["anti ban"] = "Chống Ban", ["team check"] = "Kiểm Tra Đội", ["wall check"] = "Kiểm Tra Tường",
		["silent aim"] = "Ngắm Ngầm", ["trigger bot"] = "Tự Động Bắn", ["third person"] = "Góc Nhìn Thứ Ba",
		["first person"] = "Góc Nhìn Thứ Nhất", ["bed nuker"] = "Phá Giường", ["fast break"] = "Phá Nhanh",
		["chest stealer"] = "Lấy Đồ Rương", ["auto armor"] = "Tự Động Mặc Giáp", ["texture pack"] = "Gói Texture",
		["turn on"] = "Bật", ["turn off"] = "Tắt", ["unlock all"] = "Mở Khóa Tất Cả", ["select all"] = "Chọn Tất Cả",
		["sell all"] = "Bán Tất Cả", ["buy all"] = "Mua Tất Cả", ["collect all"] = "Thu Thập Tất Cả",
		["get all"] = "Lấy Tất Cả", ["claim all"] = "Nhận Tất Cả", ["open all"] = "Mở Tất Cả",
		["go to"] = "Đi Đến", ["come back"] = "Quay Lại", ["walk on water"] = "Đi Trên Nước",
		-- hành động
		auto = "Tự Động", automatic = "Tự Động", automatically = "Tự Động", farm = "Cày", farming = "Cày",
		collect = "Thu Thập", collecting = "Thu Thập", click = "Bấm", clicker = "Bấm Chuột", tap = "Chạm",
		buy = "Mua", purchase = "Mua", sell = "Bán", open = "Mở", close = "Đóng", upgrade = "Nâng Cấp",
		equip = "Trang Bị", unequip = "Tháo Trang Bị", rebirth = "Tái Sinh", prestige = "Thăng Cấp", quest = "Nhiệm Vụ",
		quests = "Nhiệm Vụ", attack = "Tấn Công", heal = "Hồi Máu", healing = "Hồi Máu", win = "Thắng",
		skip = "Bỏ Qua", claim = "Nhận", pickup = "Nhặt", pick = "Nhặt", loot = "Nhặt Đồ", join = "Vào",
		respawn = "Hồi Sinh", reset = "Reset", spin = "Quay", hatch = "Nở Trứng", fish = "Câu Cá", fishing = "Câu Cá",
		mine = "Đào", mining = "Đào", chop = "Chặt Cây", kill = "Giết", aura = "Aura", fling = "Văng",
		bring = "Mang", follow = "Đi Theo", view = "Xem", spectate = "Theo Dõi", freeze = "Đóng Băng",
		unfreeze = "Bỏ Đóng Băng", unlock = "Mở Khóa", lock = "Khóa", unlocked = "Đã Mở Khóa", locked = "Đã Khóa",
		start = "Bắt Đầu", stop = "Dừng", pause = "Tạm Dừng", resume = "Tiếp Tục", execute = "Thực Thi", exec = "Thực Thi",
		run = "Chạy", running = "Chạy", walk = "Đi Bộ", sprint = "Chạy Nhanh", jump = "Nhảy", jumping = "Nhảy",
		fly = "Bay", flying = "Bay", noclip = "Đi Xuyên Tường", teleport = "Dịch Chuyển", tp = "Dịch Chuyển",
		move = "Di Chuyển", movement = "Di Chuyển", crouch = "Cúi", stand = "Đứng", sit = "Ngồi", dance = "Nhảy Múa",
		emote = "Biểu Cảm", eat = "Ăn", drink = "Uống", dig = "Đào", digging = "Đào", drill = "Khoan",
		harvest = "Thu Hoạch", redeem = "Đổi Mã", expand = "Mở Rộng", expander = "Mở Rộng", boost = "Tăng",
		remove = "Xóa", delete = "Xóa", clear = "Xóa Sạch", add = "Thêm", create = "Tạo", edit = "Sửa",
		select = "Chọn", selected = "Đã Chọn", choose = "Chọn", change = "Đổi", set = "Đặt", get = "Lấy",
		show = "Hiện", hide = "Ẩn", display = "Hiển Thị", copy = "Sao Chép", paste = "Dán", save = "Lưu",
		load = "Tải", reload = "Tải Lại", refresh = "Làm Mới", rejoin = "Vào Lại", hop = "Đổi", check = "Kiểm Tra",
		hit = "Đánh", hits = "Đánh", lag = "Lag", disable = "Tắt", enable = "Bật", enabled = "Đã Bật",
		disabled = "Đã Tắt", on = "Bật", off = "Tắt", toggle = "Công Tắc",
		-- chỉ số / thuộc tính
		speed = "Tốc Độ", health = "Máu", hp = "Máu", power = "Sức Mạnh", strength = "Sức Mạnh", stamina = "Thể Lực",
		damage = "Sát Thương", gravity = "Trọng Lực", infinite = "Vô Hạn", infinity = "Vô Hạn", full = "Đầy",
		god = "Bất Tử", mode = "Chế Độ", invisible = "Tàn Hình", invisibility = "Tàn Hình", fast = "Nhanh",
		faster = "Nhanh Hơn", slow = "Chậm", instant = "Tức Thì", delay = "Độ Trễ", time = "Thời Gian",
		timer = "Hẹn Giờ", distance = "Khoảng Cách", range = "Tầm", size = "Kích Thước", radius = "Bán Kính",
		max = "Tối Đa", maximum = "Tối Đa", min = "Tối Thiểu", minimum = "Tối Thiểu", limit = "Giới Hạn",
		value = "Giá Trị", amount = "Số Lượng", count = "Số Lượng", multiplier = "Hệ Số", luck = "May Mắn",
		lucky = "May Mắn", price = "Giá", cost = "Giá", low = "Thấp", high = "Cao", up = "Lên", down = "Xuống",
		left = "Trái", right = "Phải", forward = "Tiến", back = "Lùi", daily = "Hằng Ngày", free = "Miễn Phí",
		-- chiến đấu / ESP
		player = "Người Chơi", players = "Người Chơi", character = "Nhân Vật", enemy = "Kẻ Địch", enemies = "Kẻ Địch",
		npc = "NPC", mob = "Quái", mobs = "Quái", boss = "Boss", target = "Mục Tiêu", nearest = "Gần Nhất",
		closest = "Gần Nhất", nearby = "Gần", near = "Gần", far = "Xa", aim = "Ngắm", aimbot = "Aimbot",
		silent = "Ngầm", trigger = "Kích Hoạt", bot = "Bot", hitbox = "Hitbox", hitboxes = "Hitbox", reach = "Tầm Với",
		esp = "ESP", box = "Khung", boxes = "Khung", name = "Tên", names = "Tên", tracer = "Đường Kẻ",
		tracers = "Đường Kẻ", chams = "Chams", skeleton = "Xương", highlight = "Tô Sáng", outline = "Viền",
		team = "Đội", wall = "Tường", walls = "Tường", visible = "Nhìn Thấy", fullbright = "Sáng Toàn Map",
		fog = "Sương Mù", fov = "FOV", camera = "Camera", zoom = "Thu Phóng", combat = "Chiến Đấu",
		anti = "Chống", afk = "AFK", ban = "Cấm", kick = "Đá", void = "Vực", fall = "Rơi", spawn = "Điểm Hồi Sinh",
		-- vật phẩm / game
		money = "Tiền", cash = "Tiền Mặt", coin = "Xu", coins = "Xu", gem = "Ngọc", gems = "Ngọc", gold = "Vàng",
		diamond = "Kim Cương", diamonds = "Kim Cương", egg = "Trứng", eggs = "Trứng", pet = "Thú Cưng", pets = "Thú Cưng",
		item = "Vật Phẩm", items = "Vật Phẩm", chest = "Rương", chests = "Rương", tool = "Công Cụ", tools = "Công Cụ",
		weapon = "Vũ Khí", weapons = "Vũ Khí", sword = "Kiếm", gun = "Súng", armor = "Giáp", shop = "Cửa Hàng",
		store = "Cửa Hàng", inventory = "Túi Đồ", backpack = "Ba Lô", level = "Cấp", levels = "Cấp", stage = "Màn",
		stages = "Màn", world = "Thế Giới", map = "Bản Đồ", area = "Khu Vực", zone = "Khu Vực", base = "Căn Cứ",
		home = "Nhà", lobby = "Sảnh", tree = "Cây", trees = "Cây", ore = "Quặng", rock = "Đá", rocks = "Đá",
		fruit = "Trái Cây", fruits = "Trái Cây", plant = "Cây Trồng", crop = "Cây Trồng", crops = "Cây Trồng",
		plot = "Mảnh Đất", land = "Đất", shovel = "Xẻng", fuel = "Nhiên Liệu", coal = "Than", fire = "Lửa",
		food = "Thức Ăn", reward = "Phần Thưởng", rewards = "Phần Thưởng", gift = "Quà", gifts = "Quà", code = "Mã",
		codes = "Mã", gamepass = "Gamepass", vip = "VIP", premium = "Premium", pass = "Vé",
		-- menu / giao diện
		all = "Tất Cả", everything = "Mọi Thứ", remote = "Từ Xa", remotely = "Từ Xa", server = "Server", fps = "FPS",
		script = "Script", scripts = "Script", hub = "Hub", exploit = "Exploit", cheat = "Hack", hack = "Hack",
		hacks = "Hack", visual = "Hiển Thị", visuals = "Hiển Thị", render = "Hiển Thị", utility = "Tiện Ích",
		misc = "Khác", miscellaneous = "Khác", blatant = "Lộ Liễu", legit = "Hợp Lệ", main = "Chính", info = "Thông Tin",
		information = "Thông Tin", credits = "Tác Giả", discord = "Discord", menu = "Menu", gui = "Giao Diện",
		ui = "Giao Diện", button = "Nút", settings = "Cài Đặt", setting = "Cài Đặt", config = "Cấu Hình",
		color = "Màu", rainbow = "Cầu Vồng", red = "Đỏ", green = "Xanh Lá", blue = "Xanh Dương", yellow = "Vàng",
		purple = "Tím", orange = "Cam", white = "Trắng", black = "Đen", pink = "Hồng", sound = "Âm Thanh",
		music = "Nhạc", volume = "Âm Lượng", mute = "Tắt Tiếng", pro = "Pro", beta = "Beta", new = "Mới",
		-- từ nối
		["and"] = "Và", ["or"] = "Hoặc", ["with"] = "Với", ["for"] = "Cho", ["of"] = "Của", ["the"] = "",
		["in"] = "Trong", ["from"] = "Từ", ["at"] = "Tại", ["by"] = "Bằng", ["only"] = "Chỉ", ["no"] = "Không",
		["not"] = "Không", ["my"] = "Của Tôi", ["me"] = "Tôi", ["your"] = "Của Bạn", ["to"] = "Đến",
	}

	-- chữ thường có hỗ trợ chữ HOA tiếng Việt (string.lower của Lua không đổi Đ, Ă, Ơ, Ư, Ấ...)
	function SC.lower(s)
		local c = SC.lowCache[s]
		if c then return c end
		local ok, res = pcall(function()
			local out = {}
			for _, cp in utf8.codes(s) do
				if cp >= 65 and cp <= 90 then
					cp = cp + 32
				elseif cp >= 0xC0 and cp <= 0xDE and cp ~= 0xD7 then
					cp = cp + 32
				elseif cp == 0x102 or cp == 0x110 or cp == 0x128 or cp == 0x168 or cp == 0x1A0 or cp == 0x1AF
					or (cp >= 0x1EA0 and cp <= 0x1EF8 and cp % 2 == 0) then
					cp = cp + 1
				end
				table.insert(out, utf8.char(cp))
			end
			return table.concat(out)
		end)
		c = ok and res or string.lower(s)
		SC.lowCache[s] = c
		return c
	end

	-- tên có phải tiếng Anh không: có chữ cái a-z và KHÔNG có chữ có dấu (Latin mở rộng - tiếng Việt)
	function SC.isEn(s)
		local ok, res = pcall(function()
			for _, cp in utf8.codes(s) do
				if (cp >= 0xC0 and cp <= 0x24F) or (cp >= 0x1E00 and cp <= 0x1EFF) then return false end
			end
			return true
		end)
		return ok and res and string.find(s, "%a") ~= nil
	end

	-- dịch bằng từ điển: tách tên dính liền → ghép cụm 3/2/1 từ dài nhất → trả (chuỗi dịch, còn từ lạ không)
	function SC.dict(name)
		local s = string.gsub(name, "_", " ")
		s = string.gsub(s, "(%l)(%u)", "%1 %2") -- AutoFarm → Auto Farm
		s = string.gsub(s, "(%u)(%u%l)", "%1 %2") -- ESPBoxes → ESP Boxes
		local toks, i = {}, 1
		while i <= #s do
			local a, b = string.find(s, "^%a+", i)
			if a then
				local w = string.sub(s, a, b)
				table.insert(toks, { w = true, t = w, l = string.lower(w) })
			else
				a, b = string.find(s, "^[^%a]+", i)
				table.insert(toks, { w = false, t = string.sub(s, a, b) })
			end
			i = b + 1
		end
		local out, unknown, k, n = {}, false, 1, #toks
		while k <= n do
			local tk = toks[k]
			if not tk.w then
				table.insert(out, tk.t)
				k = k + 1
			else
				local hit, used
				for len = 3, 1, -1 do
					local parts, j, cnt = { tk.l }, k, 1
					while cnt < len do
						local sp, nx = toks[j + 1], toks[j + 2]
						if sp and nx and not sp.w and string.find(sp.t, "^%s+$") and nx.w then
							table.insert(parts, nx.l)
							j, cnt = j + 2, cnt + 1
						else
							break
						end
					end
					if cnt == len then
						local v = SC.D[table.concat(parts, " ")]
						if v then hit, used = v, j - k + 1; break end
					end
				end
				if hit then
					table.insert(out, hit)
					k = k + used
				else
					table.insert(out, tk.t)
					if #tk.t >= 3 and tk.t ~= string.upper(tk.t) then unknown = true end -- từ lạ (bỏ qua chữ viết tắt IN HOA)
					k = k + 1
				end
			end
		end
		local res = string.gsub(table.concat(out), "%s+", " ")
		return (string.match(res, "^%s*(.-)%s*$")), unknown
	end

	-- hỏi Google Translate (cần hàm request của executor); lỗi thì ném error để hàng đợi biết
	function SC.google(text)
		local req = (syn and syn.request) or http_request or request or (http and http.request)
		if not req then error("executor không có request") end
		local HS = game:GetService("HttpService")
		local r = req({
			Url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=vi&dt=t&q=" .. HS:UrlEncode(text),
			Method = "GET",
		})
		if not r or not r.Body or (r.StatusCode and r.StatusCode ~= 200) then error("http lỗi") end
		local data = HS:JSONDecode(r.Body)
		local out = {}
		for _, seg in ipairs(data[1] or {}) do
			if type(seg[1]) == "string" then table.insert(out, seg[1]) end
		end
		return table.concat(out)
	end

	-- xếp tên còn từ lạ vào hàng đợi dịch online (mỗi 0.35 giây 1 tên); lỗi 4 lần liên tiếp thì tự ngưng
	function SC.queue(name)
		if not SC.ONLINE or SC.netDead or SC.netSeen[name] then return end
		SC.netSeen[name] = true
		table.insert(SC.netQ, name)
		if SC.netBusy then return end
		SC.netBusy = true
		task.spawn(function()
			while #SC.netQ > 0 and SC.ONLINE and not SC.netDead and gui.Parent do
				local nm = table.remove(SC.netQ, 1)
				local ok, vi = pcall(SC.google, nm)
				if ok and type(vi) == "string" and vi ~= "" then
					SC.netFail = 0
					SC.viCache[nm] = vi
					SC.needLayout = true -- vòng nền sẽ vẽ lại ô
					if SC.onTr then pcall(SC.onTr, nm) end -- cập nhật luôn chữ trên chính menu kèm (khối "DỊCH CHỮ TRONG MENU KÈM")
				else
					SC.netFail = SC.netFail + 1
					SC.netSeen[nm] = nil
					if SC.netFail >= 4 then
						SC.netDead = true
						SC.last = "Dịch online lỗi (executor không có request / mất mạng) - đang dùng từ điển có sẵn"
						if SC.updateInfo then SC.updateInfo() end
					end
				end
				task.wait(0.35)
			end
			for _, nm in ipairs(SC.netQ) do SC.netSeen[nm] = nil end -- còn dư thì trả lại để lần sau dịch tiếp
			table.clear(SC.netQ)
			SC.netBusy = false
		end)
	end

	-- bản dịch tiếng Việt của tên (quiet = chỉ lấy bản dịch, không xếp hàng dịch online - dùng khi lọc / tìm)
	function SC.vi(name, quiet)
		local c = SC.viCache[name]
		if c == nil then
			c = name
			if SC.isEn(name) then
				local d, unk = SC.dict(name)
				c = d
				if unk then SC.unk[name] = true end
			end
			SC.viCache[name] = c
		end
		if not quiet and SC.unk[name] then SC.queue(name) end
		return c
	end

	function SC.shown(it) -- tên hiện trên ô: dịch nếu đang bật
		return SC.VI and SC.vi(it.name) or it.name
	end

	----------------------------------------------------------------
	-- DỊCH CHỮ TRONG MENU KÈM TIẾNG ANH → TIẾNG VIỆT (đổi THẲNG chữ trên chính menu kèm, không chỉ tên ở tab quét)
	-- • Công tắc: Quét Kèm → "Dịch Menu Kèm Sang Tiếng Việt" (mặc định BẬT). Tắt là trả lại toàn bộ chữ gốc.
	-- • Dịch mọi TextLabel / TextButton trong menu kèm (V2, V1...), kể cả chữ tạo thêm về sau và chữ menu tự đổi (God Mode: ON → Bất Tử: Bật).
	--   KHÔNG đụng vào ô nhập (TextBox) để khỏi làm hỏng chữ bạn gõ.
	-- • Dùng chung từ điển SC.D + Google (công tắc "Dịch Online Tên Lạ"): chữ ngắn dịch bằng từ điển ngay, chữ có từ lạ / câu dài (từ 5 từ)
	--   hiện bản từ điển trước rồi tự thay bằng bản Google khi có. Chữ có tên riêng / mã / link / tên có số thì giữ nguyên.
	-- • Bản Tiếng Việt thì bỏ qua (SC.T.SKIP). Tab quét vẫn đọc CHỮ GỐC (qua SC.rd) nên ON / OFF, tên chức năng, bấm hộ không bị lệch.
	-- • GIỚI HẠN: menu kèm nào tự so sánh chữ của nút (vd if nut.Text == "ON") có thể hỏng khi chữ bị đổi → tắt công tắc này đi.
	-- Gom hết vào bảng SC.T để không tốn thêm biến local.
	----------------------------------------------------------------
	SC.T = {
		on = true, -- mặc định BẬT (khớp công tắc)
		recs = setmetatable({}, { __mode = "k" }),  -- [nhãn / nút] = { orig = chữ gốc, tr = chữ đã dịch đang hiện (nil = chưa dịch) }
		guis = setmetatable({}, { __mode = "k" }),  -- [ScreenGui] = kết nối DescendantAdded (đã theo dõi rồi)
		want = {},   -- [chữ gốc] = { [nhãn] = true } : nhãn đang chờ bản dịch Google của chữ đó
		cur = nil,   -- nhãn đang được xử lý (để ghi nhớ chờ bản dịch nào)
		SKIP = { ["Bản Tiếng Việt"] = true }, -- bản dùng kèm không cần dịch (đã là tiếng Việt)
	}

	-- chữ GỐC của 1 nhãn / nút: nếu đang hiện bản dịch của ta thì trả chữ gốc, còn lại trả đúng chữ đang hiện
	function SC.rd(o)
		local rec = SC.T.recs[o]
		if rec and rec.tr and o.Text == rec.tr then return rec.orig end
		return o.Text
	end

	-- dịch 1 đoạn chữ thường (không có thẻ RichText); giữ nguyên khoảng trắng đầu / cuối
	function SC.T.piece(s)
		local lead, core, tail = string.match(s, "^(%s*)(.-)(%s*)$")
		if core == "" or #core > 220 or not SC.isEn(core) then return s end
		-- 1 từ dính liền có số / gạch dưới / chấm / link (tên người chơi, mã, đường dẫn): giữ nguyên
		if not string.find(core, "%s") and string.find(core, "[%d_%./@:\\]") then return s end
		local v = SC.vi(core, true) -- bản từ điển (hoặc bản Google nếu đã có)
		local words = select(2, string.gsub(core, "%a+", ""))
		if SC.ONLINE and not SC.netDead and not SC.netSeen[core] and #SC.netQ < 80
			and (SC.unk[core] or words >= 5) and (words >= 4 or not string.find(core, "%d")) then
			if SC.T.cur then
				local w = SC.T.want[core]
				if not w then
					w = setmetatable({}, { __mode = "k" })
					SC.T.want[core] = w
				end
				w[SC.T.cur] = true
			end
			SC.queue(core)
		end
		-- không từ nào được dịch thật (tên riêng, phím, mã...): giữ nguyên chữ gốc, khỏi bị tách chữ lung tung
		if v == "" or (string.gsub(SC.lower(v), "[%s_]", "")) == (string.gsub(SC.lower(core), "[%s_]", "")) then
			return s
		end
		return lead .. v .. tail
	end

	-- dịch cả chuỗi: chữ có thẻ RichText thì chỉ dịch phần chữ nằm NGOÀI thẻ (giữ nguyên màu / đậm)
	function SC.T.tr(text, rich)
		if rich and string.find(text, "<", 1, true) then
			local out, pos = {}, 1
			while pos <= #text do
				local a, b = string.find(text, "<[^>]*>", pos)
				if a then
					if a > pos then table.insert(out, SC.T.piece(string.sub(text, pos, a - 1))) end
					table.insert(out, string.sub(text, a, b))
					pos = b + 1
				else
					table.insert(out, SC.T.piece(string.sub(text, pos)))
					break
				end
			end
			return table.concat(out)
		end
		return SC.T.piece(text)
	end

	-- dịch chữ gốc của 1 nhãn rồi ghi lên nhãn (chỉ ghi khi bản dịch khác chữ đang hiện)
	function SC.T.set(o, rec)
		local T = SC.T
		local old = rec.tr
		T.cur = o
		local ok, tr = pcall(T.tr, rec.orig, o.RichText)
		T.cur = nil
		if not ok or tr == nil or tr == "" or tr == rec.orig then
			rec.tr = nil
			if old and o.Text == old then o.Text = rec.orig end -- trước đó đã dịch mà giờ không còn → trả chữ gốc
			return
		end
		rec.tr = tr -- gán TRƯỚC khi ghi Text để bộ nghe Text nhận ra đây là chữ của ta
		if o.Text ~= tr then o.Text = tr end
	end

	-- chữ của nhãn bị đổi: do menu kèm tự đổi (chữ mới = chữ gốc mới → dịch lại) hay do ta vừa ghi (bỏ qua)
	function SC.T.onText(o)
		local T = SC.T
		local rec = T.recs[o]
		if not rec then return end
		local t = o.Text
		if t == rec.tr then return end
		rec.orig, rec.tr = t, nil
		if T.on and t ~= "" then T.set(o, rec) end
	end

	-- xét 1 phần tử: là nhãn / nút chữ thì ghi nhận + dịch (ô nhập TextBox bỏ qua)
	function SC.T.consider(d)
		if not (d:IsA("TextLabel") or d:IsA("TextButton")) then return end
		local T = SC.T
		local rec = T.recs[d]
		if not rec then
			rec = { orig = d.Text }
			T.recs[d] = rec
			d:GetPropertyChangedSignal("Text"):Connect(function() SC.T.onText(d) end)
		end
		if d.Text ~= "" and T.on then T.set(d, rec) end
	end

	-- quét 1 ScreenGui của menu kèm: theo dõi chữ tạo thêm về sau + dịch toàn bộ chữ đang có (chia đợt cho khỏi đơ)
	function SC.T.sweep(g)
		local T = SC.T
		if not T.guis[g] then
			T.guis[g] = g.DescendantAdded:Connect(function(d)
				if SC.T.on then SC.T.consider(d) end
			end)
		end
		local n = 0
		for _, d in ipairs(g:GetDescendants()) do
			if not T.on or not g.Parent then return end
			T.consider(d)
			n = n + 1
			if n % 250 == 0 then task.wait() end
		end
	end

	-- các ScreenGui của menu kèm cần dịch (chụp ra mảng trước, vì quét có nghỉ giữa chừng)
	function SC.T.targets(onlyNew)
		local list = {}
		for _, e in ipairs(MT.list) do
			if not SC.T.SKIP[e.title] then
				for g in pairs(e.guis) do
					if g.Parent and not (onlyNew and SC.T.guis[g]) then table.insert(list, g) end
				end
			end
		end
		return list
	end

	function SC.T.count()
		local n = 0
		for _, rec in pairs(SC.T.recs) do
			if rec.tr then n = n + 1 end
		end
		return n
	end

	-- bật / tắt: tắt thì trả lại toàn bộ chữ gốc; bật thì quét lại mọi menu kèm đang có
	function SC.T.setOn(on, announce)
		local T = SC.T
		T.on = on
		if on then
			task.spawn(function()
				for _, g in ipairs(T.targets(false)) do
					if T.on and g.Parent then pcall(T.sweep, g) end
				end
				if announce then setStatus("Đã dịch " .. T.count() .. " chữ trong menu kèm sang tiếng Việt") end
			end)
		else
			for o, rec in pairs(T.recs) do
				local tr = rec.tr
				if tr then
					rec.tr = nil
					if o.Parent and o.Text == tr then o.Text = rec.orig end
				end
			end
			if announce then setStatus("Đã trả lại chữ gốc của menu kèm") end
		end
	end

	-- Google dịch xong 1 chữ → cập nhật các nhãn đang chờ chữ đó
	function SC.onTr(nm)
		local T = SC.T
		local set = T.want[nm]
		T.want[nm] = nil
		if not (set and T.on) then return end
		for o in pairs(set) do
			local rec = T.recs[o]
			if rec and o.Parent then T.set(o, rec) end
		end
	end

	-- vòng nền: menu kèm mới xuất hiện (bấm Khởi Chạy / hồi sinh) thì tự dịch trong ~1 giây
	task.spawn(function()
		while gui.Parent do
			task.wait(1)
			if SC.T.on then
				for _, g in ipairs(SC.T.targets(true)) do
					if SC.T.on and g.Parent then pcall(SC.T.sweep, g) end
				end
			end
		end
	end)

	----------------------------------------------------------------
	-- NÚT BẬT / TẮT TRÊN TỪNG Ô CHỨC NĂNG ĐÃ QUÉT
	-- Mỗi ô có 1 công tắc bên phải cho biết chức năng đang BẬT hay TẮT. Bấm vào ô là bấm hộ nút gốc, công tắc đổi theo.
	-- Trạng thái đọc từ nút gốc theo thứ tự ưu tiên:
	--   1) CHỮ trên nút: ON / OFF, BẬT / TẮT, Enabled / Disabled, ✔ / ✘ ... (tên chức năng được tách khỏi chữ trạng thái)
	--   2) MÀU nút: thấy nút đổi giữa 2 màu ổn định thì màu đậm / sáng hơn là BẬT
	--   3) Tự đếm lần bấm (công tắc MỜ + dấu ?  = ước đoán: lần bấm đầu tính là BẬT, mỗi lần bấm sau đảo lại)
	-- Chưa nhận ra được gì và chưa bấm lần nào thì công tắc hiện dấu ?
	-- Chỉ là chỉ báo: nút gốc vẫn do script kia xử lý. Nếu bạn bật / tắt bằng tay ở menu kèm, công tắc loại 1 và 2 tự cập nhật còn loại 3 thì không.
	----------------------------------------------------------------
	SC.WORDS = { -- { từ, trạng thái } - từ dài đặt trước từ ngắn
		{ "đã bật", true }, { "bật", true }, { "on", true }, { "enabled", true }, { "active", true }, { "true", true },
		{ "đã tắt", false }, { "tắt", false }, { "off", false }, { "disabled", false }, { "inactive", false }, { "false", false },
	}
	SC.MARK_ON = { "✔", "✓", "☑", "✅", "🟢" }
	SC.MARK_OFF = { "✘", "✗", "☐", "❌", "🔴" }

	-- chữ thường (đã hạ) kết thúc bằng từ trạng thái → (trạng thái, vị trí bắt đầu phần cần cắt)
	function SC.matchWord(ls)
		for _, p in ipairs(SC.WORDS) do
			local w = p[1]
			local a = string.find(ls, "^" .. w .. "[%)%]]*%s*$") or string.find(ls, "[%s:%-|%(%[]+" .. w .. "[%)%]]*%s*$")
			if a then return p[2], a end
		end
	end

	-- trạng thái đọc từ 1 đoạn chữ: true / false / nil (không thấy)
	function SC.textState(t)
		if t == nil or t == "" then return nil end
		for _, m in ipairs(SC.MARK_ON) do
			if string.find(t, m, 1, true) then return true end
		end
		for _, m in ipairs(SC.MARK_OFF) do
			if string.find(t, m, 1, true) then return false end
		end
		local ls = SC.lower(t)
		if string.sub(ls, 1, 5) == "turn " or string.sub(ls, 1, 7) == "toggle " then return nil end -- "Turn On" là nút hành động
		local st = SC.matchWord(ls)
		return st
	end

	-- bỏ chữ trạng thái ở cuối tên: "God Mode: ON" → "God Mode"; chỉ toàn chữ trạng thái ("OFF") → nil; không có thì giữ nguyên
	function SC.stripState(t)
		if t == nil or t == "" then return t end
		local ls = SC.lower(t)
		if #ls ~= #t then return t end
		local s = t
		for _, m in ipairs(SC.MARK_ON) do s = string.gsub(s, m, "") end
		for _, m in ipairs(SC.MARK_OFF) do s = string.gsub(s, m, "") end
		ls = SC.lower(s)
		if string.sub(ls, 1, 5) ~= "turn " and string.sub(ls, 1, 7) ~= "toggle " then
			local st, a = SC.matchWord(ls)
			if st ~= nil and #ls == #s then s = string.sub(s, 1, a - 1) end
		end
		s = string.match(s, "^[%s:%-|]*(.-)[%s:%-|]*$")
		if s == "" then return nil end
		return s
	end

	-- nút chỉ có chữ ON / OFF: lấy tên chức năng từ nhãn nằm cạnh
	function SC.sibName(inst)
		if not inst.Parent then return nil end
		for _, c in ipairs(inst.Parent:GetChildren()) do
			if c ~= inst and (c:IsA("TextLabel") or c:IsA("TextButton")) then
				local s = SC.stripState(SC.clean(SC.rd(c)))
				if s and s ~= "" then return string.sub(s, 1, 60) end
			end
		end
		return nil
	end

	-- trạng thái từ chữ của nút gốc (chữ của nó, rồi vài chữ con bên trong)
	function SC.textStateOf(inst)
		local function chk(o)
			if (o:IsA("TextButton") or o:IsA("TextLabel")) and o.Visible and o.TextTransparency < 0.95 then
				return SC.textState(SC.clean(SC.rd(o)))
			end
			return nil
		end
		local st = chk(inst)
		if st ~= nil then return st end
		local n = 0
		for _, d in ipairs(inst:GetDescendants()) do
			n = n + 1
			if n > 12 then break end
			st = chk(d)
			if st ~= nil then return st end
		end
		return nil
	end

	function SC.colDist(a, b)
		return (a.R - b.R) ^ 2 + (a.G - b.G) ^ 2 + (a.B - b.B) ^ 2
	end

	-- trạng thái từ MÀU nút gốc: lấy mẫu mỗi >= 0.4 giây, màu giữ nguyên 2 mẫu liền mới tính là 1 trạng thái ổn định
	-- (tránh nhầm với hiệu ứng rê chuột / đang chuyển màu). Quá 2 màu khác nhau (vd nút nhấp nháy cầu vồng) thì bỏ không dùng.
	function SC.colorState(it)
		if it.cBad then return nil end
		local inst = it.inst
		if not (inst and inst.Parent) then return it.colSt end
		local now = os.clock()
		if it.cT and now - it.cT < 0.4 then return it.colSt end
		it.cT = now
		local c = inst.BackgroundColor3
		if it.cCur and SC.colDist(c, it.cCur) < 0.004 then
			it.cN = (it.cN or 1) + 1
		else
			it.cCur, it.cN = c, 1
		end
		if it.cN >= 2 then
			local cur = it.cCur
			if not it.cA then
				it.cA, it.which = cur, "A"
			elseif SC.colDist(cur, it.cA) < 0.015 then
				it.which = "A"
			elseif not it.cB then
				it.cB, it.which = cur, "B"
			elseif SC.colDist(cur, it.cB) < 0.015 then
				it.which = "B"
			else
				it.cBad, it.colSt = true, nil
				return nil
			end
		end
		if it.cA and it.cB and it.which then
			local _, sA, vA = it.cA:ToHSV()
			local _, sB, vB = it.cB:ToHSV()
			local aOn
			if math.abs(sA - sB) > 0.08 then aOn = sA > sB else aOn = vA > vB end -- màu đậm hơn, không thì sáng hơn = BẬT
			it.colSt = (it.which == "A") == aOn
		end
		return it.colSt
	end

	-- (trạng thái, nguồn): true / false / nil ; nguồn = "text" | "color" | "local"
	function SC.stateOf(it)
		local st = SC.textStateOf(it.inst)
		if st ~= nil then return st, "text" end
		st = SC.colorState(it)
		if st ~= nil then return st, "color" end
		if it.lt ~= nil then return it.lt, "local" end
		return nil, nil
	end

	-- vẽ công tắc của 1 ô theo trạng thái hiện tại (chỉ vẽ lại khi trạng thái đổi)
	function SC.paintSwitch(cell)
		local it = cell.it
		if not (it and cell.sw) or it.rng then return end -- ô thanh trượt / ô số không có công tắc BẬT / TẮT
		local st, src = SC.stateOf(it)
		local key = tostring(st) .. "|" .. tostring(src)
		if cell.swKey == key then return end
		cell.swKey = key
		local est = src == "local"
		local sw, knob, txt = cell.sw, cell.knob, cell.swTxt
		if st == nil then
			sw.BackgroundColor3, sw.BackgroundTransparency = OFF, 0.4
			knob.Visible = false
			txt.Text, txt.Position, txt.Size = "?", UDim2.fromOffset(0, 0), UDim2.fromOffset(176, 64)
		else
			sw.BackgroundColor3 = st and theme.accent or OFF
			sw.BackgroundTransparency = est and 0.45 or 0
			knob.Visible = true
			knob.BackgroundColor3 = st and Color3.new(1, 1, 1) or Color3.fromRGB(174, 185, 221)
			TweenService:Create(knob, TweenInfo.new(0.12), {
				Position = st and UDim2.new(1, -58, 0.5, 0) or UDim2.new(0, 6, 0.5, 0),
			}):Play()
			txt.Text = (st and "BẬT" or "TẮT") .. (est and "?" or "")
			txt.Position = st and UDim2.fromOffset(6, 0) or UDim2.fromOffset(58, 0)
			txt.Size = UDim2.fromOffset(112, 64)
		end
	end

	-- bắn mọi kết nối của 1 sự kiện; trả về số kết nối đã bắn (firesignal không báo được nên tính 1)
	function SC.fire(sig, ...)
		local n = 0
		if getconnections then
			local ok, cs = pcall(getconnections, sig)
			if ok and type(cs) == "table" then
				for _, c in ipairs(cs) do
					local sent = pcall(function(...) c:Fire(...) end, ...)
					if not sent then
						local okf, fn = pcall(function() return c.Function end)
						if okf and type(fn) == "function" then sent = pcall(fn, ...) end
					end
					if sent then n = n + 1 end
				end
			end
		elseif firesignal then
			if pcall(firesignal, sig, ...) then n = 1 end
		end
		return n
	end

	function SC.input(state) -- InputObject giả: chuột trái
		return {
			UserInputType = Enum.UserInputType.MouseButton1, UserInputState = state,
			KeyCode = Enum.KeyCode.Unknown, Position = Vector3.new(0, 0, 0), Delta = Vector3.new(0, 0, 0),
		}
	end

	-- bấm hộ: trả về (true, ghiChú) hoặc (false, lýDo)
	function SC.press(it)
		local inst = it.inst
		if not inst.Parent then return false, "nút gốc đã mất (menu kèm đóng / tạo lại), hãy Quét Lại" end
		if not (getconnections or firesignal) then return false, "executor không có getconnections / firesignal" end
		local c = inst.AbsolutePosition + inst.AbsoluteSize / 2
		local n = 0
		if it.kind == "btn" then -- giống 1 cú bấm thật: Down → Up → Click → Activated
			n = n + SC.fire(inst.MouseButton1Down, c.X, c.Y)
			n = n + SC.fire(inst.MouseButton1Up, c.X, c.Y)
			n = n + SC.fire(inst.MouseButton1Click)
			n = n + SC.fire(inst.Activated, SC.input(Enum.UserInputState.End), 1)
		end
		if n == 0 then -- script kia tự bắt chuột bằng InputBegan / InputEnded
			n = n + SC.fire(inst.InputBegan, SC.input(Enum.UserInputState.Begin), false)
			n = n + SC.fire(inst.InputEnded, SC.input(Enum.UserInputState.End), false)
		end
		if n == 0 then return false, "nút này không có kết nối bấm nào - thử Quét Sâu hoặc bấm tay" end
		if getconnections then return true end
		return true, "đã gửi tín hiệu (executor không báo có ăn hay không)"
	end

	----------------------------------------------------------------
	-- THANH TRƯỢT / Ô SỐ: chức năng cần TĂNG / GIẢM (tầm đánh, FOV, tốc độ, kích thước...)
	-- • Quét tự nhận ra trong menu kèm:
	--     (1) THANH TRƯỢT = khung mỏng có thanh lấp đầy / núm kéo và có người bắt chuột (hoặc tên có chữ "slider");
	--     (2) Ô SỐ = ô nhập (TextBox) đang chứa đúng 1 con số.
	--   Mỗi cái thành 1 ô ở tab Các Chức Năng Quét, bên phải có  −  giá trị  +  (bấm 1 lần = 1 bước, GIỮ để tự lặp).
	-- • Cách chỉnh (thử lần lượt, cách nào làm giá trị đổi thì dừng):
	--     1) Ô nhập giá trị đi kèm thanh trượt (hoặc chính ô số): ghi số mới + báo FocusLost - chắc nhất, không cần chuột.
	--     2) Gửi tín hiệu kéo giả (InputBegan / InputChanged / InputEnded) thẳng vào thanh - không bị menu Vu Dong che.
	--     3) Chuột ảo VirtualInputManager: nhấn - kéo nhẹ - thả đúng vị trí mới trên thanh. Chỉ chạy khi thanh đang hiện trên màn hình
	--        và không nằm dưới menu Vu Dong (bấm trúng menu này sẽ bấm nhầm nút của nó).
	-- • Bước: thanh trượt = SC.STEP_PCT % chiều dài thanh (giá trị không nhích thì tự nhân 2, 3, 4 lần); ô số = chữ số cuối × SC.NSTEP.
	-- • GIỚI HẠN: mỗi thư viện giao diện đọc chuột một kiểu nên chưa chắc thanh nào cũng ăn. Sau mỗi lần chỉnh, dòng trạng thái báo
	--   "giá trị cũ → mới (cách nào)" hoặc "không đổi" để biết có ăn hay không.
	----------------------------------------------------------------

	-- số đầu tiên trong chuỗi ("18", "18.5 studs", "62%", ".5") → số, hoặc nil
	function SC.num(s)
		local m = string.match(SC.clean(s), "%-?%d*%.?%d+")
		return m and tonumber(m) or nil
	end

	-- chữ "dạng giá trị" (bắt đầu bằng số, ngắn): "18", "18.5 studs", "62%" - khác với chữ tên như "Reach"
	function SC.isValueText(t)
		return #t <= 14 and (string.find(t, "^[%+%-]?%d") ~= nil or string.find(t, "^[%+%-]?%.%d") ~= nil)
	end

	function SC.fmt(v)
		return tostring(math.floor(v * 1000 + 0.5) / 1000)
	end

	-- số chữ số thập phân (tối đa 3) của số đầu tiên trong chuỗi: "18" → 0, "0.5" → 1, "0.25" → 2
	function SC.decimals(text)
		local m = string.match(SC.clean(text), "%-?%d*%.?%d+") or ""
		local dec = string.match(m, "%.(%d+)")
		return dec and math.min(#dec, 3) or 0
	end

	-- bước của ô số = chữ số cuối × SC.NSTEP (18 → 1, 0.5 → 0.1)
	function SC.stepOf(text)
		return (10 ^ -SC.decimals(text)) * SC.NSTEP
	end

	-- viết số mới giữ nguyên số chữ số thập phân của chữ cũ
	function SC.fmtLike(v, text)
		return string.format("%." .. SC.decimals(text) .. "f", v)
	end

	-- InputObject giả (loại, trạng thái, vị trí); có Changed giả để script kia gọi input.Changed:Connect không lỗi
	function SC.input2(utype, state, pos, key)
		return {
			UserInputType = utype, UserInputState = state, KeyCode = key or Enum.KeyCode.Unknown,
			Position = pos or Vector3.new(0, 0, 0), Delta = Vector3.new(0, 0, 0),
			Changed = { Connect = function() return { Disconnect = function() end } end },
		}
	end

	-- tìm chữ quanh thanh trượt / ô số: TÊN (chữ thường) và GIÁ TRỊ (chữ dạng số / ô nhập số). Duyệt khung cha lên tối đa 2 cấp
	function SC.nearText(track)
		local c0 = track.AbsolutePosition + track.AbsoluteSize / 2
		local a = track
		local nameT, valT
		for _ = 1, 2 do
			a = a.Parent
			if not a or a:IsA("ScreenGui") then break end
			local bestN, bestV, dN, dV, seen = nil, nil, math.huge, math.huge, 0
			for _, c in ipairs(a:GetDescendants()) do
				seen = seen + 1
				if seen > 300 then break end
				if c ~= track and (c:IsA("TextLabel") or c:IsA("TextButton") or c:IsA("TextBox")) then
					local t = SC.clean(SC.rd(c))
					if t ~= "" then
						local d = ((c.AbsolutePosition + c.AbsoluteSize / 2) - c0).Magnitude
						if SC.isValueText(t) then
							if d < dV then bestV, dV = c, d end
						elseif not c:IsA("TextBox") and #t >= 2 and d < dN then
							bestN, dN = c, d
						end
					end
				end
			end
			nameT = nameT or bestN
			valT = valT or bestV
			if nameT and valT then break end
		end
		return nameT, valT
	end

	-- các phần tử của thanh trượt có người bắt chuột (InputBegan): chính thanh, núm / thanh lấp, và khung cha nếu nó gọn (chỉ chứa thanh này)
	function SC.hitList(d)
		local hits = {}
		if not getconnections then return hits end
		local function chk(o)
			if #hits >= 10 then return end
			local ok, cs = pcall(getconnections, o.InputBegan)
			if ok and type(cs) == "table" and #cs > 0 then table.insert(hits, o) end
		end
		chk(d)
		local n = 0
		for _, c in ipairs(d:GetDescendants()) do
			if c:IsA("GuiObject") then
				n = n + 1
				if n > 12 then break end
				chk(c)
			end
		end
		local p = d.Parent
		if p and p:IsA("GuiObject") and p.AbsoluteSize.Y <= d.AbsoluteSize.Y * 4 + 40 then chk(p) end
		return hits
	end

	-- thử nhận ra 1 phần tử là thanh trượt / ô số của menu kèm; đúng thì thêm vào list (cùng danh sách với nút bấm)
	function SC.probe(d, e, list)
		local known = SC.byInst[d]
		if known then
			if known.rng then
				if known.box then SC.vb[known.box] = true end
				table.insert(list, { inst = d, kind = known.kind, e = e, rng = true, box = known.box })
			end
			return
		end
		local t0 = SC.rej[d]
		if t0 and os.clock() - t0 < 20 then return end
		local it
		if d:IsA("TextBox") then
			-- Ô SỐ: ô nhập chứa đúng 1 con số (trừ ô nhập giá trị của 1 thanh trượt)
			if SC.vb[d] or tonumber(SC.clean(d.Text)) == nil or d.AbsoluteSize.X < 20 then return end
			it = { inst = d, kind = "num", e = e, rng = true }
			local nameT = SC.nearText(d)
			local nm = nameT and SC.clean(SC.rd(nameT)) or ""
			if nm == "" then nm = d.PlaceholderText ~= "" and d.PlaceholderText or d.Name end
			it.rname = string.sub(nm, 1, 40)
		else
			-- THANH TRƯỢT: khung mỏng, dài; có thanh lấp đầy bắt đầu từ mép trái và / hoặc núm tròn
			local sz, pos = d.AbsoluteSize, d.AbsolutePosition
			if sz.X < 50 or sz.Y < 2 or sz.Y > 48 or sz.X < sz.Y * 4 then return end
			local function isKnob(c)
				if not c:IsA("GuiObject") then return false end
				local cs = c.AbsoluteSize
				return cs.X >= 4 and cs.Y >= sz.Y * 0.8 and cs.X < sz.X * 0.5 and math.abs(cs.X - cs.Y) <= math.max(cs.X, cs.Y) * 0.35
			end
			local fill, fullFill, knob
			for _, c in ipairs(d:GetChildren()) do
				if c:IsA("GuiObject") then
					if c:IsA("Frame") or c:IsA("ImageLabel") then
						local cs, cp = c.AbsoluteSize, c.AbsolutePosition
						if cs.Y >= sz.Y * 0.5 and cp.X <= pos.X + 4 and cs.X <= sz.X + 2 and c.BackgroundTransparency < 1 then
							if cs.X < sz.X - 2 then fill = fill or c else fullFill = fullFill or c end
						end
					end
					if not knob and isKnob(c) then knob = c end
					if not knob then
						for _, cc in ipairs(c:GetChildren()) do
							if isKnob(cc) then
								knob = cc
								break
							end
						end
					end
				end
			end
			if not fill and not knob then fill = fullFill end -- chỉ có thanh lấp đầy full chiều dài (đang ở mức tối đa) thì dùng nó; có núm thì đọc vị trí từ núm
			if not (fill or knob) then return end
			local hits = SC.hitList(d)
			local lname = string.lower(d.Name .. " " .. (d.Parent and d.Parent.Name or ""))
			if #hits == 0 and not string.find(lname, "slider", 1, true) then
				SC.rej[d] = os.clock() -- không ai bắt chuột, tên cũng không phải slider: chắc chỉ là thanh tiến độ / đường kẻ
				return
			end
			it = { inst = d, kind = "slider", e = e, rng = true, fill = fill, knob = knob, hits = hits }
			local nameT, valT = SC.nearText(d)
			if valT then
				if valT:IsA("TextBox") then
					it.box = valT
					SC.vb[valT] = true
				else
					it.vtxt = valT
				end
			end
			local nm = nameT and SC.clean(SC.rd(nameT)) or ""
			if nm == "" then nm = d.Name end
			it.rname = string.sub(nm, 1, 40)
		end
		table.insert(list, it)
	end

	-- bỏ ô số trùng với ô nhập giá trị của 1 thanh trượt (thanh trượt đã lo phần đó)
	function SC.dropValueBoxes(list)
		local used = {}
		for _, it in ipairs(list) do
			if it.kind == "slider" and it.box then used[it.box] = true end
		end
		local j = 0
		for i = 1, #list do
			local it = list[i]
			if not (it.kind == "num" and used[it.inst]) then
				j = j + 1
				list[j] = it
			end
		end
		for i = #list, j + 1, -1 do list[i] = nil end
	end

	-- đọc giá trị hiện tại: (tỉ lệ 0..1 của thanh, số đọc được từ chữ)
	function SC.readRange(it)
		local inst = it.inst
		if not inst.Parent then return nil, nil end
		if it.kind == "num" then return nil, SC.num(inst.Text) end
		local fr
		local w = inst.AbsoluteSize.X
		if w > 0 then
			if it.fill and it.fill.Parent then
				fr = it.fill.AbsoluteSize.X / w
			elseif it.knob and it.knob.Parent then
				fr = (it.knob.AbsolutePosition.X + it.knob.AbsoluteSize.X / 2 - inst.AbsolutePosition.X) / w
			end
		end
		if fr then fr = math.clamp(fr, 0, 1) end
		local n
		if it.box and it.box.Parent then
			n = SC.num(it.box.Text)
		elseif it.vtxt and it.vtxt.Parent then
			n = SC.num(it.vtxt.Text)
		end
		return fr, n
	end

	-- giá trị hiện tại để hiện lên ô: số đọc được, không có thì % của thanh, không có nữa thì ?
	function SC.rangeNow(it)
		local fr, n = SC.readRange(it)
		if n ~= nil then return SC.fmt(n) end
		if fr ~= nil then return math.floor(fr * 100 + 0.5) .. "%" end
		return "?"
	end

	-- ghi số mới vào ô nhập rồi báo cho script kia (FocusLost + Enter)
	function SC.setBox(box, v)
		box.Text = SC.fmtLike(v, box.Text)
		SC.fire(box.FocusLost, true, SC.input2(Enum.UserInputType.Keyboard, Enum.UserInputState.End, nil, Enum.KeyCode.Return))
	end

	-- cách 2: tín hiệu kéo giả tới vị trí frac (0..1) của thanh, gửi vào các phần tử của chính thanh đó
	function SC.dragEvents(it, frac)
		local t = it.inst
		local p, s = t.AbsolutePosition, t.AbsoluteSize
		local P = Vector3.new(p.X + s.X * frac, p.Y + s.Y / 2, 0)
		local hits = it.hits
		if not hits or #hits == 0 then hits = { t } end
		for _, o in ipairs(hits) do
			if o.Parent then SC.fire(o.InputBegan, SC.input2(Enum.UserInputType.MouseButton1, Enum.UserInputState.Begin, P), false) end
		end
		for _, o in ipairs(hits) do
			if o.Parent then SC.fire(o.InputChanged, SC.input2(Enum.UserInputType.MouseMovement, Enum.UserInputState.Change, P), false) end
		end
		for _, o in ipairs(hits) do
			if o.Parent then SC.fire(o.InputEnded, SC.input2(Enum.UserInputType.MouseButton1, Enum.UserInputState.End, P), false) end
		end
	end

	-- cách 3: chuột ảo - nhấn tại vị trí mới của thanh, nhích nhẹ, thả. Trả về (true) hoặc (false, lýDo)
	function SC.dragReal(it, frac)
		local VIM = SC.vim
		if VIM == nil then
			local ok, v = pcall(function() return game:GetService("VirtualInputManager") end)
			VIM = ok and v or false
			SC.vim = VIM
		end
		if not VIM then return false, "executor không có VirtualInputManager" end
		local t = it.inst
		local g = t:FindFirstAncestorOfClass("ScreenGui")
		if not g or not g.Enabled then return false, "menu kèm đang ẩn" end
		local o = t
		while o and o ~= g do
			if o:IsA("GuiObject") and not o.Visible then
				return false, "thanh trượt đang bị ẩn (mở mục chứa nó trong menu kèm rồi thử lại)"
			end
			o = o.Parent
		end
		local p, s = t.AbsolutePosition, t.AbsoluteSize
		local ins = g.IgnoreGuiInset and Vector2.new(0, 0) or GuiService:GetGuiInset()
		local x = p.X + s.X * frac + ins.X + SC.OFS.X
		local y = p.Y + s.Y / 2 + ins.Y + SC.OFS.Y
		local view = workspace.CurrentCamera.ViewportSize
		if s.X <= 0 or x < 0 or y < 0 or x > view.X or y > view.Y then return false, "thanh trượt nằm ngoài màn hình" end
		if main.Visible and gui.Enabled then
			-- menu Vu Dong nằm trên menu kèm (cùng PlayerGui, DisplayOrder cao hơn) thì bấm xuyên sẽ trúng menu này → không làm
			local above = g.Parent == player:FindFirstChildOfClass("PlayerGui") and g.DisplayOrder <= gui.DisplayOrder
			local mp, ms = main.AbsolutePosition, main.AbsoluteSize
			if above and x >= mp.X and x <= mp.X + ms.X and y >= mp.Y and y <= mp.Y + ms.Y then
				return false, "thanh trượt đang nằm dưới menu Vu Dong - kéo menu kèm sang chỗ trống rồi thử lại"
			end
		end
		local okm = pcall(function()
			VIM:SendMouseMoveEvent(x, y, game)
			task.wait(0.03)
			VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
			task.wait(0.06)
			VIM:SendMouseMoveEvent(x + 1, y, game)
			task.wait(0.03)
			VIM:SendMouseMoveEvent(x, y, game)
			task.wait(0.03)
		end)
		pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 1) end) -- luôn thả chuột, kể cả khi lỗi giữa chừng
		if not okm then return false, "chuột ảo bị executor chặn" end
		return true
	end

	-- tăng (dir = 1) / giảm (dir = -1) 1 bước; chạy ở luồng riêng. Trả về dòng báo kết quả
	function SC.nudgeRun(it, dir)
		local nm = SC.shown(it)
		local fr0, n0 = SC.readRange(it)
		local before = SC.rangeNow(it)
		if fr0 == nil and n0 == nil then return nm .. ": không đọc được giá trị hiện tại" end
		local function changed()
			local fr1, n1 = SC.readRange(it)
			if n0 ~= nil and n1 ~= nil then return math.abs(n1 - n0) > 1e-9 end
			if fr0 ~= nil and fr1 ~= nil then return math.abs(fr1 - fr0) > 0.002 end
			return false
		end
		local function done(how)
			return string.format("%s: %s → %s  (%s)", nm, before, SC.rangeNow(it), how)
		end
		if it.kind == "num" then -- Ô SỐ
			SC.setBox(it.inst, n0 + dir * SC.stepOf(it.inst.Text))
			task.wait(0.15)
			return done("ô số")
		end
		-- cách 1: ô nhập giá trị của chính thanh trượt
		if it.box and it.box.Parent and n0 ~= nil then
			SC.setBox(it.box, n0 + dir * SC.stepOf(it.box.Text))
			task.wait(0.15)
			if changed() then return done("ô nhập giá trị") end
		end
		if fr0 == nil then return nm .. ": không đọc được vị trí thanh trượt" end
		local stepF = SC.STEP_PCT / 100
		-- cách 2: tín hiệu kéo giả (giá trị chưa nhích thì tăng gấp 2, 3, 4 lần bước)
		for k = 1, 4 do
			local tf = math.clamp(fr0 + dir * stepF * k, 0, 1)
			if math.abs(tf - fr0) < 0.0005 then return nm .. ": đã ở đầu mút (" .. before .. ")" end
			SC.dragEvents(it, tf)
			task.wait(0.15)
			if changed() then return done("tín hiệu kéo giả" .. (k > 1 and (" ×" .. k) or "")) end
		end
		-- cách 3: chuột ảo
		if SC.REAL then
			local why
			for k = 1, 3 do
				local tf = math.clamp(fr0 + dir * stepF * k, 0, 1)
				local ok, w = SC.dragReal(it, tf)
				if not ok then
					why = w
					break
				end
				task.wait(0.2)
				if changed() then return done("chuột ảo" .. (k > 1 and (" ×" .. k) or "")) end
			end
			if why then return nm .. ": không chỉnh được - " .. why end
			return nm .. ": giá trị không đổi (tín hiệu giả và chuột ảo đều không ăn)"
		end
		return nm .. ": giá trị không đổi (menu kèm không nhận tín hiệu giả - thử bật Kéo Thật Bằng Chuột Ảo)"
	end

	function SC.nudge(it, dir)
		if it.busy then return end -- đang chỉnh dở thì bỏ qua (giữ nút lặp nhanh cũng không chồng lệnh)
		if not it.inst.Parent then
			setStatus("Thanh trượt gốc đã mất (menu kèm đóng / tạo lại), hãy Quét Lại")
			return
		end
		it.busy = true
		task.spawn(function()
			local ok, msg = pcall(SC.nudgeRun, it, dir)
			it.busy = false
			if not ok then msg = "Lỗi chỉnh: " .. tostring(msg) end
			msg = esc(msg)
			SC.last = msg
			setStatus(msg)
			for _, c in ipairs(SC.cells) do
				if c.it == it then SC.paintRange(c) end
			end
		end)
	end

	-- vẽ giá trị hiện tại lên ô thanh trượt / ô số
	function SC.paintRange(cell)
		local it = cell.it
		if not (it and it.rng and cell.rval) then return end
		local txt = SC.rangeNow(it)
		if cell.rval.Text ~= txt then cell.rval.Text = txt end
	end

	-- bấm vào thân ô thanh trượt / ô số: chỉ báo giá trị hiện tại + hướng dẫn (không bấm hộ gì cả)
	function SC.rangeInfo(cell)
		local it = cell.it
		SC.paintRange(cell)
		local msg = esc(string.format("%s: hiện tại %s - bấm − / + bên phải để giảm / tăng (giữ để lặp)", SC.shown(it), SC.rangeNow(it)))
		SC.last = msg
		setStatus(msg)
		SC.updateInfo()
	end

	-- nút − / +: bấm 1 lần = 1 bước; GIỮ lâu thì tự lặp (sau 0.45s, mỗi 0.15s)
	function SC.hold(btn, fn)
		local token = 0
		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				token = token + 1
				local my = token
				fn()
				task.delay(0.45, function()
					while my == token and btn.Parent do
						fn()
						task.wait(0.15)
					end
				end)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
						token = token + 1
					end
				end)
			end
		end)
	end
	function SC.updateInfo()
		local menus = 0
		for _, e in ipairs(MT.list) do
			for g in pairs(e.guis) do
				if g.Parent then menus = menus + 1 end
			end
		end
		for title, grp in pairs(SC.groups) do
			if grp.n <= 0 then -- nhóm rỗng (mục đầu tiên tạo lỗi / hết nút) thì dọn tab
				if grp.chip then grp.chip:Destroy() end
				SC.groups[title] = nil
				if SC.tab == title then SC.tab = nil end -- đang đứng ở tab vừa mất thì về Tất Cả
			elseif grp.chip then
				grp.chip.Text = grp.icon .. "  " .. grp.n -- tab hiện icon + số chức năng
			end
		end
		if SC.allChip then SC.allChip.Text = "📋 Tất Cả  " .. SC.total end
		local lines = {
			string.format("Menu kèm đang chạy: <b>%d</b>  |  Nút tìm thấy: <b>%d</b>%s", menus, SC.total,
				SC.total >= SC.MAX and " (đã chạm giới hạn)" or ""),
			"Executor: getconnections " .. (getconnections and "✔" or "✘") .. "  |  firesignal " .. (firesignal and "✔" or "✘"),
		}
		if SC.RANGE then
			local rn = 0
			for _, it in pairs(SC.byInst) do
				if it.rng then rn = rn + 1 end
			end
			table.insert(lines, string.format("Thanh trượt / ô số (có nút − / +): <b>%d</b>", rn))
		end
		if menus == 0 then
			table.insert(lines, "Chưa có menu kèm nào. Vào tab Bản Script Để Quét → Khởi Chạy, rồi quay lại đây.")
		end
		if SC.last then table.insert(lines, SC.last) end
		SC.info.Text = table.concat(lines, "\n")
		SC.empty.Parent.Visible = SC.total == 0 -- có chức năng rồi thì ẩn khung hướng dẫn
		if SC.layout then SC.layout() end -- xếp lại danh sách theo tab / ô tìm / trang hiện tại
	end

	function SC.applyFilter() -- gõ ô tìm: về trang 1 rồi lọc
		SC.pg = 1
		if SC.layout then SC.layout() end
	end

	function SC.dropRow(inst, it)
		local grp = it.grp
		if grp then
			grp.n = grp.n - 1
			grp.names[it.key] = nil
			if grp.n <= 0 then
				if grp.chip then grp.chip:Destroy() end
				SC.groups[grp.title] = nil
				if SC.tab == grp.title then SC.tab = nil end
			end
		end
		SC.byInst[inst] = nil
		SC.total = SC.total - 1
	end

	-- ghi nhận 1 nút thành 1 mục (chưa tạo ô giao diện: ô do SC.layout gán cho từng trang). Bản nào lần đầu có nút thì tạo tab riêng
	function SC.addRow(it)
		local e = it.e
		local grp = SC.groups[e.title]
		if not grp then
			SC.gn = SC.gn + 1
			grp = { idx = SC.gn, n = 0, icon = e.icon, title = e.title, names = {} }
			SC.groups[e.title] = grp
			local title = e.title
			grp.chip = SC.makeChip(grp.idx, e.icon .. "  0", function() SC.setTab(title) end)
		end
		local name = it.rname or SC.textOf(it.inst, nil, it.kind == "mouse") -- thanh trượt / ô số đã có tên từ SC.probe
		if name ~= "" and not it.rname then
			-- tên chức năng không kèm chữ trạng thái ("God Mode: ON" → "God Mode"); nút chỉ có ON / OFF thì lấy nhãn bên cạnh
			local base = SC.stripState(name)
			if base == nil then base = SC.sibName(it.inst) end
			if base and base ~= "" then name = base end
		end
		if name == "" then name = it.inst.Name end
		it.cA, it.cCur, it.cN, it.cT = it.inst.BackgroundColor3, it.inst.BackgroundColor3, 2, os.clock() -- màu lúc mới quét = mốc trạng thái A
		if grp.names[name] then -- trùng tên trong cùng bản thì thêm tên khung cha cho dễ phân biệt
			name = name .. " · " .. (it.inst.Parent and it.inst.Parent.Name or "?")
		end
		if it.rng and grp.names[name] then -- nhiều thanh trượt cùng tên (Range, Speed...) thì đánh số cho khỏi lẫn
			local base, k = name, 2
			while grp.names[name] do
				name = base .. " #" .. k
				k = k + 1
			end
		end
		grp.names[name] = true
		SC.seq = SC.seq + 1
		it.grp, it.name, it.key = grp, name, name
		it.order = grp.idx * 100000 + SC.seq -- thứ tự: theo bản, rồi theo thứ tự quét thấy
		it.txt = it.inst:IsA("TextButton") and SC.clean(SC.rd(it.inst)) or ""
		SC.byInst[it.inst] = it
		grp.n = grp.n + 1
		SC.total = SC.total + 1
	end

	-- quét: tìm nút mới → thêm hàng (từng đợt nhỏ cho khỏi đơ), nút đã mất → xóa hàng
	function SC.scan(manual)
		if SC.scanning then return end
		SC.scanning = true
		local list = {}
		local okc = pcall(function()
			for _, e in ipairs(MT.list) do
				for g in pairs(e.guis) do
					if g.Parent then
						for _, d in ipairs(g:GetDescendants()) do
							if d:IsA("GuiButton") then
								table.insert(list, { inst = d, kind = "btn", e = e })
							elseif SC.RANGE and (d:IsA("Frame") or d:IsA("TextBox")) then
								pcall(SC.probe, d, e, list) -- thanh trượt / ô số (lỗi 1 phần tử không làm hỏng cả đợt quét)
							end
						end
					end
				end
			end
		end)
		if not okc then
			SC.scanning = false
			return
		end
		for d, rec in pairs(SC.deep) do
			if d.Parent then
				table.insert(list, { inst = d, kind = "mouse", e = rec.e })
			else
				SC.deep[d] = nil
			end
		end
		if SC.RANGE then SC.dropValueBoxes(list) end -- ô nhập giá trị của thanh trượt đã nằm trong ô thanh trượt rồi
		local alive, added = {}, {}
		for _, it in ipairs(list) do
			alive[it.inst] = true
			if not SC.byInst[it.inst] then table.insert(added, it) end
		end
		for inst, it in pairs(SC.byInst) do
			if not alive[inst] then SC.dropRow(inst, it) end
		end
		local made = 0
		for _, it in ipairs(added) do
			if SC.total >= SC.MAX then break end
			if it.inst.Parent and not SC.byInst[it.inst] then
				pcall(SC.addRow, it)
				made = made + 1
				if made % 100 == 0 then task.wait() end -- ghi nhận mục rất nhẹ (không tạo giao diện) nên chỉ nghỉ mỗi 100 mục
			end
		end
		SC.scanning = false
		SC.updateInfo()
		if manual then
			if SC.total > 0 then
				setStatus("Quét xong: " .. SC.total .. " nút → tab Các Chức Năng Quét")
				showTab("Các Chức Năng Quét") -- bấm Quét bằng tay thì nhảy sang tab kết quả
			else
				setStatus("Quét xong: chưa thấy nút nào")
			end
		end
	end

	-- Quét Sâu: tìm ô KHÔNG phải nút nhưng có chữ + có người bắt chuột (InputBegan) - kiểu giao diện tự vẽ như Vape
	function SC.deepScan()
		if not getconnections then
			SC.last = "Quét Sâu không chạy được: executor thiếu getconnections"
			setStatus(SC.last)
			SC.updateInfo()
			return
		end
		if SC.deepBusy then
			setStatus("Đang quét sâu, đợi chút...")
			return
		end
		SC.deepBusy = true
		setStatus("Đang quét sâu (có thể mất vài giây)...")
		task.spawn(function()
			local found, n = 0, 0
			for _, e in ipairs(MT.list) do
				local gs = {}
				for g in pairs(e.guis) do table.insert(gs, g) end
				for _, g in ipairs(gs) do
					if g.Parent then
						for _, d in ipairs(g:GetDescendants()) do
							n = n + 1
							if n % 120 == 0 then task.wait() end
							if d.Parent and d:IsA("GuiObject") and not d:IsA("GuiButton") and not SC.deep[d] then
								local desc = d:GetDescendants()
								if #desc <= 8 and SC.textOf(d, desc, true) ~= "" then -- ô nhỏ có chữ (bỏ khung cửa sổ lớn)
									local ok, cs = pcall(getconnections, d.InputBegan)
									if ok and type(cs) == "table" and #cs > 0 then
										SC.deep[d] = { e = e }
										found = found + 1
									end
								end
							end
						end
					end
				end
			end
			SC.deepBusy = false
			SC.last = "Quét Sâu xong: thêm " .. found .. " ô tự xử lý chuột"
			MT.dirty = true -- vòng lặp bên dưới sẽ quét ngay để hiện các ô mới
			SC.updateInfo()
			setStatus(SC.last)
		end)
	end

	----------------------------------------------------------------
	-- TỰ QUÉT KHI BẬT BẢN KÈM: bấm "Khởi Chạy" ở tab Bản Script Để Quét là tự quét luôn (chạy nền), không cần mở tab Quét Kèm
	-- hay bấm Quét. Menu kèm dựng giao diện từ từ nên quét lặp mỗi AUTO_STEP giây; dừng khi menu đã dựng xong
	-- (AUTO_STABLE lần liền không đổi) hoặc hết AUTO_MAX giây. Sau đó Quét Sâu 1 lần (nếu bật + executor có getconnections)
	-- để bắt cả ô "tự xử lý chuột" (kiểu Vape), rồi quét nốt để hiện các ô mới. Kết quả nằm ở tab Các Chức Năng Quét.
	-- Bật / tắt bằng 2 công tắc ở tab Quét Kèm. Khởi Chạy bản khác khi đợt trước chưa xong → đợt mới thay thế
	-- (vẫn quét tất cả menu kèm nên không sót).
	----------------------------------------------------------------
	SC.onLaunch, SC.onDeep = true, true  -- 2 công tắc (mặc định BẬT)
	SC.AUTO_STEP, SC.AUTO_STABLE, SC.AUTO_MAX = 2, 4, 60 -- giây giữa 2 lần quét / số lần "không đổi" để coi là dựng xong / tối đa
	SC.session = 0 -- tăng 1 mỗi lần Khởi Chạy: đợt tự quét cũ tự dừng khi có đợt mới

	-- (số menu kèm còn sống, tổng số ô GUI bên trong): con số thứ 2 còn tăng nghĩa là menu kèm vẫn đang dựng giao diện
	function SC.menuSig()
		local menus, parts = 0, 0
		for _, e in ipairs(MT.list) do
			for g in pairs(e.guis) do
				if g.Parent then
					menus = menus + 1
					local ok, d = pcall(g.GetDescendants, g)
					if ok then parts = parts + #d end
				end
			end
		end
		return menus, parts
	end

	-- quét và chắc chắn đã chạy (SC.scan bỏ qua nếu đang có đợt quét khác nên ở đây đợi đợt đó xong rồi quét lại)
	function SC.scanNow()
		local t = os.clock()
		while SC.scanning and os.clock() - t < 10 do task.wait(0.1) end
		SC.scan(false)
	end

	function SC.autoRun(name)
		if not SC.onLaunch then return nil end
		SC.session = SC.session + 1
		local my = SC.session
		task.spawn(function()
			local function alive() return my == SC.session and SC.onLaunch and gui.Parent ~= nil end
			local t0, lastSig, same = os.clock(), -1, 0
			setStatus("Tự quét " .. name .. "...")
			while alive() and os.clock() - t0 < SC.AUTO_MAX do
				task.wait(SC.AUTO_STEP)
				if not alive() then return end
				SC.scan(false)
				local menus, parts = SC.menuSig()
				if menus > 0 then -- đã có menu kèm: theo dõi xem còn đang dựng thêm không
					local sig = parts * 1000 + SC.total
					if sig == lastSig then same = same + 1 else same, lastSig = 0, sig end
					if same >= SC.AUTO_STABLE then break end
				end
			end
			if not alive() then return end
			if SC.menuSig() == 0 then
				SC.last = "Tự quét: chưa thấy menu nào của " .. esc(name) .. " (chạy lỗi, hoặc menu chưa hiện)"
				SC.updateInfo()
				setStatus("Tự quét: chưa thấy menu của " .. name)
				return
			end
			SC.scanNow()
			if SC.onDeep and getconnections and alive() then
				SC.deepScan()
				local t = os.clock()
				while SC.deepBusy and os.clock() - t < 60 do task.wait(0.25) end
				if not alive() then return end
				SC.scanNow() -- hiện các ô vừa tìm được bằng Quét Sâu
			end
			MT.dirty = false
			local msg = string.format("Tự quét xong %s: tổng %d nút → tab Các Chức Năng Quét", name, SC.total)
			SC.last = esc(msg)
			SC.updateInfo()
			setStatus(msg)
		end)
		return my
	end

	function SC.autoFail(id) -- bản kèm tải / chạy lỗi: dừng đợt tự quét của lần bấm đó
		if id and SC.session == id then SC.session = SC.session + 1 end
	end

	MT.onLaunch, MT.onLaunchFail = SC.autoRun, SC.autoFail

	actionRow(SC.top, 2, "📋", "Mở Các Chức Năng Quét", "Mở", function() showTab("Các Chức Năng Quét") end)
	actionRow(SC.top, 3, "🔄", "Quét Lại", "Quét", function() SC.scan(true) end)
	actionRow(SC.top, 4, "🧪", "Quét Sâu (ô chuột)", "Quét Sâu", function() SC.deepScan() end)
	toggle(SC.top, 5, "🔁", "Tự Quét Lại Mỗi 3 Giây", true)
	Callbacks["Tự Quét Lại Mỗi 3 Giây"] = function(on) SC.auto = on end
	toggle(SC.top, 6, "🚀", "Tự Quét Khi Bật Kèm", true)
	Callbacks["Tự Quét Khi Bật Kèm"] = function(on) SC.onLaunch = on end
	toggle(SC.top, 7, "🧬", "Quét Sâu Khi Bật Kèm", true)
	Callbacks["Quét Sâu Khi Bật Kèm"] = function(on) SC.onDeep = on end
	toggle(SC.top, 8, "🌐", "Dịch Chức Năng Sang Tiếng Việt", true)
	Callbacks["Dịch Chức Năng Sang Tiếng Việt"] = function(on)
		SC.VI = on
		if SC.layout then SC.layout() end -- vẽ lại ô theo chế độ mới
	end
	toggle(SC.top, 9, "☁️", "Dịch Online Tên Lạ (Google)", true)
	Callbacks["Dịch Online Tên Lạ (Google)"] = function(on)
		SC.ONLINE = on
		if on then SC.netDead, SC.netFail = false, 0 end
		if SC.layout then SC.layout() end -- ô đang hiện có tên lạ sẽ được xếp hàng dịch
		if on and SC.T.on then SC.T.setOn(true) end -- chữ lạ trên menu kèm cũng được xếp hàng dịch
	end
	toggle(SC.top, 10, "🈯", "Dịch Menu Kèm Sang Tiếng Việt", true)
	Callbacks["Dịch Menu Kèm Sang Tiếng Việt"] = function(on) SC.T.setOn(on, true) end
	toggle(SC.top, 11, "📏", "Quét Thanh Trượt / Ô Số", true)
	Callbacks["Quét Thanh Trượt / Ô Số"] = function(on)
		SC.RANGE = on
		MT.dirty = true
		task.spawn(SC.scan) -- quét lại ngay: bật thì thêm các ô − / +, tắt thì các ô đó tự biến mất
	end
	slider(SC.top, 12, "🎚️", "Bước Thanh Trượt (%)", 1, 25, SC.STEP_PCT, function(v) SC.STEP_PCT = v end)
	slider(SC.top, 13, "🔢", "Bước Ô Số (× chữ số cuối)", 1, 50, SC.NSTEP, function(v) SC.NSTEP = v end)
	toggle(SC.top, 14, "🖱️", "Kéo Thật Bằng Chuột Ảo", true)
	Callbacks["Kéo Thật Bằng Chuột Ảo"] = function(on) SC.REAL = on end
	----------------------------------------------------------------
	-- GIAO DIỆN TRANG "Các Chức Năng Quét" - gọn, dễ thao tác trên điện thoại
	--   [ô tìm  ✕]
	--   [📋 Tất Cả | 🇻🇳 12 | 🚀 87 | ⚡ 30 | 🔄 | 🧪]   ← TAB: mỗi bản dùng kèm 1 tab (icon + số chức năng), vuốt ngang nếu dài
	--   dòng thông tin (tên tab · số chức năng)
	--   lưới 2 cột các chức năng: BẤM VÀO CẢ Ô để bấm hộ nút gốc, chấm tròn = màu nút gốc (bật / tắt)
	--   [⏮] [◀ Trước]  3 / 9  [Sau ▶] [⏭]               ← qua trang (chỉ hiện khi có hơn 1 trang)
	-- • Chỉ tạo SC.PAGE ô giao diện rồi dùng lại cho mọi trang / mọi tab → nhẹ hơn hẳn việc tạo 1 hàng cho từng nút.
	-- • 🔄 = Quét Lại, 🧪 = Quét Sâu: nằm ngay hàng tab, khỏi phải chạy qua tab Quét Kèm.
	-- • Chỉnh SC.PAGE / SC.COLS / SC.CELL_H ở bảng SC phía trên để đổi số ô mỗi trang / số cột / cỡ ô.
	----------------------------------------------------------------
	function SC.cellText(it) -- ở tab Tất Cả thì thêm icon của bản đó trước tên để biết nút thuộc bản nào
		return (SC.tab == nil and (it.grp.icon .. " ") or "") .. SC.shown(it)
	end

	function SC.paintChips() -- tab đang xem tô màu giao diện, các tab khác màu nền
		if SC.allChip then SC.allChip.BackgroundColor3 = SC.tab == nil and theme.accent or ROW end
		for title, grp in pairs(SC.groups) do
			if grp.chip then grp.chip.BackgroundColor3 = SC.tab == title and theme.accent or ROW end
		end
	end

	-- xếp lại danh sách: lọc theo tab + ô tìm → sắp theo thứ tự → cắt đúng trang hiện tại → đổ vào các ô dùng lại
	function SC.layout()
		if not SC.cells[1] then return end
		local items = {}
		for _, it in pairs(SC.byInst) do
			if (SC.tab == nil or it.grp.title == SC.tab) and SC.match(it.name) then table.insert(items, it) end
		end
		table.sort(items, function(a, b) return a.order < b.order end)
		local pages = math.max(1, math.ceil(#items / SC.PAGE))
		SC.pg = math.clamp(math.floor(SC.pg), 1, pages)
		local from = (SC.pg - 1) * SC.PAGE
		for i, cell in ipairs(SC.cells) do
			local it = items[from + i]
			cell.it = it
			if it then
				cell.lbl.Text = SC.cellText(it)
				cell.dot.BackgroundColor3 = it.inst.BackgroundColor3
				local isR = it.rng == true
				cell.sw.Visible = not isR -- thanh trượt / ô số: bỏ công tắc BẬT / TẮT, thay bằng  −  giá trị  +
				cell.rg.Visible = isR
				cell.lbl.Size = UDim2.new(1, -(28 + (isR and 252 + 20 or 176 + 24) + 12), 1, 0)
				if isR then SC.paintRange(cell) else SC.paintSwitch(cell) end
			end
			cell.btn.Visible = it ~= nil
		end
		local grp = SC.tab and SC.groups[SC.tab]
		local title = grp and (grp.icon .. "  " .. grp.title) or "📋  Tất cả các bản"
		SC.sub.Text = string.format("%s  ·  %d chức năng%s%s", title, #items, SC.filter ~= "" and "  ·  đang lọc" or "",
			SC.VI and "  ·  🌐 dịch Việt" or "")
		SC.pgLbl.Text = SC.pg .. " / " .. pages
		SC.pager.Visible = pages > 1
		SC.paintChips()
	end

	function SC.goPage(n)
		SC.pg = n
		SC.layout()
	end

	function SC.setTab(title) -- title = nil là tab Tất Cả
		SC.tab, SC.pg = title, 1
		SC.layout()
	end

	-- bấm vào 1 ô: bấm hộ nút gốc; ô nháy màu giao diện = đã bấm, nháy đỏ = không bấm được
	function SC.pressCell(cell)
		local it = cell.it
		if not it then return end
		if it.rng then SC.rangeInfo(cell) return end -- thanh trượt / ô số: chỉnh bằng nút − / + bên phải, bấm thân ô chỉ báo giá trị
		local ok, note = SC.press(it)
		local nm = SC.shown(it)
		if nm ~= it.name then nm = nm .. " (" .. it.name .. ")" end -- hiện cả tên gốc tiếng Anh
		local msg
		if ok then
			msg = "Đã bấm hộ: " .. nm .. (note and (" - " .. note) or "")
		else
			msg = "Không bấm được: " .. nm .. " - " .. tostring(note)
		end
		if ok then
			local before, bsrc = SC.stateOf(it)
			-- chưa đọc được trạng thái THẬT (chữ / màu): tự đếm lần bấm (lần đầu = BẬT, mỗi lần sau đảo lại).
			-- Phải tính cả trường hợp nguồn là "local": sau lần bấm đầu stateOf đã trả về giá trị tự đếm (khác nil),
			-- nếu chỉ kiểm tra before == nil thì từ lần bấm thứ 2 công tắc không bao giờ đảo về TẮT.
			if before == nil or bsrc == "local" then it.lt = not it.lt end
			SC.paintSwitch(cell)
			task.delay(0.5, function() -- đợi nút gốc đổi chữ / màu rồi đọc lại trạng thái thật
				if not it.inst.Parent then return end
				local st, src = SC.stateOf(it)
				if st ~= nil and src ~= "local" then it.lt = st end
				if cell.it == it then SC.paintSwitch(cell) end
				if st ~= nil then
					local m2 = msg .. "  →  " .. (st and "BẬT" or "TẮT") .. (src == "local" and " (ước đoán)" or "")
					SC.last = esc(m2)
					setStatus(m2)
					SC.updateInfo()
				end
			end)
		end
		cell.btn.BackgroundColor3 = ok and theme.accent or Color3.fromRGB(200, 60, 60)
		TweenService:Create(cell.btn, TweenInfo.new(0.4), { BackgroundColor3 = ROW }):Play()
		SC.last = esc(msg)
		setStatus(msg)
		SC.updateInfo()
	end

	do
		local DARK = Color3.fromRGB(12, 24, 56)

		-- 1) ô tìm theo tên (lọc ngay khi gõ) + nút ✕ xóa nhanh
		local sbar = new("Frame", { BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 96) }, SC.res)
		local box = new("TextBox", {
			Text = "", PlaceholderText = "🔍  Tìm chức năng...", PlaceholderColor3 = MUTED, ClearTextOnFocus = false,
			TextSize = ts(20), Font = F_MED, TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left,
			ClipsDescendants = true, BackgroundColor3 = DARK, Size = UDim2.new(1, -112, 1, 0),
		}, sbar)
		corner(box, 22)
		stroke(box, ROWLINE, 2, 0.5)
		pad(box, 0, 20, 0, 28)
		local clr = new("TextButton", {
			Text = "✕", TextSize = ts(20), Font = F_BOLD, TextColor3 = TEXT, AutoButtonColor = false,
			BackgroundColor3 = DARK, Visible = false, AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(96, 96),
		}, sbar)
		corner(clr, 22)
		stroke(clr, ROWLINE, 2, 0.5)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			SC.filter = SC.lower(box.Text)
			clr.Visible = box.Text ~= ""
			SC.applyFilter()
		end)
		clr.Activated:Connect(function() box.Text = "" end)

		-- 2) hàng tab (vuốt ngang được)
		SC.bar = new("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 108),
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
			ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0,
		}, SC.res)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center,
		}, SC.bar)
		function SC.makeChip(order, text, fn)
			local b = new("TextButton", {
				Text = text, TextSize = ts(20), Font = F_BOLD, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
				BackgroundColor3 = ROW, LayoutOrder = order, AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 0, 96),
			}, SC.bar)
			corner(b, 48)
			stroke(b, ROWLINE, 2, 0.5)
			pad(b, 0, 36, 0, 36)
			b.Activated:Connect(fn)
			return b
		end
		SC.allChip = SC.makeChip(0, "📋 Tất Cả  0", function() SC.setTab(nil) end)
		SC.makeChip(1000000, "🔄", function() SC.scan(true) end) -- Quét Lại
		SC.makeChip(1000001, "🧪", function() SC.deepScan() end) -- Quét Sâu

		-- 3) dòng thông tin: đang xem tab nào, bao nhiêu chức năng
		SC.sub = label(SC.res, { Text = "", TextSize = 18, TextColor3 = MUTED, TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 70) })

		-- 5) lưới chức năng: SC.PAGE ô dùng lại
		SC.grid = new("Frame", {
			BackgroundTransparency = 1, LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		}, SC.res)
		new("UIGridLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
			CellPadding = UDim2.fromOffset(16, 16),
			CellSize = UDim2.new(1 / SC.COLS, -16 * (SC.COLS - 1) / SC.COLS, 0, SC.CELL_H),
		}, SC.grid)
		for i = 1, SC.PAGE do
			local btn = new("TextButton", {
				Text = "", AutoButtonColor = false, Visible = false, LayoutOrder = i,
				BackgroundColor3 = ROW, BackgroundTransparency = 0.65,
			}, SC.grid)
			corner(btn, 24)
			stroke(btn, ROWLINE, 2, 0.6)
			local dot = new("Frame", {
				BackgroundColor3 = OFF, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 24, 0.5, 0),
				Size = UDim2.fromOffset(40, 40), Visible = false, -- chấm màu cũ đã được công tắc BẬT / TẮT thay thế
			}, btn)
			corner(dot, 20)
			stroke(dot, Color3.new(1, 1, 1), 2, 0.5)
			local lbl = label(btn, { Text = "", TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -(28 + 176 + 24 + 12), 1, 0) })
			-- công tắc BẬT / TẮT: nền xanh + núm bên phải = BẬT, nền xám + núm bên trái = TẮT, dấu ? = chưa biết
			local sw = new("Frame", {
				BackgroundColor3 = OFF, BackgroundTransparency = 0.4, AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -24, 0.5, 0), Size = UDim2.fromOffset(176, 64),
			}, btn)
			corner(sw, 32)
			local knob = new("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(52, 52),
				BackgroundColor3 = Color3.new(1, 1, 1), Visible = false,
			}, sw)
			corner(knob, 26)
			local swTxt = label(sw, { Text = "?", TextSize = 13, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(176, 64) })
			-- bộ  −  giá trị  +  (chỉ hiện ở ô thanh trượt / ô số, thay cho công tắc BẬT / TẮT)
			local rg = new("Frame", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.5, 0),
				Size = UDim2.fromOffset(252, 80), Visible = false,
			}, btn)
			local function rbtn(txt, x)
				local b = new("TextButton", {
					Text = txt, TextSize = ts(20), Font = F_BOLD, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
					BackgroundColor3 = theme.accent, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(76, 80),
				}, rg)
				corner(b, 24)
				themed(function() b.BackgroundColor3 = theme.accent end)
				return b
			end
			local rminus, rplus = rbtn("−", 0), rbtn("+", 176)
			local rval = label(rg, { Text = "?", TextSize = 14, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
				TextScaled = true, Position = UDim2.fromOffset(76, 0), Size = UDim2.fromOffset(100, 80) })
			new("UITextSizeConstraint", { MaxTextSize = ts(15) }, rval)
			local cell = { btn = btn, dot = dot, lbl = lbl, sw = sw, knob = knob, swTxt = swTxt, rg = rg, rval = rval }
			SC.cells[i] = cell
			btn.Activated:Connect(function() SC.pressCell(cell) end)
			SC.hold(rminus, function() if cell.it then SC.nudge(cell.it, -1) end end)
			SC.hold(rplus, function() if cell.it then SC.nudge(cell.it, 1) end end)
		end

		-- 6) nút qua trang
		SC.pager = new("Frame", { BackgroundTransparency = 1, LayoutOrder = 6, Visible = false, Size = UDim2.new(1, 0, 0, 96) }, SC.res)
		local function pbtn(text, x, w, fn)
			local b = new("TextButton", {
				Text = text, TextSize = ts(20), Font = F_BOLD, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
				Position = UDim2.new(x, 4, 0, 0), Size = UDim2.new(w, -8, 1, 0), BackgroundColor3 = theme.accent,
			}, SC.pager)
			corner(b, 40)
			themed(function() b.BackgroundColor3 = theme.accent end)
			b.Activated:Connect(fn)
		end
		pbtn("⏮", 0, 0.14, function() SC.goPage(1) end)
		pbtn("◀ Trước", 0.14, 0.28, function() SC.goPage(SC.pg - 1) end)
		SC.pgLbl = label(SC.pager, { Text = "1 / 1", TextSize = 20, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromScale(0.42, 0), Size = UDim2.fromScale(0.16, 1) })
		pbtn("Sau ▶", 0.58, 0.28, function() SC.goPage(SC.pg + 1) end)
		pbtn("⏭", 0.86, 0.14, function() SC.goPage(1000000) end)
	end

	themed(SC.paintChips) -- đổi giao diện màu thì tab đang chọn đổi theo
	themed(function() -- ... và công tắc BẬT cũng đổi sang màu mới
		for _, c in ipairs(SC.cells) do
			c.swKey = nil
			SC.paintSwitch(c)
		end
	end)

	-- vòng lặp nền: chỉ chạy việc khi đang xem trang này. Có menu mới / bấm Quét Sâu / lần đầu mở trang → quét ngay;
	-- còn lại quét lại mỗi 3 giây (nếu bật) và làm tươi màu + chữ của từng hàng theo nút gốc
	task.spawn(function()
		local tick, wasShown = 0, false
		while gui.Parent do
			task.wait(0.5)
			local onRes = SC.page2.Visible -- đang xem tab Các Chức Năng Quét
			local shown = main.Visible and (onRes or SC.page.Visible)
			if shown then
				tick = tick + 1
				if not wasShown or MT.dirty or (SC.auto and tick % 6 == 0) then
					MT.dirty = false
					task.spawn(SC.scan)
				end
				if SC.needLayout then -- có tên vừa dịch online xong
					SC.needLayout = false
					if onRes and SC.layout then SC.layout() end
				end
				if onRes then -- chỉ làm tươi khi đang xem danh sách, và chỉ các ô đang hiện (tối đa SC.PAGE ô)
					for _, cell in ipairs(SC.cells) do
						local it = cell.it
						if it and cell.btn.Visible and it.inst.Parent then
							cell.dot.BackgroundColor3 = it.inst.BackgroundColor3
							if it.kind == "btn" and it.inst:IsA("TextButton") then
								local t = SC.clean(SC.rd(it.inst))
								if t ~= it.txt then -- chữ nút đổi: tên chỉ đổi khi phần tên đổi, ON / OFF đã có công tắc lo
									it.txt = t
									local nm = SC.stripState(t)
									if nm and nm ~= "" and nm ~= it.name then
										it.name = nm
										cell.lbl.Text = SC.cellText(it)
									end
								end
							end
							if it.rng then SC.paintRange(cell) else SC.paintSwitch(cell) end -- đọc lại ON / OFF (hoặc giá trị thanh trượt) của nút gốc
						end
					end
				end
			elseif MT.dirty and SC.onLaunch then
				-- đang không xem trang quét mà có menu kèm mới / dựng lại (vd hồi sinh): vẫn tự quét ngầm để danh sách luôn đúng
				MT.dirty = false
				task.spawn(SC.scan)
			end
			wasShown = shown
		end
	end)
	SC.updateInfo()
end

-- đường dẫn dùng được trong script: workspace["Map"]["Part"] hoặc game:GetService("X")["Y"]
local function pathOf(inst)
	local parts, cur = {}, inst
	while cur and cur ~= game do
		table.insert(parts, 1, cur)
		cur = cur.Parent
	end
	if cur ~= game then return inst:GetFullName() .. " (không thuộc game)" end
	if #parts == 0 then return "game" end
	local s
	if parts[1] == workspace then
		s = "workspace"
	else
		s = string.format("game:GetService(%q)", parts[1].ClassName)
	end
	for i = 2, #parts do
		s = s .. string.format("[%q]", parts[i].Name)
	end
	return s
end

local EXEC_FUNCS = {
	"setclipboard", "setfpscap", "getgenv", "loadstring", "request", "hookfunction", "hookmetamethod",
	"getrawmetatable", "checkcaller", "fireclickdetector", "fireproximityprompt", "firetouchinterest",
	"firesignal", "getconnections", "getnilinstances", "readfile", "writefile", "Drawing",
}

local function getExecRows()
	if execRows then return execRows end
	local ok, env = pcall(function() return getfenv() end)
	if not ok or type(env) ~= "table" then env = {} end
	local name = "không rõ (Studio hoặc không phải executor)"
	if env.identifyexecutor then
		local ok2, n = pcall(env.identifyexecutor)
		if ok2 and n then name = tostring(n) end
	end
	local has, miss = {}, {}
	for _, f in ipairs(EXEC_FUNCS) do
		if env[f] ~= nil then table.insert(has, f) else table.insert(miss, f) end
	end
	execRows = {
		{ "Executor", name },
		{ "Có hàm", #has > 0 and table.concat(has, ", ") or "(không có)" },
		{ "Thiếu hàm", #miss > 0 and table.concat(miss, ", ") or "(không thiếu)" },
	}
	return execRows
end

local function collectDiag()
	local rows = {}
	local function add(k, v) table.insert(rows, { k, tostring(v) }) end
	add("FPS", diagOn and diagFps or "đang tắt")
	local ping = "?"
	pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) .. " ms" end)
	add("Ping", ping)
	local mem = "?"
	pcall(function() mem = string.format("%.0f MB", Stats:GetTotalMemoryUsageMb()) end)
	add("Bộ nhớ", mem)
	add("Người chơi", #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
	add("PlaceId", game.PlaceId)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		add("Vị trí", string.format("%.1f, %.1f, %.1f", root.Position.X, root.Position.Y, root.Position.Z))
	else
		add("Vị trí", "chưa có nhân vật")
	end
	local hum = getHumanoid()
	if hum then
		add("Máu", string.format("%.0f / %.0f", hum.Health, hum.MaxHealth))
		add("WalkSpeed", hum.WalkSpeed)
		add("Nhảy", hum.UseJumpPower and ("JumpPower " .. hum.JumpPower) or ("JumpHeight " .. hum.JumpHeight))
		add("Trạng thái", hum:GetState().Name)
		add("RigType", hum.RigType.Name)
	end
	if lastTarget and lastTarget.Parent then
		add("Vật vừa bấm", pathOf(lastTarget) .. "  [" .. lastTarget.ClassName .. "]")
	else
		add("Vật vừa bấm", "chưa bấm vào vật nào")
	end
	for _, r in ipairs(getExecRows()) do table.insert(rows, r) end
	return rows
end

local function rowsToRich(rows)
	local out, hex = {}, theme.accent2:ToHex()
	for _, r in ipairs(rows) do
		table.insert(out, string.format('<font color="#%s">%s</font>: %s', hex, esc(r[1]), esc(r[2])))
	end
	return table.concat(out, "\n")
end

-- ghi nhớ vật 3D vừa bấm (bấm trúng menu thì bỏ qua)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		task.delay(0.03, function() lastTarget = diagMouse.Target end)
	end
end)

-- phần 1: bảng số liệu trực tiếp
toggle(diagCard, 1, "📊", "Bật Chuẩn Đoán", false, "Cài Đặt")
local diagLabel = textPanel(diagCard, 2)
local DIAG_IDLE = "Chuẩn Đoán đang tắt. Bật công tắc phía trên để xem FPS, Ping, bộ nhớ, vị trí, máu, vật vừa bấm và các hàm executor hỗ trợ."
diagLabel.Text = DIAG_IDLE

local function refreshDiag()
	diagLabel.Text = rowsToRich(collectDiag())
end

Callbacks["Bật Chuẩn Đoán"] = function(on)
	diagOn = on
	if diagConn then
		diagConn:Disconnect()
		diagConn = nil
	end
	if not on then
		diagLabel.Text = DIAG_IDLE
		return
	end
	diagFps, diagAcc, diagFrames = 0, 0, 0
	pcall(refreshDiag)
	diagConn = RunService.Heartbeat:Connect(function(dt)
		diagFrames += 1
		diagAcc += dt
		if diagAcc >= 0.5 then
			diagFps = math.floor(diagFrames / diagAcc + 0.5)
			diagFrames, diagAcc = 0, 0
			if main.Visible and pages["Cài Đặt"].Visible then -- chỉ cập nhật khi đang xem trang này
				local ok, err = pcall(refreshDiag)
				if not ok then diagLabel.Text = "Lỗi chuẩn đoán: " .. esc(err) end
			end
		end
	end)
end

-- phần 2: log console (print / warn / lỗi của game và script)
toggle(diagCard, 3, "🧾", "Ghi Log Console", false, "Cài Đặt")
local logLabel = textPanel(diagCard, 4)
local LOG_IDLE = 'Chưa có log. Bật "Ghi Log Console" hoặc bấm "Quét Remote".'
local LOG_COLORS = {
	[Enum.MessageType.MessageError] = "#ff6b6b",
	[Enum.MessageType.MessageWarning] = "#ffd166",
	[Enum.MessageType.MessageInfo] = "#6ee7ff",
}
logLabel.Text = LOG_IDLE

local logDirty = false
local function renderLog()
	logDirty = false
	if #logLines == 0 then
		logLabel.Text = LOG_IDLE
		return
	end
	local out = {}
	for i = math.max(1, #logLines - LOG_SHOW + 1), #logLines do
		local l = logLines[i]
		table.insert(out, string.format('<font color="%s">%s</font>', l.color, esc(l.text)))
	end
	logLabel.Text = table.concat(out, "\n")
end

local function addLog(text, mtype)
	text = tostring(text)
	local cut = utf8.offset(text, 221)
	if cut then text = text:sub(1, cut - 1) .. "…" end
	table.insert(logLines, { text = os.date("%H:%M:%S") .. "  " .. text, color = LOG_COLORS[mtype] or "#cdd9f5" })
	if #logLines > LOG_MAX then table.remove(logLines, 1) end
	if not logDirty then
		logDirty = true
		task.defer(renderLog)
	end
end

Callbacks["Ghi Log Console"] = function(on)
	logOn = on
	if logConn then
		logConn:Disconnect()
		logConn = nil
	end
	if not on then return end
	table.clear(logLines)
	pcall(function()
		local hist = LogService:GetLogHistory()
		for i = math.max(1, #hist - 10), #hist do
			addLog(hist[i].message, hist[i].messageType)
		end
	end)
	logConn = LogService.MessageOut:Connect(addLog)
	renderLog()
end

-- phần 3: nút tiện ích
-- Thử lần lượt nhiều tên hàm clipboard của các executor (setclipboard / toclipboard / ...).
-- Executor không có hàm nào: tự lưu ra file VuDong_Copy.txt + in ra console (F9) để vẫn lấy được nội dung.
-- Trả về true nếu đã vào clipboard.
local function copyText(txt, okMsg)
	local tries = {
		function() setclipboard(txt) end,
		function() toclipboard(txt) end,
		function() set_clipboard(txt) end,
		function() setrbxclipboard(txt) end,
		function() Clipboard.set(txt) end,
		function() Clipboard.Set(txt) end,
	}
	for _, f in ipairs(tries) do
		if pcall(f) then
			setStatus(okMsg)
			return true
		end
	end
	local fname = "VuDong_Copy.txt"
	local saved = pcall(writefile, fname, txt)
	local chunk, size, total = {}, 0, 0
	for ln in string.gmatch(txt, "[^\n]+") do
		table.insert(chunk, ln)
		size += #ln + 1
		if size >= 6000 then
			print(table.concat(chunk, "\n"))
			total += size
			chunk, size = {}, 0
			if total >= 60000 then break end
		end
	end
	if #chunk > 0 then print(table.concat(chunk, "\n")) end
	local msg = saved and ("Executor không có clipboard - đã lưu file " .. fname .. " và in ra console (F9)")
		or "Executor không có clipboard - đã in ra console (F9)"
	setStatus(msg)
	addLog(msg, Enum.MessageType.MessageInfo)
	return false
end

actionRow(diagCard, 5, "📋", "Sao Chép Báo Cáo", "Chép", function()
	local lines = { "=== Báo cáo chuẩn đoán Vu Dong Script ===" }
	for _, r in ipairs(collectDiag()) do
		table.insert(lines, r[1] .. ": " .. r[2])
	end
	if #logLines > 0 then
		table.insert(lines, "--- Log gần đây ---")
		for _, l in ipairs(logLines) do table.insert(lines, l.text) end
	end
	copyText(table.concat(lines, "\n"), "Đã sao chép báo cáo chuẩn đoán")
end)

actionRow(diagCard, 6, "📍", "Sao Chép Vị Trí", "Chép", function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		setStatus("Chưa có nhân vật")
		return
	end
	local p = root.Position
	copyText(string.format("Vector3.new(%.2f, %.2f, %.2f)", p.X, p.Y, p.Z), "Đã sao chép vị trí")
end)

actionRow(diagCard, 7, "🎯", "Chép Đường Dẫn Vật", "Chép", function()
	if not (lastTarget and lastTarget.Parent) then
		setStatus("Hãy bấm vào một vật trong game trước")
		return
	end
	copyText(pathOf(lastTarget), "Đã sao chép đường dẫn: " .. lastTarget.Name)
end)

actionRow(diagCard, 8, "📡", "Quét Remote", "Quét", function()
	local found = {}
	for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
			table.insert(found, d.ClassName .. ": " .. d:GetFullName())
		end
	end
	addLog("Quét Remote: thấy " .. #found .. " remote trong ReplicatedStorage", Enum.MessageType.MessageInfo)
	for i = 1, math.min(#found, 12) do
		addLog(found[i], nil)
	end
	if #found > 12 then
		addLog("... còn " .. (#found - 12) .. " remote nữa (có trong bản sao chép)", nil)
	end
	if #found > 0 then
		copyText(table.concat(found, "\n"), "Đã sao chép " .. #found .. " remote")
	else
		setStatus("Không có remote nào trong ReplicatedStorage")
	end
end)

actionRow(diagCard, 9, "🧹", "Xóa Log", "Xóa", function()
	table.clear(logLines)
	renderLog()
	setStatus("Đã xóa log")
end)

----------------------------------------------------------------
-- QUÉT MAP (trang Cài Đặt): đọc thông tin + vị trí vật trong TOÀN BỘ map (workspace)
-- Dùng để viết script cho dễ: biết vật tên gì, loại gì, ở đâu, đường dẫn thế nào, bấm / nhặt được không...
-- Gói trong khối do ... end để không tốn thêm biến local cấp ngoài (Luau giới hạn 200).
-- Chỉnh SCAN_MAX / SCAN_PAGE / SCAN_CHEST ngay bên dưới nếu cần.
-- LƯU Ý: game bật StreamingEnabled thì vật ở xa (chưa tải) chưa quét được - đi lại gần rồi quét lại.
----------------------------------------------------------------
do
	local SCAN_MAX = 30000 -- tối đa số vật ghi nhận mỗi lần quét
	local SCAN_PAGE = 10 -- số vật hiện trong khung mỗi trang
	local SCAN_COPY_MAX = 60000 -- số ký tự tối đa MỖI LẦN chép (clipboard điện thoại không chứa nổi chuỗi quá lớn); chép tiếp bằng nút "Sao Chép Phần Tiếp" (Lưu File thì lưu đủ)
	local SCAN_MARKS = 80 -- số nhãn 3D tối đa (ưu tiên vật gần bạn nhất)
	local SCAN_CHEST = { "chest", "rương", "ruong" } -- viết thường; tên chứa từ này = loại "Rương"
	local SCAN_CHEST_IGNORE = { "plate", "armor", "armour" }
	local CATS = { "Tất Cả", "Model", "Part", "Tool", "Tương Tác", "NPC", "Rương", "Spawn/Ghế" }
	local SCAN_IDLE = 'Chưa quét. Bấm "Quét Toàn Bộ Map" để đọc mọi vật trong workspace: tên, loại, đường dẫn, vị trí, kích thước... (Bán Kính 0 = toàn map).'

	local scanCard = card(setCard.Parent, 3, "🗺️", "Quét Map", "Đọc & quét vị trí vật trong toàn bộ map", Color3.fromRGB(52, 211, 153))
	rainbowCard(scanCard)

	local all, view, marks = {}, {}, {} -- all = mọi vật đã quét, view = vật sau khi lọc, marks = nhãn 3D
	local summaryLines = {}
	local catFilter, radius, curPage, busy = "Tất Cả", 0, 1, false
	local scanLabel -- khung chữ kết quả (tạo ở dưới)
	local copier = { nextIdx = 1 } -- vị trí vật tiếp theo cần chép (chép từng phần)

	local function fmtV(v)
		return string.format("%.1f, %.1f, %.1f", v.X, v.Y, v.Z)
	end

	local function getRoot()
		local ch = player.Character
		return ch and ch:FindFirstChild("HumanoidRootPart")
	end

	local function isChest(name)
		local l = string.lower(name)
		for _, bad in ipairs(SCAN_CHEST_IGNORE) do
			if string.find(l, bad, 1, true) then return false end
		end
		for _, kw in ipairs(SCAN_CHEST) do
			if string.find(l, kw, 1, true) then return true end
		end
		return false
	end

	-- phân loại một đối tượng (nil = bỏ qua)
	local function classify(inst)
		if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") then return "Tương Tác" end
		if inst:IsA("Tool") then return "Tool" end
		if inst:IsA("Model") then
			if inst:FindFirstChildOfClass("Humanoid") then return "NPC" end
			if isChest(inst.Name) then return "Rương" end
			return "Model"
		end
		if inst:IsA("BasePart") then
			if inst:IsA("Terrain") then return nil end
			if inst:IsA("SpawnLocation") or inst:IsA("Seat") or inst:IsA("VehicleSeat") then return "Spawn/Ghế" end
			if isChest(inst.Name) then return "Rương" end
			return "Part"
		end
		return nil
	end

	-- vị trí của đối tượng (Prompt / Click lấy theo vật cha)
	local function posOf(inst)
		local ok, p = pcall(function()
			if inst:IsA("BasePart") then return inst.Position end
			if inst:IsA("Model") then return inst:GetPivot().Position end
			if inst:IsA("Tool") then
				local h = inst:FindFirstChild("Handle")
				if h and h:IsA("BasePart") then return h.Position end
			end
			local par = inst.Parent
			while par and par ~= workspace do
				if par:IsA("BasePart") then return par.Position end
				if par:IsA("Model") then return par:GetPivot().Position end
				par = par.Parent
			end
			return nil
		end)
		if ok then return p end
		return nil
	end

	-- thông tin thêm (tính khi cần hiển thị, không tính lúc quét cho nhẹ)
	local function extraOf(inst)
		local t = {}
		pcall(function()
			if inst:IsA("BasePart") then
				table.insert(t, "Size " .. fmtV(inst.Size))
				table.insert(t, inst.Anchored and "Anchored" or "Free")
				table.insert(t, inst.CanCollide and "CanCollide" or "NoCollide")
				if inst.Transparency >= 1 then table.insert(t, "vô hình") end
			elseif inst:IsA("Model") then
				local hum = inst:FindFirstChildOfClass("Humanoid")
				if hum then
					table.insert(t, string.format("Máu %.0f/%.0f", hum.Health, hum.MaxHealth))
					if Players:GetPlayerFromCharacter(inst) then table.insert(t, "người chơi") end
				end
				if inst.PrimaryPart then table.insert(t, "PrimaryPart=" .. inst.PrimaryPart.Name) end
				table.insert(t, #inst:GetChildren() .. " con")
			elseif inst:IsA("ProximityPrompt") then
				table.insert(t, string.format("ActionText=%q ObjectText=%q Hold=%.1fs Tầm=%.0f %s", inst.ActionText, inst.ObjectText,
					inst.HoldDuration, inst.MaxActivationDistance, inst.Enabled and "Bật" or "Tắt"))
			elseif inst:IsA("ClickDetector") then
				table.insert(t, string.format("Tầm=%.0f", inst.MaxActivationDistance))
			elseif inst:IsA("Tool") then
				table.insert(t, inst:FindFirstChild("Handle") and "có Handle" or "không Handle")
			end
		end)
		pcall(function()
			local n = 0
			for k, v in pairs(inst:GetAttributes()) do
				n += 1
				if n > 4 then break end
				table.insert(t, k .. "=" .. tostring(v))
			end
		end)
		return table.concat(t, " | ")
	end

	-- một dòng đầy đủ (dùng cho sao chép / lưu file / console)
	local function fullLine(i, e)
		local parts = {
			string.format("#%d [%s] %s", i, e.cat, e.cls),
			pathOf(e.inst),
			e.pos and string.format("Vector3.new(%.2f, %.2f, %.2f)", e.pos.X, e.pos.Y, e.pos.Z) or "không rõ vị trí",
		}
		if e.dist then table.insert(parts, string.format("cách %.1f stud", e.dist)) end
		local x = extraOf(e.inst)
		if x ~= "" then table.insert(parts, x) end
		return table.concat(parts, " | ")
	end

	local function buildReport(maxLines)
		local lines = { "=== Vu Dong Script - Quét Map (PlaceId " .. tostring(game.PlaceId) .. ") ===" }
		for _, s in ipairs(summaryLines) do table.insert(lines, s) end
		table.insert(lines, string.format("Bộ lọc: %s | Bán kính: %s | %d kết quả", catFilter,
			radius > 0 and (radius .. " stud") or "toàn map", #view))
		table.insert(lines, "--------------------------------------------")
		for i = 1, math.min(#view, maxLines) do
			table.insert(lines, fullLine(i, view[i]))
			if i % 1500 == 0 then task.wait() end
		end
		if #view > maxLines then
			table.insert(lines, "... còn " .. (#view - maxLines) .. " dòng nữa (dùng nút Lưu File để lấy đủ)")
		end
		return table.concat(lines, "\n")
	end

	-- chép từng phần: mỗi lần tối đa SCAN_COPY_MAX ký tự, bấm "Sao Chép Phần Tiếp" để chép phần sau
	function copier.run(reset)
		if #all == 0 then
			setStatus("Hãy quét map trước")
			return
		end
		if #view == 0 then
			setStatus("Không có kết quả khớp bộ lọc để chép")
			return
		end
		if reset then copier.nextIdx = 1 end
		local from = copier.nextIdx
		if from > #view then
			setStatus("Đã chép hết - bấm Sao Chép Kết Quả để chép lại từ đầu")
			return
		end
		local lines, bytes = {}, 0
		if from == 1 then
			table.insert(lines, "=== Vu Dong Script - Quét Map (PlaceId " .. tostring(game.PlaceId) .. ") ===")
			for _, s in ipairs(summaryLines) do table.insert(lines, s) end
			table.insert(lines, string.format("Bộ lọc: %s | Bán kính: %s | %d kết quả", catFilter,
				radius > 0 and (radius .. " stud") or "toàn map", #view))
			table.insert(lines, "--------------------------------------------")
			for _, s in ipairs(lines) do bytes += #s + 1 end
		end
		local i = from
		while i <= #view do
			local ln = fullLine(i, view[i])
			if bytes + #ln + 1 > SCAN_COPY_MAX and i > from then break end
			table.insert(lines, ln)
			bytes += #ln + 1
			i += 1
			if i % 1000 == 0 then task.wait() end
		end
		local last = i - 1
		local msg = string.format("Đã chép #%d-#%d / %d%s", from, last, #view,
			last < #view and " - bấm Sao Chép Phần Tiếp để chép tiếp" or " (hết)")
		if copyText(table.concat(lines, "\n"), msg) then
			copier.nextIdx = last + 1
		end
	end

	-- hiển thị kết quả trong khung chữ
	local function render()
		if not scanLabel then return end
		if #all == 0 then
			scanLabel.Text = esc(SCAN_IDLE)
			return
		end
		local hex = theme.accent2:ToHex()
		local out = {}
		for _, s in ipairs(summaryLines) do table.insert(out, esc(s)) end
		local totalPages = math.max(1, math.ceil(#view / SCAN_PAGE))
		curPage = math.clamp(curPage, 1, totalPages)
		table.insert(out, string.format('<font color="#%s">── Trang %d/%d · %d kết quả · lọc: %s · bán kính: %s ──</font>',
			hex, curPage, totalPages, #view, esc(catFilter), radius > 0 and (radius .. " stud") or "toàn map"))
		for i = (curPage - 1) * SCAN_PAGE + 1, math.min(#view, curPage * SCAN_PAGE) do
			local e = view[i]
			local where = e.pos and fmtV(e.pos) or "không rõ vị trí"
			local dist = e.dist and string.format(" · cách %.0f", e.dist) or ""
			table.insert(out, string.format('<font color="#%s">#%d [%s]</font> %s\n      %s%s',
				hex, i, esc(e.cat), esc(e.name), esc(where), dist))
		end
		if #view == 0 then table.insert(out, "(không có vật nào khớp bộ lọc)") end
		scanLabel.Text = table.concat(out, "\n")
	end

	-- lọc theo loại + bán kính, sắp xếp từ gần đến xa
	local function applyFilter()
		table.clear(view)
		copier.nextIdx = 1
		local root = getRoot()
		local rp = root and root.Position
		for _, e in ipairs(all) do
			if catFilter == "Tất Cả" or e.cat == catFilter then
				local d = (rp and e.pos) and (e.pos - rp).Magnitude or nil
				if radius <= 0 or (d and d <= radius) then
					e.dist = d
					table.insert(view, e)
				end
			end
		end
		table.sort(view, function(a, b)
			local da, db = a.dist or math.huge, b.dist or math.huge
			if da ~= db then return da < db end
			return a.name < b.name
		end)
	end

	-- nhãn 3D trong game: hiện tên + tọa độ trên các vật gần bạn nhất (xuyên tường)
	local function clearMarks()
		for _, g in ipairs(marks) do g:Destroy() end
		table.clear(marks)
	end

	local function adorneeOf(inst)
		if inst:IsA("BasePart") then return inst end
		if inst:IsA("Model") then return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true) end
		if inst:IsA("Tool") then
			local h = inst:FindFirstChild("Handle")
			if h and h:IsA("BasePart") then return h end
		end
		local par = inst.Parent
		while par and par ~= workspace do
			if par:IsA("BasePart") then return par end
			if par:IsA("Model") then return par.PrimaryPart or par:FindFirstChildWhichIsA("BasePart", true) end
			par = par.Parent
		end
		return nil
	end

	local function drawMarks()
		clearMarks()
		if not State["Hiện Nhãn Vị Trí"] then return end
		local gui = player:FindFirstChildOfClass("PlayerGui")
		if not gui then return end
		for i = 1, math.min(#view, SCAN_MARKS) do
			local e = view[i]
			local ok, part = pcall(adorneeOf, e.inst)
			if ok and part and part.Parent then
				local bb = Instance.new("BillboardGui")
				bb.Name = "VuDongMapMark"
				bb.Adornee = part
				bb.AlwaysOnTop = true
				bb.ResetOnSpawn = false
				bb.Size = UDim2.fromOffset(220, 46)
				bb.StudsOffset = Vector3.new(0, 2, 0)
				bb.MaxDistance = 2000
				local t = Instance.new("TextLabel")
				t.BackgroundTransparency = 1
				t.Size = UDim2.fromScale(1, 1)
				t.Font = Enum.Font.SourceSansBold
				t.TextSize = 14
				t.TextWrapped = true
				t.TextColor3 = Color3.fromRGB(110, 231, 183)
				t.TextStrokeTransparency = 0
				t.Text = string.format("#%d %s\n%s", i, e.name, e.pos and fmtV(e.pos) or "")
				t.Parent = bb
				bb.Parent = gui
				table.insert(marks, bb)
			end
		end
	end

	-- đổi bộ lọc / bán kính: gom lại, chờ 0.25s rồi mới tính (kéo thanh trượt không bị giật)
	local refreshToken = 0
	local function refreshSoon()
		refreshToken += 1
		local my = refreshToken
		task.delay(0.25, function()
			if my == refreshToken and #all > 0 then
				applyFilter()
				render()
				drawMarks()
			end
		end)
	end

	-- QUÉT TOÀN BỘ MAP
	local function runScan()
		if busy then
			setStatus("Đang quét, chờ chút...")
			return
		end
		busy = true
		setStatus("Đang quét map...")
		local t0 = os.clock()
		table.clear(all)

		-- bỏ qua phần thân bên trong nhân vật người chơi (cho đỡ rối), vẫn giữ chính nhân vật
		local skip = {}
		for _, p in ipairs(Players:GetPlayers()) do
			local ch = p.Character
			if ch then
				for _, d in ipairs(ch:GetDescendants()) do skip[d] = true end
			end
		end

		local counts, capped = {}, false
		local minP, maxP, sumP, nPos = nil, nil, Vector3.zero, 0
		local ok, err = pcall(function()
			local n = 0
			for _, inst in ipairs(workspace:GetDescendants()) do
				n += 1
				if n % 1500 == 0 then task.wait() end -- nhường khung hình để game không đứng
				if not skip[inst] then
					local cat = classify(inst)
					if cat then
						local pos = posOf(inst)
						table.insert(all, { inst = inst, name = inst.Name, cls = inst.ClassName, cat = cat, pos = pos })
						counts[cat] = (counts[cat] or 0) + 1
						if pos then
							nPos += 1
							sumP += pos
							minP = minP and Vector3.new(math.min(minP.X, pos.X), math.min(minP.Y, pos.Y), math.min(minP.Z, pos.Z)) or pos
							maxP = maxP and Vector3.new(math.max(maxP.X, pos.X), math.max(maxP.Y, pos.Y), math.max(maxP.Z, pos.Z)) or pos
						end
						if #all >= SCAN_MAX then
							capped = true
							break
						end
					end
				end
			end
		end)
		busy = false
		if not ok then
			setStatus("Lỗi quét map: " .. tostring(err))
			addLog("Lỗi quét map: " .. tostring(err), Enum.MessageType.MessageError)
			return
		end

		table.clear(summaryLines)
		table.insert(summaryLines, string.format("Đã quét %d vật trong workspace (%.1f giây)", #all, os.clock() - t0))
		local cs = {}
		for _, name in ipairs(CATS) do
			if counts[name] then table.insert(cs, name .. " " .. counts[name]) end
		end
		table.insert(summaryLines, #cs > 0 and table.concat(cs, " · ") or "(không thấy vật nào)")
		if minP and maxP then
			table.insert(summaryLines, string.format("Khung map: X %.0f→%.0f | Y %.0f→%.0f | Z %.0f→%.0f",
				minP.X, maxP.X, minP.Y, maxP.Y, minP.Z, maxP.Z))
			local c = sumP / nPos
			table.insert(summaryLines, string.format("Tâm trung bình: %s", fmtV(c)))
		end
		local root = getRoot()
		if root then table.insert(summaryLines, "Vị trí bạn lúc quét: " .. fmtV(root.Position)) end
		if workspace.StreamingEnabled then
			table.insert(summaryLines, "⚠ Game bật StreamingEnabled: vật ở xa chưa tải sẽ chưa quét được")
		end
		if capped then
			table.insert(summaryLines, "⚠ Chạm giới hạn " .. SCAN_MAX .. " vật - tăng SCAN_MAX nếu cần quét hết")
		end

		curPage = 1
		applyFilter()
		render()
		drawMarks()
		addLog(summaryLines[1], Enum.MessageType.MessageInfo)
		setStatus("Quét xong: " .. #all .. " vật")
	end

	-- giao diện: mỗi hàng một chức năng
	actionRow(scanCard, 1, "🗺️", "Quét Toàn Bộ Map", "Quét", runScan)

	dropdown(scanCard, 2, "🔎", "Lọc Loại Vật", CATS, "Tất Cả", function(name)
		catFilter = name
		curPage = 1
		refreshSoon()
		setStatus("Lọc: " .. name)
	end)

	slider(scanCard, 3, "📏", "Bán Kính", 0, 2000, 0, function(v)
		radius = v
		curPage = 1
		refreshSoon()
	end)

	scanLabel = textPanel(scanCard, 4)
	scanLabel.Text = esc(SCAN_IDLE)

	actionRow(scanCard, 5, "◀️", "Trang Trước", "◀", function()
		local totalPages = math.max(1, math.ceil(#view / SCAN_PAGE))
		curPage = curPage - 1
		if curPage < 1 then curPage = totalPages end
		render()
	end)

	actionRow(scanCard, 6, "▶️", "Trang Sau", "▶", function()
		local totalPages = math.max(1, math.ceil(#view / SCAN_PAGE))
		curPage = curPage + 1
		if curPage > totalPages then curPage = 1 end
		render()
	end)

	toggle(scanCard, 7, "🏷️", "Hiện Nhãn Vị Trí", false, "Cài Đặt")
	Callbacks["Hiện Nhãn Vị Trí"] = function(on)
		if on then drawMarks() else clearMarks() end
	end

	actionRow(scanCard, 8, "📋", "Sao Chép Kết Quả", "Chép", function()
		copier.run(true)
	end)

	actionRow(scanCard, 9, "⏭️", "Sao Chép Phần Tiếp", "Tiếp", function()
		copier.run(false)
	end)

	actionRow(scanCard, 10, "💾", "Lưu File .txt", "Lưu", function()
		if #all == 0 then
			setStatus("Hãy quét map trước")
			return
		end
		local fname = "VuDong_MapScan_" .. tostring(game.PlaceId) .. ".txt"
		if pcall(writefile, fname, buildReport(math.huge)) then
			setStatus("Đã lưu " .. #view .. " dòng vào file " .. fname)
			addLog("Đã lưu quét map: " .. fname, Enum.MessageType.MessageInfo)
		else
			setStatus("Executor không hỗ trợ writefile - dùng nút Sao Chép")
		end
	end)

	actionRow(scanCard, 11, "🎯", "Chép Vật Gần Nhất", "Chép", function()
		local e = view[1]
		if not e then
			setStatus("Chưa có kết quả - hãy quét map trước")
			return
		end
		copyText(fullLine(1, e), "Đã sao chép vật gần nhất: " .. e.name)
	end)

	actionRow(scanCard, 12, "🖨️", "In Ra Console", "In", function()
		if #view == 0 then
			setStatus("Chưa có kết quả - hãy quét map trước")
			return
		end
		local n = math.min(#view, 300)
		print("=== Vu Dong Script - Quét Map: " .. #view .. " kết quả (in " .. n .. " dòng đầu) ===")
		for i = 1, n do print(fullLine(i, view[i])) end
		setStatus("Đã in " .. n .. " dòng ra console")
	end)

	actionRow(scanCard, 13, "🧹", "Xóa Kết Quả Quét", "Xóa", function()
		table.clear(all)
		table.clear(view)
		table.clear(summaryLines)
		clearMarks()
		curPage = 1
		render()
		setStatus("Đã xóa kết quả quét")
	end)
end -- hết khối Quét Map

----------------------------------------------------------------
-- QUÉT VẬT PHẨM (trang Cài Đặt): tìm & liệt kê các VẬT PHẨM trong game
-- Gồm: vật nhặt được (ProximityPrompt / ClickDetector / chạm TouchInterest), Tool rơi trong map,
-- vật có tên giống vật phẩm (coin, gem, fruit, potion...), đồ đang có trong Túi Đồ, Tool / vật phẩm trong ReplicatedStorage.
-- Muốn thêm / bớt từ khóa: sửa ITEM_WORDS / PICK_WORDS bên dưới (viết thường).
-- Gói trong khối do ... end để không tốn thêm biến local cấp ngoài (Luau giới hạn 200).
-- LƯU Ý: game bật StreamingEnabled thì vật ở xa (chưa tải) chưa quét được - đi lại gần rồi quét lại.
----------------------------------------------------------------
do
	local ITEM_MAX = 20000 -- tối đa số mục ghi nhận mỗi lần quét
	local ITEM_PAGE = 10 -- số mục hiện trong khung mỗi trang
	local ITEM_COPY_MAX = 60000 -- số ký tự tối đa MỖI LẦN chép (chép tiếp bằng nút "Sao Chép Phần Tiếp")
	local ITEM_MARKS = 80 -- số nhãn 3D tối đa (ưu tiên vật gần bạn nhất)
	-- tên chứa từ này (viết thường) = coi là vật phẩm
	local ITEM_WORDS = {
		"coin", "gem", "cash", "money", "gold", "diamond", "crystal", "orb", "fruit", "apple", "egg", "potion",
		"loot", "drop", "item", "pickup", "collect", "reward", "gift", "token", "ticket", "shard", "essence",
		"scroll", "weapon", "sword", "seed", "relic", "rune", "tiền", "vàng", "kim cương", "vật phẩm", "vat pham", "trái", "quả",
	}
	-- chữ trên nút tương tác (ActionText) hoặc tên chứa từ này = nhặt / lấy được
	local PICK_WORDS = { "pick", "collect", "take", "grab", "loot", "claim", "harvest", "gather", "nhặt", "nhat", "lấy", "thu thập", "hái" }
	local ITEM_IGNORE = { "plate", "armor", "armour" } -- tên chứa từ này thì KHÔNG tính là vật phẩm
	local ICATS = { "Tất Cả", "Có Thể Nhặt", "Tool", "Chạm", "Tương Tác Khác", "Theo Tên", "Túi Đồ", "Kho Game" }
	local PRI = { ["Có Thể Nhặt"] = 1, ["Tool"] = 2, ["Chạm"] = 3, ["Tương Tác Khác"] = 4, ["Theo Tên"] = 5 } -- số nhỏ = ưu tiên
	local ITEM_IDLE = 'Chưa quét. Bấm "Quét Vật Phẩm" để tìm: vật nhặt được (Prompt / Click / chạm), Tool rơi trong map, vật có tên giống vật phẩm, đồ trong Túi Đồ và kho game. (Bán Kính 0 = toàn map).'

	local itemCard = card(setCard.Parent, 4, "🎒", "Quét Vật Phẩm", "Tìm vật nhặt được, Tool, vật phẩm trong map & túi đồ", Color3.fromRGB(251, 191, 36))
	rainbowCard(itemCard)

	-- all = mọi mục đã quét, view = sau khi lọc, owners = vật chủ đã ghi nhận (chống trùng), sum = dòng tóm tắt
	local S = { all = {}, view = {}, marks = {}, owners = {}, sum = {}, cat = "Tất Cả", radius = 0, page = 1, busy = false, scanned = false, copyNext = 1, token = 0 }
	local itemLabel -- khung chữ kết quả (tạo ở dưới)

	local function fmtV(v)
		return string.format("%.1f, %.1f, %.1f", v.X, v.Y, v.Z)
	end

	local function getRoot()
		local ch = player.Character
		return ch and ch:FindFirstChild("HumanoidRootPart")
	end

	local function hasWord(s, list, useIgnore)
		if useIgnore then
			for _, bad in ipairs(ITEM_IGNORE) do
				if string.find(s, bad, 1, true) then return false end
			end
		end
		for _, kw in ipairs(list) do
			if string.find(s, kw, 1, true) then return true end
		end
		return false
	end

	-- vị trí của vật chủ
	local function posOf(o)
		local ok, p = pcall(function()
			if o:IsA("BasePart") then return o.Position end
			if o:IsA("Model") then return o:GetPivot().Position end
			if o:IsA("Tool") then
				local h = o:FindFirstChild("Handle")
				if not (h and h:IsA("BasePart")) then h = o:FindFirstChildWhichIsA("BasePart", true) end
				if h then return h.Position end
			end
			return nil
		end)
		if ok then return p end
		return nil
	end

	-- tên hiển thị: "Model/Part" nếu nằm trong model, ngược lại chỉ tên
	local function dispName(o)
		local p = o.Parent
		if p and p ~= workspace and p:IsA("Model") then
			return p.Name .. "/" .. o.Name
		end
		return o.Name
	end

	-- xét một đối tượng trong workspace, nếu là vật phẩm thì ghi vào S.all
	local function consider(inst)
		local cat, owner
		if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") or inst:IsA("TouchTransmitter") then
			owner = inst.Parent
			if owner and owner:IsA("Attachment") then owner = owner.Parent end
			if not owner then return end
			if inst:IsA("TouchTransmitter") and not owner:IsA("BasePart") then return end
			if owner.Parent and owner.Parent:IsA("Tool") then owner = owner.Parent end
			if owner.Parent and S.owners[owner.Parent] then owner = owner.Parent end -- phần của vật đã ghi nhận
			local txt = string.lower(owner.Name)
			if owner.Parent and owner.Parent ~= workspace then txt = txt .. " " .. string.lower(owner.Parent.Name) end
			if inst:IsA("ProximityPrompt") then
				txt = txt .. " " .. string.lower(inst.ActionText .. " " .. inst.ObjectText)
			end
			if hasWord(txt, PICK_WORDS, false) or hasWord(txt, ITEM_WORDS, true) then
				cat = "Có Thể Nhặt"
			elseif inst:IsA("TouchTransmitter") then
				cat = "Chạm"
			else
				cat = "Tương Tác Khác"
			end
		elseif inst:IsA("Tool") then
			cat, owner = "Tool", inst
		elseif inst:IsA("Model") or (inst:IsA("BasePart") and not inst:IsA("Terrain")) then
			if S.owners[inst.Parent] then return end -- phần của vật đã ghi nhận
			if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then return end -- bỏ NPC / người chơi
			if not hasWord(string.lower(inst.Name), ITEM_WORDS, true) then return end
			cat, owner = "Theo Tên", inst
		else
			return
		end

		local old = S.owners[owner]
		if old then
			if PRI[cat] < PRI[old.cat] then
				old.cat, old.inst, old.cls = cat, inst, inst.ClassName
			end
			return
		end
		local e = { inst = inst, owner = owner, name = dispName(owner), cls = inst.ClassName, cat = cat, pos = posOf(owner) }
		S.owners[owner] = e
		table.insert(S.all, e)
	end

	-- thông tin thêm (tính khi cần hiển thị)
	local function extraOf(e)
		local t = {}
		pcall(function()
			local i, o = e.inst, e.owner
			if i:IsA("ProximityPrompt") then
				table.insert(t, string.format("Prompt ActionText=%q ObjectText=%q Hold=%.1fs Tầm=%.0f %s", i.ActionText, i.ObjectText,
					i.HoldDuration, i.MaxActivationDistance, i.Enabled and "Bật" or "Tắt"))
			elseif i:IsA("ClickDetector") then
				table.insert(t, string.format("ClickDetector Tầm=%.0f", i.MaxActivationDistance))
			elseif i:IsA("TouchTransmitter") then
				table.insert(t, "TouchInterest (chạm vào để nhặt / kích hoạt)")
			end
			if o:IsA("Tool") then
				table.insert(t, o:FindFirstChild("Handle") and "có Handle" or "không Handle")
				table.insert(t, o.CanBeDropped and "thả được" or "không thả")
				if o.ToolTip ~= "" then table.insert(t, "ToolTip=" .. o.ToolTip) end
				table.insert(t, "Cha=" .. (o.Parent and o.Parent.Name or "?"))
			elseif o:IsA("BasePart") then
				table.insert(t, "Size " .. fmtV(o.Size))
				table.insert(t, o.Anchored and "Anchored" or "Free")
				if o.Transparency >= 1 then table.insert(t, "vô hình") end
			elseif o:IsA("Model") then
				table.insert(t, #o:GetChildren() .. " con")
			end
		end)
		pcall(function()
			local n = 0
			for k, v in pairs(e.owner:GetAttributes()) do
				n += 1
				if n > 4 then break end
				table.insert(t, k .. "=" .. tostring(v))
			end
		end)
		return table.concat(t, " | ")
	end

	-- một dòng đầy đủ (dùng cho sao chép / lưu file / console)
	local function fullLine(i, e)
		local parts = {
			string.format("#%d [%s] %s | %s", i, e.cat, e.name, e.cls),
			pathOf(e.inst),
			e.pos and string.format("Vector3.new(%.2f, %.2f, %.2f)", e.pos.X, e.pos.Y, e.pos.Z) or "không rõ vị trí",
		}
		if e.dist then table.insert(parts, string.format("cách %.1f stud", e.dist)) end
		local x = extraOf(e)
		if x ~= "" then table.insert(parts, x) end
		return table.concat(parts, " | ")
	end

	local function headerLines()
		local lines = { "=== Vu Dong Script - Quét Vật Phẩm (PlaceId " .. tostring(game.PlaceId) .. ") ===" }
		for _, s in ipairs(S.sum) do table.insert(lines, s) end
		table.insert(lines, string.format("Bộ lọc: %s | Bán kính: %s | %d kết quả", S.cat,
			S.radius > 0 and (S.radius .. " stud") or "toàn map", #S.view))
		table.insert(lines, "--------------------------------------------")
		return lines
	end

	-- báo cáo đầy đủ (dùng cho Lưu File)
	local function buildReport()
		local lines = headerLines()
		for i = 1, #S.view do
			table.insert(lines, fullLine(i, S.view[i]))
			if i % 1500 == 0 then task.wait() end
		end
		return table.concat(lines, "\n")
	end

	-- hiển thị kết quả trong khung chữ
	local function render()
		if not itemLabel then return end
		if not S.scanned then
			itemLabel.Text = esc(ITEM_IDLE)
			return
		end
		local view = S.view
		local hex = theme.accent2:ToHex()
		local out = {}
		for _, s in ipairs(S.sum) do table.insert(out, esc(s)) end
		local totalPages = math.max(1, math.ceil(#view / ITEM_PAGE))
		S.page = math.clamp(S.page, 1, totalPages)
		table.insert(out, string.format('<font color="#%s">── Trang %d/%d · %d kết quả · lọc: %s · bán kính: %s ──</font>',
			hex, S.page, totalPages, #view, esc(S.cat), S.radius > 0 and (S.radius .. " stud") or "toàn map"))
		for i = (S.page - 1) * ITEM_PAGE + 1, math.min(#view, S.page * ITEM_PAGE) do
			local e = view[i]
			local where = e.pos and fmtV(e.pos) or "không rõ vị trí"
			local dist = e.dist and string.format(" · cách %.0f", e.dist) or ""
			table.insert(out, string.format('<font color="#%s">#%d [%s]</font> %s\n      %s%s · %s',
				hex, i, esc(e.cat), esc(e.name), esc(where), dist, esc(e.cls)))
		end
		if #view == 0 then table.insert(out, "(không có vật phẩm nào khớp bộ lọc)") end
		itemLabel.Text = table.concat(out, "\n")
	end

	-- lọc theo loại + bán kính, sắp xếp từ gần đến xa
	local function applyFilter()
		local view = S.view
		table.clear(view)
		S.copyNext = 1
		local root = getRoot()
		local rp = root and root.Position
		for _, e in ipairs(S.all) do
			if S.cat == "Tất Cả" or e.cat == S.cat then
				local d = (rp and e.pos) and (e.pos - rp).Magnitude or nil
				e.dist = d
				if S.radius <= 0 or (d and d <= S.radius) then
					table.insert(view, e)
				end
			end
		end
		table.sort(view, function(a, b)
			local da, db = a.dist or math.huge, b.dist or math.huge
			if da ~= db then return da < db end
			return a.name < b.name
		end)
	end

	-- nhãn 3D trong game: hiện tên + tọa độ trên các vật phẩm gần bạn nhất (xuyên tường)
	local function clearMarks()
		for _, g in ipairs(S.marks) do g:Destroy() end
		table.clear(S.marks)
	end

	local function adorneeOf(o)
		if o:IsA("BasePart") then return o end
		if o:IsA("Model") then return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true) end
		if o:IsA("Tool") then
			local h = o:FindFirstChild("Handle")
			if h and h:IsA("BasePart") then return h end
			return o:FindFirstChildWhichIsA("BasePart", true)
		end
		return nil
	end

	local function drawMarks()
		clearMarks()
		if not State["Hiện Nhãn Vật Phẩm"] then return end
		local gui = player:FindFirstChildOfClass("PlayerGui")
		if not gui then return end
		local n = 0
		for i = 1, #S.view do
			if n >= ITEM_MARKS then break end
			local e = S.view[i]
			if e.pos then
				local ok, part = pcall(adorneeOf, e.owner)
				if ok and part and part:IsDescendantOf(workspace) then
					n += 1
					local bb = Instance.new("BillboardGui")
					bb.Name = "VuDongItemMark"
					bb.Adornee = part
					bb.AlwaysOnTop = true
					bb.ResetOnSpawn = false
					bb.Size = UDim2.fromOffset(220, 46)
					bb.StudsOffset = Vector3.new(0, 2, 0)
					bb.MaxDistance = 2000
					local t = Instance.new("TextLabel")
					t.BackgroundTransparency = 1
					t.Size = UDim2.fromScale(1, 1)
					t.Font = Enum.Font.SourceSansBold
					t.TextSize = 14
					t.TextWrapped = true
					t.TextColor3 = Color3.fromRGB(251, 191, 36)
					t.TextStrokeTransparency = 0
					t.Text = string.format("#%d %s\n%s", i, e.name, fmtV(e.pos))
					t.Parent = bb
					bb.Parent = gui
					table.insert(S.marks, bb)
				end
			end
		end
	end

	-- đổi bộ lọc / bán kính: gom lại, chờ 0.25s rồi mới tính (kéo thanh trượt không bị giật)
	local function refreshSoon()
		S.token += 1
		local my = S.token
		task.delay(0.25, function()
			if my == S.token and S.scanned then
				applyFilter()
				render()
				drawMarks()
			end
		end)
	end

	-- QUÉT VẬT PHẨM
	local function runScan()
		if S.busy then
			setStatus("Đang quét, chờ chút...")
			return
		end
		S.busy = true
		setStatus("Đang quét vật phẩm...")
		local t0 = os.clock()
		table.clear(S.all)
		table.clear(S.owners)

		-- bỏ qua phần thân bên trong nhân vật người chơi (đồ đang cầm đã có ở mục Túi Đồ)
		local skip = {}
		for _, p in ipairs(Players:GetPlayers()) do
			local ch = p.Character
			if ch then
				for _, d in ipairs(ch:GetDescendants()) do skip[d] = true end
			end
		end

		local capped = false
		local ok, err = pcall(function()
			local n = 0
			for _, inst in ipairs(workspace:GetDescendants()) do
				n += 1
				if n % 1500 == 0 then task.wait() end -- nhường khung hình để game không đứng
				if not skip[inst] then
					pcall(consider, inst)
					if #S.all >= ITEM_MAX then
						capped = true
						break
					end
				end
			end

			-- mục không có vị trí trong map: đồ của bạn + kho game
			local function addPlain(o, cat)
				table.insert(S.all, { inst = o, owner = o, name = o.Name, cls = o.ClassName, cat = cat, pos = nil })
			end
			local bp = player:FindFirstChildOfClass("Backpack")
			if bp then
				for _, t in ipairs(bp:GetChildren()) do
					if t:IsA("Tool") then addPlain(t, "Túi Đồ") end
				end
			end
			local ch = player.Character
			if ch then
				for _, t in ipairs(ch:GetChildren()) do
					if t:IsA("Tool") then addPlain(t, "Túi Đồ") end
				end
			end
			local m = 0
			for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
				m += 1
				if m % 1500 == 0 then task.wait() end
				if #S.all >= ITEM_MAX then
					capped = true
					break
				end
				if d:IsA("Tool") then
					addPlain(d, "Kho Game")
				elseif (d:IsA("Model") or d:IsA("BasePart") or d:IsA("Folder") or d:IsA("ModuleScript"))
					and hasWord(string.lower(d.Name), ITEM_WORDS, true) then
					addPlain(d, "Kho Game")
				end
			end
		end)
		S.busy = false
		table.clear(S.owners)
		if not ok then
			setStatus("Lỗi quét vật phẩm: " .. tostring(err))
			addLog("Lỗi quét vật phẩm: " .. tostring(err), Enum.MessageType.MessageError)
			return
		end

		local counts = {}
		for _, e in ipairs(S.all) do counts[e.cat] = (counts[e.cat] or 0) + 1 end
		table.clear(S.sum)
		table.insert(S.sum, string.format("Đã quét %d vật phẩm (%.1f giây)", #S.all, os.clock() - t0))
		local cs = {}
		for _, name in ipairs(ICATS) do
			if counts[name] then table.insert(cs, name .. " " .. counts[name]) end
		end
		table.insert(S.sum, #cs > 0 and table.concat(cs, " · ") or "(không thấy vật phẩm nào)")
		local root = getRoot()
		if root then table.insert(S.sum, "Vị trí bạn lúc quét: " .. fmtV(root.Position)) end
		if workspace.StreamingEnabled then
			table.insert(S.sum, "⚠ Game bật StreamingEnabled: vật ở xa chưa tải sẽ chưa quét được")
		end
		if capped then
			table.insert(S.sum, "⚠ Chạm giới hạn " .. ITEM_MAX .. " mục - tăng ITEM_MAX nếu cần quét hết")
		end

		S.scanned = true
		S.page = 1
		applyFilter()
		render()
		drawMarks()
		addLog(S.sum[1], Enum.MessageType.MessageInfo)
		setStatus("Quét xong: " .. #S.all .. " vật phẩm")
	end

	-- chép từng phần: mỗi lần tối đa ITEM_COPY_MAX ký tự, bấm "Sao Chép Phần Tiếp" để chép phần sau
	local function copyChunk(reset)
		local view = S.view
		if not S.scanned then
			setStatus("Hãy quét vật phẩm trước")
			return
		end
		if #view == 0 then
			setStatus("Không có kết quả khớp bộ lọc để chép")
			return
		end
		if reset then S.copyNext = 1 end
		local from = S.copyNext
		if from > #view then
			setStatus("Đã chép hết - bấm Sao Chép Kết Quả để chép lại từ đầu")
			return
		end
		local lines, bytes = {}, 0
		if from == 1 then
			lines = headerLines()
			for _, s in ipairs(lines) do bytes += #s + 1 end
		end
		local i = from
		while i <= #view do
			local ln = fullLine(i, view[i])
			if bytes + #ln + 1 > ITEM_COPY_MAX and i > from then break end
			table.insert(lines, ln)
			bytes += #ln + 1
			i += 1
			if i % 1000 == 0 then task.wait() end
		end
		local last = i - 1
		local msg = string.format("Đã chép #%d-#%d / %d%s", from, last, #view,
			last < #view and " - bấm Sao Chép Phần Tiếp để chép tiếp" or " (hết)")
		if copyText(table.concat(lines, "\n"), msg) then
			S.copyNext = last + 1
		end
	end

	-- giao diện: mỗi hàng một chức năng
	actionRow(itemCard, 1, "🎒", "Quét Vật Phẩm", "Quét", runScan)

	dropdown(itemCard, 2, "🔎", "Lọc Loại Vật Phẩm", ICATS, "Tất Cả", function(name)
		S.cat = name
		S.page = 1
		refreshSoon()
		setStatus("Lọc: " .. name)
	end)

	slider(itemCard, 3, "📏", "Bán Kính", 0, 2000, 0, function(v)
		S.radius = v
		S.page = 1
		refreshSoon()
	end)

	itemLabel = textPanel(itemCard, 4)
	itemLabel.Text = esc(ITEM_IDLE)

	actionRow(itemCard, 5, "◀️", "Trang Trước", "◀", function()
		local totalPages = math.max(1, math.ceil(#S.view / ITEM_PAGE))
		S.page = S.page - 1
		if S.page < 1 then S.page = totalPages end
		render()
	end)

	actionRow(itemCard, 6, "▶️", "Trang Sau", "▶", function()
		local totalPages = math.max(1, math.ceil(#S.view / ITEM_PAGE))
		S.page = S.page + 1
		if S.page > totalPages then S.page = 1 end
		render()
	end)

	toggle(itemCard, 7, "🏷️", "Hiện Nhãn Vật Phẩm", false, "Cài Đặt")
	Callbacks["Hiện Nhãn Vật Phẩm"] = function(on)
		if on then drawMarks() else clearMarks() end
	end

	actionRow(itemCard, 8, "📋", "Sao Chép Kết Quả", "Chép", function()
		copyChunk(true)
	end)

	actionRow(itemCard, 9, "⏭️", "Sao Chép Phần Tiếp", "Tiếp", function()
		copyChunk(false)
	end)

	actionRow(itemCard, 10, "💾", "Lưu File .txt", "Lưu", function()
		if not S.scanned then
			setStatus("Hãy quét vật phẩm trước")
			return
		end
		local fname = "VuDong_ItemScan_" .. tostring(game.PlaceId) .. ".txt"
		if pcall(writefile, fname, buildReport()) then
			setStatus("Đã lưu " .. #S.view .. " dòng vào file " .. fname)
			addLog("Đã lưu quét vật phẩm: " .. fname, Enum.MessageType.MessageInfo)
		else
			setStatus("Executor không hỗ trợ writefile - dùng nút Sao Chép")
		end
	end)

	actionRow(itemCard, 11, "🎯", "Chép Vật Phẩm Gần Nhất", "Chép", function()
		local e = S.view[1]
		if not e then
			setStatus("Chưa có kết quả - hãy quét vật phẩm trước")
			return
		end
		copyText(fullLine(1, e), "Đã sao chép vật phẩm gần nhất: " .. e.name)
	end)

	actionRow(itemCard, 12, "🖨️", "In Ra Console", "In", function()
		if #S.view == 0 then
			setStatus("Chưa có kết quả - hãy quét vật phẩm trước")
			return
		end
		local n = math.min(#S.view, 300)
		print("=== Vu Dong Script - Quét Vật Phẩm: " .. #S.view .. " kết quả (in " .. n .. " dòng đầu) ===")
		for i = 1, n do print(fullLine(i, S.view[i])) end
		setStatus("Đã in " .. n .. " dòng ra console")
	end)

	actionRow(itemCard, 13, "🧹", "Xóa Kết Quả Quét", "Xóa", function()
		table.clear(S.all)
		table.clear(S.view)
		table.clear(S.sum)
		S.scanned = false
		S.copyNext = 1
		clearMarks()
		S.page = 1
		render()
		setStatus("Đã xóa kết quả quét vật phẩm")
	end)
end -- hết khối Quét Vật Phẩm

-- Tab: Thông Tin
local homePage = newPage("Thông Tin")

local function rightLabel(r, text)
	local l = label(r, {
		Text = text or "", TextSize = 27, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -32, 0.5, 0), Size = UDim2.fromOffset(340, ROW_H),
	})
	themed(function() l.TextColor3 = theme.accent2 end)
	return l
end

-- Thẻ Thông Tin (trang Thông Tin)
local infoCard = card(homePage, 1, "ℹ️", "Thông Tin", "Script được phát triển bởi Vu Dong", Color3.fromRGB(59, 155, 255))
-- Danh sách phần tử đổi màu 7 sắc nhấp nháy (chạy ở cuối phần Thông Tin)
local blinkTargets = {}
local function blink(inst, prop)
	table.insert(blinkTargets, { inst, prop })
end
do
	local cardStroke = infoCard:FindFirstChildOfClass("UIStroke")
	if cardStroke then blink(cardStroke, "Color") end
	for _, d in ipairs(infoCard:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text == "Thông Tin" then blink(d, "TextColor3") end
	end
end
local box = new("Frame", {
	BackgroundColor3 = Color3.fromRGB(8, 18, 48), LayoutOrder = 1,
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
}, infoCard)
corner(box, 26)
local boxStroke = stroke(box, theme.accent, 3, 0.2)
themed(function() boxStroke.Color = theme.accent end)
blink(boxStroke, "Color")
pad(box, 28, 28, 28, 28)
list(box, 12)
blink(label(box, { Text = "👑  Vu Dong Script", TextSize = 30, Font = F_BOLD, LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 108) }), "TextColor3")
for i, t in ipairs({ "Hoàn toàn miễn phí", "Không cần Key", "An toàn - Ổn định", "Cập nhật thường xuyên" }) do
	blink(label(box, { Text = "✅  " .. t, TextSize = 25, TextColor3 = Color3.fromRGB(205, 217, 245), LayoutOrder = i, Size = UDim2.new(1, 0, 0, 90) }), "TextColor3")
end
-- mở kênh Telegram: thử mở trình duyệt + sao chép link (tùy môi trường chạy),
-- nếu không được thì vẫn hiện link trên thanh trạng thái để người chơi tự vào
local function openChannel()
	local copied = pcall(setclipboard, TELEGRAM_URL)
	pcall(function() GuiService:OpenBrowserWindow(TELEGRAM_URL) end)
	if copied then
		setStatus("Đã sao chép link kênh: " .. TELEGRAM_SHORT)
	else
		setStatus("Kênh Telegram: " .. TELEGRAM_SHORT)
	end
end

local tgRow = row(box, 5, "✈", "Telegram: " .. TELEGRAM_SHORT, 220)
blink(rightLabel(tgRow, "Mở  ›"), "TextColor3")
new("TextButton", { Text = "", BackgroundTransparency = 1, ZIndex = 5, Size = UDim2.fromScale(1, 1) }, tgRow)
	.Activated:Connect(openChannel)

-- TikTok
local function openTikTok()
	local copied = pcall(setclipboard, TIKTOK_URL)
	pcall(function() GuiService:OpenBrowserWindow(TIKTOK_URL) end)
	if copied then
		setStatus("Đã sao chép link TikTok: " .. TIKTOK_SHORT)
	else
		setStatus("TikTok: " .. TIKTOK_SHORT)
	end
end

local ttRow = row(box, 6, "🎵", TIKTOK_SHORT, 220)
blink(rightLabel(ttRow, "Mở  ›"), "TextColor3")
new("TextButton", { Text = "", BackgroundTransparency = 1, ZIndex = 5, Size = UDim2.fromScale(1, 1) }, ttRow)
	.Activated:Connect(openTikTok)

-- Ủng hộ: bấm để sao chép số tài khoản
blink(label(box, { Text = "💖  Ủng hộ mình nhé!", TextSize = 25, Font = F_BOLD, TextColor3 = Color3.fromRGB(205, 217, 245), LayoutOrder = 7, Size = UDim2.new(1, 0, 0, 90) }), "TextColor3")

local bankRow = row(box, 8, "🏦", BANK_NAME .. " " .. BANK_NUMBER, 220)
blink(rightLabel(bankRow, "Chép  ›"), "TextColor3")
new("TextButton", { Text = "", BackgroundTransparency = 1, ZIndex = 5, Size = UDim2.fromScale(1, 1) }, bankRow)
	.Activated:Connect(function()
		local copied = pcall(setclipboard, BANK_NUMBER)
		if copied then
			setStatus("Đã sao chép STK " .. BANK_NAME .. ": " .. BANK_NUMBER)
		else
			setStatus("STK " .. BANK_NAME .. ": " .. BANK_NUMBER)
		end
	end)

local cta = new("TextButton", {
	Text = "✈  Ủng hộ kênh để có thêm script hay nhé!", TextSize = ts(23), Font = F_BOLD, TextColor3 = Color3.new(1, 1, 1),
	TextWrapped = true, LayoutOrder = 9, Size = UDim2.new(1, 0, 0, 150),
}, box)
corner(cta, 75)
themed(function() cta.BackgroundColor3 = theme.accent end) -- màu ban đầu, sau đó nhấp nháy ghi đè
cta.TextStrokeTransparency = 0.35 -- viền chữ đen để dễ đọc trên cả màu vàng
blink(cta, "BackgroundColor3")
cta.Activated:Connect(function()
	openChannel()
	local cb = Callbacks["Support"]
	if cb then task.spawn(cb) end
end)

-- 7 màu nhấp nháy trong trang Thông Tin (đỏ, cam, vàng, lục, lam, chàm, tím)
-- Mỗi phần tử lệch nhau 1 màu nên tạo hiệu ứng cầu vồng chạy. Chỉ chạy khi đang xem trang này.
local BLINK_COLORS = {
	Color3.fromRGB(255, 140, 150), -- đỏ hồng
	Color3.fromRGB(255, 190, 130), -- cam
	Color3.fromRGB(255, 236, 150), -- vàng
	Color3.fromRGB(150, 235, 180), -- lục
	Color3.fromRGB(140, 215, 255), -- lam
	Color3.fromRGB(170, 180, 255), -- chàm
	Color3.fromRGB(215, 170, 255), -- tím
}
local BLINK_STEP = 0.35 -- giây giữa mỗi lần đổi màu (nhỏ hơn = nháy nhanh hơn)
task.spawn(function()
	local step = 0
	while infoCard.Parent do
		if main.Visible and homePage.Visible then
			step += 1
			for i, t in ipairs(blinkTargets) do
				local inst, prop = t[1], t[2]
				if inst.Parent then
					TweenService:Create(inst, TweenInfo.new(BLINK_STEP * 0.6), { [prop] = BLINK_COLORS[(step + i) % #BLINK_COLORS + 1] }):Play()
				end
			end
		end
		task.wait(BLINK_STEP)
	end
end)

----------------------------------------------------------------
-- Thanh bên (điều hướng): bấm tab nào hiện trang của tab đó
----------------------------------------------------------------
local side = new("Frame", {
	BackgroundColor3 = Color3.fromRGB(8, 16, 40), BackgroundTransparency = 0.7,
	Position = UDim2.fromOffset(MARG, BODY_TOP), Size = UDim2.new(0, SIDE_W, 1, -(BODY_TOP + BOT)),
}, main)
corner(side, 30)
rainbowStroke(side, 3)

local navList = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 14), Size = UDim2.new(1, -28, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, side)
list(navList, 8)

-- CỠ CHỮ CHUNG cho mọi tab (cân đối nhau): lớn nhất mà tên tab DÀI NHẤT vẫn vừa thanh bên (đo thật bằng TextService).
-- Icon nằm ở CỘT RIÊNG (canh giữa, bề rộng NAV_ICON), tên tab canh trái ở cột bên cạnh → mọi tab thẳng hàng, cùng cỡ chữ.
local NAV_TEXT, NAV_ICON = (function()
	local size = math.floor(ts(29) * 0.74) -- dự phòng nếu executor không đo được chữ
	pcall(function()
		local worst = 0 -- bề rộng tên dài nhất khi chữ cỡ 100
		for _, tb in ipairs(TABS) do
			worst = math.max(worst, game:GetService("TextService"):GetTextSize(tb[2], 100, F_MED, Vector2.new(100000, 1000)).X)
		end
		if worst > 0 then
			local room = SIDE_W - 28 - 36 - 8 - 12 -- bề rộng thanh bên trừ lề trái / phải, khe giữa icon và tên
			size = math.clamp(math.floor(room / (worst / 100 + 1.2) * 0.97), 40, ts(29)) -- 1.2 = bề rộng cột icon tính theo cỡ chữ
		end
	end)
	return size, math.floor(size * 1.2)
end)()

for i, t in ipairs(TABS) do
	local b = new("TextButton", {
		Text = "", AutoButtonColor = false, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 100),
		BackgroundColor3 = theme.accent, BackgroundTransparency = 1,
	}, navList)
	corner(b, 40) -- bo hết cỡ: hình viên thuốc
	pad(b, 0, 0, 0, 36)
	navByName[t[2]] = b
	-- cột icon (cố định) + cột tên: cùng cỡ chữ NAV_TEXT cho mọi tab
	label(b, { Name = "Icon", Text = t[1], TextSize = NAV_TEXT, Font = F_MED, TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(0, NAV_ICON, 1, 0) }, true)
	label(b, { Name = "Name", Text = t[2], TextSize = NAV_TEXT, Font = F_MED, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(NAV_ICON + 8, 0), Size = UDim2.new(1, -(NAV_ICON + 8), 1, 0) }, true)
	-- vạch sáng bên trái cho tab đang chọn (nằm trong vùng lề trái 36 của nút; showTab điều khiển)
	corner(new("Frame", {
		Name = "Bar", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -26, 0.5, 0),
		Size = UDim2.new(0, 10, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
	}, b), 5)
	-- rê chuột vào tab chưa chọn thì sáng nhẹ
	b.MouseEnter:Connect(function()
		if not b:GetAttribute("on") and State["Hiệu Ứng Đẹp"] ~= false then
			TweenService:Create(b, TweenInfo.new(0.3, Enum.EasingStyle.Sine), { BackgroundTransparency = 0.82 }):Play()
		end
	end)
	b.MouseLeave:Connect(function()
		if not b:GetAttribute("on") then
			TweenService:Create(b, TweenInfo.new(0.4, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 }):Play()
		end
	end)
	b.Activated:Connect(function() showTab(t[2]) end)
end
themed(function()
	for _, b in pairs(navByName) do
		b.BackgroundColor3 = theme.accent
		local bar = b:FindFirstChild("Bar")
		if bar then bar.BackgroundColor3 = theme.accent2 end
	end
end)

----------------------------------------------------------------
-- GIAO DIỆN ĐẸP HƠN: nền menu ngả theo Giao Diện Màu, đường kẻ đầu / chân menu chuyển sắc mờ dần, thanh bên có chiều sâu.
-- Đặt trong task.spawn để KHÔNG tốn thêm biến local cấp ngoài (Luau giới hạn 200, file này đã gần chạm mức đó).
----------------------------------------------------------------
task.spawn(function()
	local bg = main:FindFirstChildOfClass("UIGradient")
	local base = Color3.fromRGB(20, 30, 72)
	local lines = { main:FindFirstChild("HeadLine"), footer:FindFirstChild("FootLine") }
	for _, ln in ipairs(lines) do
		ln.BackgroundColor3 = Color3.new(1, 1, 1)
		new("UIGradient", {
			Name = "LineFade",
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.05),
				NumberSequenceKeypoint.new(0.6, 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, ln)
	end
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 200, 235)) }, side)
	themed(function()
		if bg then
			bg.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, base:Lerp(theme.accent, 0.2)),
				ColorSequenceKeypoint.new(0.55, Color3.fromRGB(14, 22, 58)),
				ColorSequenceKeypoint.new(1, base:Lerp(theme.accent2, 0.14)),
			})
		end
		for _, ln in ipairs(lines) do
			local g = ln:FindFirstChild("LineFade")
			if g then g.Color = ColorSequence.new(theme.accent, theme.accent2) end
		end
	end)
end)

----------------------------------------------------------------
-- Tab: Hướng Dẫn Sử Dụng
-- Hướng dẫn từng bước: vào tab Bản Script Để Quét → Khởi Chạy → dùng Menu Vudongroblox hoặc Menu Phụ (nên dùng Menu Phụ vì dễ hơn).
-- Muốn sửa chữ hướng dẫn thì sửa các chuỗi bên dưới (hỗ trợ <b>chữ đậm</b>, \n xuống dòng).
-- Đặt trong khối do ... end để KHÔNG tốn thêm biến local cấp ngoài (Luau giới hạn 200, file này đã gần chạm mức đó).
----------------------------------------------------------------
do
	local guideCard = card(newPage("Hướng Dẫn Sử Dụng"), 1, "📖", "Hướng Dẫn Sử Dụng", "Cách sử dụng menu từng bước", Color3.fromRGB(59, 155, 255))
	rainbowCard(guideCard)

	textPanel(guideCard, 1).Text = table.concat({
		"<b>📌  Cách Sử Dụng</b>",
		"",
		"<b>Bước 1:</b> Vào tab <b>🧩 Bản Script Để Quét</b> ở thanh bên trái.",
		"",
		"<b>Bước 2:</b> Bấm nút <b>Khởi Chạy</b> ở bản script muốn dùng, rồi chờ chạy xong.",
		"",
		"<b>Bước 3:</b> Khởi chạy xong là dùng được ngay: dùng <b>Menu Vudongroblox</b> (menu này) hoặc <b>Menu Phụ</b> (menu của bản vừa khởi chạy).",
	}, "\n")

	textPanel(guideCard, 2).Text = table.concat({
		"<b>⭐  Nên Dùng Menu Phụ</b>",
		"",
		"Nên dùng <b>Menu Phụ</b> vì dễ dùng hơn.",
	}, "\n")

	textPanel(guideCard, 3).Text = table.concat({
		"<b>💡  Mẹo</b>",
		"",
		"Bấm nút tròn ở bên trái màn hình (hoặc phím RightShift) để ẩn / hiện Menu Vudongroblox. Kéo nút để đổi vị trí.",
	}, "\n")
end -- hết tab Hướng Dẫn Sử Dụng

----------------------------------------------------------------
-- HÌNH NỀN MENU CHÍNH
-- Ảnh banner Vu Dong Roblox NHÚNG THẲNG trong file (chuỗi base64 BG_B64, JPEG 800x450), nằm dưới cùng của menu, bo góc theo khung menu.
-- Cần executor có writefile + getcustomasset (ghi ra file VuDongNenMenu.jpg trong thư mục workspace rồi hiện lên); không có thì giữ nền màu như cũ.
-- Bật / tắt ở: Cài Đặt → "Hình Nền Menu". Chỉnh độ rõ: BG_TRANSP (0 = rõ hết, 1 = ẩn); chỉnh độ tối: BG_TINT (trắng = giữ màu ảnh, càng tối chữ càng dễ đọc).
-- Muốn đổi ảnh: thay chuỗi BG_B64 (JPEG, nên cỡ 800x450 để file không quá nặng).
-- Khối này còn nạp LOGO tròn ở đầu menu chính (chuỗi LOGO_B64, JPEG 256x256, thay cho 👑): muốn đổi logo thì thay chuỗi LOGO_B64.
-- Đặt trong task.spawn để KHÔNG tốn thêm biến local cấp ngoài (Luau giới hạn 200, file này đã gần chạm mức đó).
----------------------------------------------------------------
task.spawn(function()
	local BG_NAME = "Hình Nền Menu"
	local BG_FILE = "VuDongNenMenu.jpg"
	local BG_TRANSP = 0.1
	local BG_TINT = Color3.fromRGB(135, 145, 170)
	local BG_B64 = [[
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
2Q==
]]
	local LOGO_FILE = "VuDongLogo.jpg"
	local LOGO_B64 = [[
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
]]

	-- giải mã base64 → chuỗi byte của file ảnh
	local function b64decode(data)
		local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		local rev = {}
		for i = 1, 64 do rev[string.byte(abc, i)] = i - 1 end
		data = string.gsub(data, "[^%w%+/=]", "")
		local out, n = {}, 0
		for i = 1, #data, 4 do
			local c1, c2, c3, c4 = string.byte(data, i, i + 3)
			local v1, v2, v3, v4 = rev[c1], rev[c2], rev[c3], rev[c4] -- '=' không có trong bảng → nil
			local n24 = v1 * 262144 + v2 * 4096 + (v3 or 0) * 64 + (v4 or 0)
			local x1, x2, x3 = math.floor(n24 / 65536), math.floor(n24 / 256) % 256, n24 % 256
			n += 1
			if v3 == nil then
				out[n] = string.char(x1)
			elseif v4 == nil then
				out[n] = string.char(x1, x2)
			else
				out[n] = string.char(x1, x2, x3)
			end
		end
		return table.concat(out)
	end

	-- lớp ảnh nền: ZIndex 0 để nằm DƯỚI mọi khung con khác của menu (các khung đó có ZIndex 1)
	local img = new("ImageLabel", {
		Name = "BgImage", Image = "", BackgroundTransparency = 1, BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Crop, ZIndex = 0, Size = UDim2.fromScale(1, 1),
		ImageTransparency = BG_TRANSP, ImageColor3 = BG_TINT, Visible = false,
	}, main)
	corner(img, 44) -- cùng độ bo với khung menu chính

	-- công tắc trong Cài Đặt
	toggle(setCard, 7, "🖼️", BG_NAME, true, "Cài Đặt")
	Callbacks[BG_NAME] = function(on) img.Visible = on and img.Image ~= "" end

	-- ghi ảnh nhúng ra file rồi lấy đường dẫn hiển thị (chỉ chạy được trên executor có writefile + getcustomasset)
	local wf, gca = writefile, getcustomasset or getsynasset
	if not (wf and gca) then return end
	local function loadImg(file, b64)
		local ok, url = pcall(function()
			wf(file, b64decode(b64))
			return gca(file)
		end)
		if ok and type(url) == "string" and url ~= "" then return url end
	end

	-- logo ở đầu menu chính (thay cho 👑)
	local logo = header:FindFirstChild("Logo")
	local lurl = logo and loadImg(LOGO_FILE, LOGO_B64)
	if lurl then
		logo.Image = lurl
		logo.Visible = true
		local crown = header:FindFirstChild("LogoCrown")
		if crown then crown.Visible = false end
	end

	-- hình nền menu
	local url = loadImg(BG_FILE, BG_B64)
	if url then
		img.Image = url
		img.Visible = State[BG_NAME] ~= false
	end
end) -- hết khối Hình Nền Menu

showTab("Thông Tin")
setOpen(true)

----------------------------------------------------------------
-- THÔNG BÁO CHÀO MỪNG khi vào Menu
-- Đặt trong một hàm riêng để KHÔNG thêm biến local ở cấp ngoài cùng
-- (Luau giới hạn 200 biến local mỗi hàm, file này đã gần chạm mức đó).
-- Thông báo trượt xuống từ trên cùng màn hình, tự đóng sau vài giây,
-- chạm vào là đóng ngay. Tôn trọng công tắc Cài Đặt → "Hiển Thị Thông Báo".
----------------------------------------------------------------
task.spawn(function()
	local WELCOME_TITLE = "Chào mừng, %s!" -- %s = tên hiển thị của người chơi
	local WELCOME_TEXT = "Vu Dong Script đã sẵn sàng. Chúc bạn chơi game vui vẻ!"
	local WELCOME_TIME = 4 -- số giây hiện thông báo
	local WELCOME_EVERY_OPEN = false -- true = hiện lại mỗi lần mở menu (false = chỉ hiện 1 lần lúc vào)

	local TOAST_W, TOAST_H = 420, 104
	local toast = nil -- thông báo đang hiện

	-- tên người chơi có thể chứa ký tự < > & nên phải thoát trước khi dùng RichText
	local function escape(s)
		return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
	end

	local function dismiss(t)
		if toast ~= t or not t.Parent then return end
		toast = nil
		local tw = TweenService:Create(t, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, 0, 0, -(TOAST_H + 30)),
		})
		tw.Completed:Connect(function() t:Destroy() end)
		tw:Play()
	end

	local function notify(title, text, seconds)
		if State["Hiển Thị Thông Báo"] == false then return end
		seconds = seconds or 4
		if toast then toast:Destroy() toast = nil end -- thông báo mới thay thông báo cũ

		local t = new("Frame", {
			Name = "VuDongToast", AnchorPoint = Vector2.new(0.5, 0), ZIndex = 100,
			Position = UDim2.new(0.5, 0, 0, -(TOAST_H + 30)),
			Size = UDim2.fromOffset(TOAST_W, TOAST_H),
			BackgroundColor3 = Color3.fromRGB(11, 22, 54),
		}, gui)
		toast = t
		corner(t, 22)
		rainbowStroke(t, 3)
		-- màn hình hẹp (điện thoại dọc) thì thu nhỏ cho vừa
		new("UIScale", { Scale = math.clamp((gui.AbsoluteSize.X - 24) / TOAST_W, 0.5, 1) }, t)

		label(t, { Text = "👑", TextSize = 38, Font = F_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(70, TOAST_H - 8) }, true)
		label(t, { RichText = true, TextSize = 23, Font = F_BOLD, TextTruncate = Enum.TextTruncate.AtEnd,
			Text = '<font color="#' .. theme.accent2:ToHex() .. '">' .. escape(title) .. "</font>",
			Position = UDim2.fromOffset(84, 12), Size = UDim2.new(1, -98, 0, 30) }, true)
		label(t, { Text = text, TextSize = 17, TextColor3 = MUTED, TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.fromOffset(84, 44), Size = UDim2.new(1, -98, 0, 46) }, true)

		-- thanh thời gian chạy ngắn dần ở đáy
		local bar = new("Frame", {
			BackgroundColor3 = theme.accent, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 16, 1, -8), Size = UDim2.new(1, -32, 0, 4),
		}, t)
		corner(bar, 2)

		-- chạm vào thông báo để đóng ngay
		new("TextButton", { Text = "", BackgroundTransparency = 1, ZIndex = 101, Size = UDim2.fromScale(1, 1) }, t)
			.Activated:Connect(function() dismiss(t) end)

		TweenService:Create(t, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 0, 20),
		}):Play()
		TweenService:Create(bar, TweenInfo.new(seconds, Enum.EasingStyle.Linear), {
			Size = UDim2.new(0, 0, 0, 4),
		}):Play()
		task.delay(seconds, function() dismiss(t) end)
	end

	local function welcome()
		notify(WELCOME_TITLE:format(player.DisplayName), WELCOME_TEXT, WELCOME_TIME)
	end

	if WELCOME_EVERY_OPEN then
		main:GetPropertyChangedSignal("Visible"):Connect(function()
			if main.Visible then welcome() end
		end)
	end

	task.wait(0.4) -- chờ menu hiện ra rồi mới trượt thông báo xuống
	welcome()
end)

----------------------------------------------------------------
-- CHỮ 7 MÀU NHẤP NHÁY CHO TOÀN BỘ MENU
-- Mọi chữ trong menu (tên tab, tiêu đề, nút, hàng chức năng, bảng kết quả quét, thông báo...)
-- đổi qua 7 màu cầu vồng: đỏ, cam, vàng, lục, lam, chàm, tím - nhấp nháy liên tục.
-- Bật / tắt ở: Cài Đặt → "Chữ 7 Màu Nhấp Nháy". Tắt thì mọi chữ trở lại màu gốc.
-- Chỉnh tốc độ / kiểu ngay bên dưới: TEXT_STEP, TEXT_WAVE, TEXT_COLORS.
-- Đặt trong một hàm riêng (task.spawn) để KHÔNG tốn thêm biến local cấp ngoài (Luau giới hạn 200, file này đã gần chạm mức đó).
----------------------------------------------------------------
task.spawn(function()
	local TEXT_STEP = 0.1 -- giây giữa mỗi lần cập nhật màu (nhỏ hơn = mượt hơn nhưng tốn máy hơn)
	local TEXT_FLOW = 0.45 -- tốc độ chảy màu: số màu trôi qua mỗi giây (nhỏ hơn = chảy chậm, dịu hơn)
	local TEXT_SPREAD = 0.3 -- độ lệch màu giữa các chữ (chỉ dùng khi TEXT_WAVE = true)
	local TEXT_WAVE = true -- true: mỗi chữ lệch nhau 1 màu (cầu vồng chạy) | false: cả menu cùng đổi màu một lúc
	local TEXT_STROKE = 0.3 -- độ trong suốt viền chữ (0 = viền đậm, 1 = không viền); viền xanh navy giúp chữ nổi trên hình nền, giống kiểu chữ trên banner
	local TEXT_OUTLINE = Color3.fromRGB(4, 14, 48) -- màu viền chữ
	local TEXT_NAME = "Chữ 7 Màu Nhấp Nháy"
	local TEXT_COLORS = {
		Color3.fromRGB(255, 118, 132), -- đỏ hồng
		Color3.fromRGB(255, 172, 92), -- cam
		Color3.fromRGB(255, 228, 96), -- vàng (hợp vương miện vàng trên banner)
		Color3.fromRGB(126, 236, 156), -- lục
		Color3.fromRGB(96, 218, 255), -- lam (hợp chữ "Roblox" xanh ngọc trên banner)
		Color3.fromRGB(156, 168, 255), -- chàm
		Color3.fromRGB(208, 146, 255), -- tím
	}
	-- bảng màu trung gian: màu trượt êm từ màu này sang màu kế tiếp (không nhảy cóc)
	local LUT_N = 16 -- số mức trung gian giữa 2 màu liền kề (càng lớn càng mượt)
	local LUT = {}
	for i = 0, #TEXT_COLORS * LUT_N - 1 do
		local a = math.floor(i / LUT_N)
		LUT[i + 1] = TEXT_COLORS[a % #TEXT_COLORS + 1]:Lerp(TEXT_COLORS[(a + 1) % #TEXT_COLORS + 1], (i % LUT_N) / LUT_N)
	end

	-- R.objs[chữ] = { idx = thứ tự, inMain = nằm trong menu chính, color / text / stroke... = giá trị gốc để trả lại khi tắt }
	local R = { on = false, step = 0, n = 0, objs = setmetatable({}, { __mode = "k" }), stash = {} }

	-- bỏ màu cố định trong chữ có định dạng, vd <font color="#38d4ff">Script</font> → Script
	local function stripColor(t)
		return (string.gsub(t, '<font color="[^"]*">(.-)</font>', "%1"))
	end

	local function applyStyle(o, rec)
		if rec.stroke >= 1 and TEXT_STROKE < 1 then
			o.TextStrokeColor3 = TEXT_OUTLINE
			o.TextStrokeTransparency = TEXT_STROKE
		end
		if o.RichText and string.find(o.Text, "<font color=", 1, true) then
			rec.text = o.Text
			rec.stripped = stripColor(o.Text)
			o.Text = rec.stripped
		end
	end

	-- đổi màu tất cả chữ sang màu của lượt này
	local function tick()
		R.step += 1
		local menuOn = main.Visible
		local nC = #TEXT_COLORS
		local nL = nC * LUT_N
		local phase = R.step * TEXT_STEP * TEXT_FLOW
		for o, rec in pairs(R.objs) do
			local par = o.Parent
			if par and (menuOn or not rec.inMain) then
				-- chữ nằm trong trang / khung đang ẩn thì bỏ qua cho nhẹ máy
				-- (root = khung con trực tiếp của menu / gui chứa chữ này; tính lại khi chữ bị chuyển sang chỗ khác)
				if rec.par ~= par then
					local a = o
					while a.Parent and a.Parent ~= main and a.Parent ~= gui do a = a.Parent end
					rec.par, rec.root = par, a
				end
				if rec.root.Visible ~= false then
					local p = phase + (TEXT_WAVE and rec.idx * TEXT_SPREAD or 0)
					o.TextColor3 = LUT[math.floor((p % nC) * LUT_N) % nL + 1]
				end
			end
		end
	end

	local function register(o)
		if R.objs[o] then return end
		if not (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) then return end
		if o:FindFirstAncestorWhichIsA("BillboardGui") then return end
		R.n += 1
		local rec = {
			idx = R.n, inMain = o:IsDescendantOf(main), color = o.TextColor3, text = o.Text,
			stroke = o.TextStrokeTransparency, strokeColor = o.TextStrokeColor3,
		}
		R.objs[o] = rec
		-- chữ đổi nội dung (trạng thái, kết quả quét...): giữ bản gốc để trả lại khi tắt, bản đang hiện thì bỏ màu cố định
		o:GetPropertyChangedSignal("Text"):Connect(function()
			local t = o.Text
			if t == rec.stripped then return end
			rec.text = t
			rec.stripped = nil
			if R.on and o.RichText and string.find(t, "<font color=", 1, true) then
				rec.stripped = stripColor(t)
				o.Text = rec.stripped
			end
		end)
		if R.on then applyStyle(o, rec) end
	end

	local function setOn(on)
		R.on = on
		if on then
			-- chữ nhấp nháy riêng của trang Thông Tin được giao lại cho hệ thống chung này
			for i = #blinkTargets, 1, -1 do
				if blinkTargets[i][2] == "TextColor3" then
					table.insert(R.stash, table.remove(blinkTargets, i))
				end
			end
			for o, rec in pairs(R.objs) do
				if o.Parent then
					rec.color, rec.text, rec.stripped = o.TextColor3, o.Text, nil
					applyStyle(o, rec)
				end
			end
			tick()
		else
			for o, rec in pairs(R.objs) do
				if o.Parent then
					o.TextColor3 = rec.color
					o.TextStrokeTransparency, o.TextStrokeColor3 = rec.stroke, rec.strokeColor
					if rec.stripped then
						o.Text = rec.text
						rec.stripped = nil
					end
				end
			end
			for _, e in ipairs(R.stash) do table.insert(blinkTargets, e) end
			table.clear(R.stash)
			for _, fn in ipairs(themeFns) do pcall(fn) end -- tô lại các chữ theo màu giao diện
		end
	end

	-- công tắc trong Cài Đặt
	toggle(setCard, 6, "🌈", TEXT_NAME, true, "Cài Đặt")
	Callbacks[TEXT_NAME] = function(on) setOn(on) end

	for _, d in ipairs(gui:GetDescendants()) do register(d) end
	gui.DescendantAdded:Connect(register) -- chữ tạo thêm về sau (thông báo, kết quả...) cũng tự nhấp nháy

	setOn(State[TEXT_NAME] ~= false)
	task.spawn(function()
		while gui.Parent do
			if R.on then tick() end
			task.wait(TEXT_STEP)
		end
	end)
end) -- hết khối Chữ 7 Màu Nhấp Nháy

]=====]do local MAIN_FILE="VuDongScript.lua"local LOADER_FILE="VuDong_Loader.lua"local LOADER_NAME="VuDongScript_AutoBatLai.lua"local FLAG_FILE="VuDong_AutoBatLai.txt"local QUEUE_CODE='local ok, s = pcall(readfile, "VuDong_Loader.lua") if ok and type(s) == "string" then local f = loadstring(s) if f then f() end end'local function say(t)print("[VuDong] "..t)pcall(function()game:GetService("StarterGui"):SetCore("SendNotification",{Title="Vu Dong Script",Text=t,Duration=10})end)end local early=not game:IsLoaded()pcall(function()if time()<10 then early=true end end)if not game:IsLoaded()then game.Loaded:Wait()end if early then local okFlag,flag=pcall(function()if isfile and readfile and isfile(FLAG_FILE)then return readfile(FLAG_FILE)end end)if okFlag and type(flag)=="string"and string.find(string.lower(flag),"off",1,true)then return end end local Players=game:GetService("Players")local lp=Players.LocalPlayer while not lp do task.wait(0.1)lp=Players.LocalPlayer end local pg=lp:WaitForChild("PlayerGui",30)task.wait(1.5)if pg then pcall(function()local old=pg:FindFirstChild("VuDongScriptUI")if old then old:Destroy()end end)end local function installSelf()if not(writefile and readfile and isfile)then print("[VuDong] Executor không có writefile / readfile - bỏ qua bước tự cài")return end local offFlag=false pcall(function()if isfile(FLAG_FILE)then local txt=readfile(FLAG_FILE)if type(txt)=="string"and string.find(string.lower(txt),"off",1,true)then offFlag=true end end end)if offFlag then print("[VuDong] Công tắc Tự Bật Lại đang TẮT - không tự cài")return end local function saveIfDiff(name,content)local same=false pcall(function()same=isfile(name)and readfile(name)==content end)if same then return true end return(pcall(writefile,name,content))end if not(saveIfDiff(MAIN_FILE,VD_BODY)and saveIfDiff(LOADER_FILE,VD_LOADER))then say("Không ghi được file vào workspace - không tự cài được")return end local queueOk=false local function queueSelf()local q=queue_on_teleport or(syn and syn.queue_on_teleport)if q then q(QUEUE_CODE)return true end return false end pcall(function()queueOk=queueSelf()end)if queueOk then pcall(function()lp.OnTeleport:Connect(function(state)if state==Enum.TeleportState.Started or state==Enum.TeleportState.InProgress then pcall(queueSelf)end end)end)end local stray={"Autoexecute/"..LOADER_NAME,"storage/emulated/0/Delta/Autoexecute/"..LOADER_NAME}for _,s in ipairs(stray)do pcall(function()if isfile(s)and delfile then delfile(s)end end)end local paths={"/storage/emulated/0/Delta/Autoexecute/"..LOADER_NAME,"../Autoexecute/"..LOADER_NAME,}pcall(function()if listfiles then for _,p in ipairs(listfiles(".."))do if type(p)=="string"and string.find(string.lower(p),"autoexec",1,true)then table.insert(paths,(string.gsub(p,"[/\\]+$","")).."/"..LOADER_NAME)end end end end)local wrote,tried=0,{}for _,path in ipairs(paths)do if not tried[path]then tried[path]=true local okW=pcall(writefile,path,VD_LOADER)local okR,back=pcall(readfile,path)if okW and okR and back==VD_LOADER then local misplaced=false for _,s in ipairs(stray)do local okS,ex=pcall(isfile,s)if okS and ex then misplaced=true pcall(function()if delfile then delfile(s)end end)end end if misplaced then print("[VuDong] Delta ghi nhầm vào trong workspace khi dùng đường dẫn: "..path)else wrote+=1 print("[VuDong] Đã cài file nạp vào: "..path)end else print("[VuDong] Không ghi được vào: "..path)end end end if queueOk and wrote>0 then say("Đã cài xong: tự bật lại khi chuyển map / về sảnh và khi vào game mới.")elseif queueOk then say("Đã hẹn tự bật lại khi chuyển map / về sảnh. Vào game mới thì cần chép file vào Autoexecute bằng tay.")elseif wrote>0 then say("Đã cài vào Autoexecute (vào game mới sẽ tự bật). Chuyển map / về sảnh chưa tự bật lại được.")else say("Chưa tự cài được. Chép file này vào thư mục Autoexecute bằng tay.")end end if not early then local okI,errI=pcall(installSelf)if not okI then print("[VuDong] Lỗi tự cài: "..tostring(errI))end end end local vdFn,vdErr=loadstring(VD_BODY)if not vdFn then warn("[VuDong] Lỗi nạp menu: "..tostring(vdErr))return end local vdOk,vdE=pcall(vdFn)if not vdOk then warn("[VuDong] Lỗi chạy menu: "..tostring(vdE))end