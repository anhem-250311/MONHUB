local isRejoining = false

nut("Rejoin Server", function()
	if isRejoining then
		return
	end
	isRejoining = true

	task.spawn(function()
		local Players = game:GetService("Players")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local TeleportService = game:GetService("TeleportService")
		local lp = Players.LocalPlayer

		if not lp then
			isRejoining = false
			return
		end

		local jobId = game.JobId
		local placeId = game.PlaceId

		local function fallbackTeleport()
			local failConn
			failConn = TeleportService.TeleportInitFailed:Connect(function(player)
				if player == lp then
					if failConn then
						failConn:Disconnect()
						failConn = nil
					end
					pcall(TeleportService.Teleport, TeleportService, placeId, lp)
				end
			end)

			local ok = pcall(function()
				if jobId and jobId ~= "" then
					TeleportService:TeleportToPlaceInstance(placeId, jobId, lp)
				else
					TeleportService:Teleport(placeId, lp)
				end
			end)

			if not ok then
				if failConn then
					failConn:Disconnect()
					failConn = nil
				end
				pcall(TeleportService.Teleport, TeleportService, placeId, lp)
			end
		end

		-- Ưu tiên gọi qua remote nội bộ của Blox Fruits (tránh lỗi 773 trên VNG & Sea 2/3)
		local serverBrowserRemote = ReplicatedStorage:FindFirstChild("__ServerBrowser")
			or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("__ServerBrowser"))

		if serverBrowserRemote and jobId and jobId ~= "" then
			local ok = pcall(function()
				if serverBrowserRemote:IsA("RemoteFunction") then
					serverBrowserRemote:InvokeServer("teleport", jobId)
				elseif serverBrowserRemote:IsA("RemoteEvent") then
					serverBrowserRemote:FireServer("teleport", jobId)
				end
			end)

			if not ok then
				fallbackTeleport()
			end
		else
			fallbackTeleport()
		end

		-- Mở khóa lại nút sau 5 giây nếu mạng lag hoặc server cũ đã đầy/đóng
		task.delay(5, function()
			isRejoining = false
		end)
	end)
end)
