local isRejoining = false

nut("Rejoin Server", function()
	if isRejoining then return end
	isRejoining = true

	-- Gọi trực tiếp từ game:GetService để không bao giờ bị nil dù chạy trong taiLink hay file chính
	local Players = game:GetService("Players")
	local TeleportService = game:GetService("TeleportService")
	local lp = Players.LocalPlayer

	if not lp then
		isRejoining = false
		return
	end

	-- Bắt sự kiện nếu Roblox từ chối dịch chuyển vào lại đúng JobId cũ
	local failConn
	failConn = TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
		if player == lp then
			if failConn then failConn:Disconnect() end
			-- Ép dịch chuyển lại bằng hàm Teleport cơ bản (hoạt động ổn định nhất trên mọi executor)
			pcall(function()
				TeleportService:Teleport(game.PlaceId, lp)
			end)
		end
	end)

	-- Thử vào lại đúng server hiện tại trước
	local ok = pcall(function()
		if game.JobId ~= "" and game.JobId ~= nil then
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
		else
			TeleportService:Teleport(game.PlaceId, lp)
		end
	end)

	if not ok then
		if failConn then failConn:Disconnect() end
		pcall(function()
			TeleportService:Teleport(game.PlaceId, lp)
		end)
	end

	-- Mở khóa lại nút sau 5 giây đề phòng mạng lag chưa kịp chuyển cảnh
	task.delay(5, function()
		isRejoining = false
	end)
end)
