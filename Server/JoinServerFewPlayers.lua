local isHopping = false

nut("Join Server Few Players", function()
	if isHopping then
		return
	end
	isHopping = true

	task.spawn(function()
		local HttpService = game:GetService("HttpService")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local StarterGui = game:GetService("StarterGui")
		local TeleportService = game:GetService("TeleportService")
		local localPlayer = game:GetService("Players").LocalPlayer
		local req = request or http_request or (syn and syn.request)

		local function notify(title, text)
			pcall(StarterGui.SetCore, StarterGui, "SendNotification", {
				Title = title,
				Text = text,
				Duration = 4,
			})
		end

		if not localPlayer then
			isHopping = false
			return
		end

		-- Tìm remote nội bộ mà bảng ServerBrowser của Blox Fruits sử dụng
		local serverBrowserRemote = ReplicatedStorage:FindFirstChild("__ServerBrowser")
			or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("__ServerBrowser"))

		local function joinViaGameRemote(jobId)
			if serverBrowserRemote then
				local ok = pcall(function()
					if serverBrowserRemote:IsA("RemoteFunction") then
						serverBrowserRemote:InvokeServer("teleport", jobId)
					elseif serverBrowserRemote:IsA("RemoteEvent") then
						serverBrowserRemote:FireServer("teleport", jobId)
					end
				end)
				if ok then
					return true
				end
			end
			-- Dự phòng nếu đang ở Sea 1 hoặc không tìm thấy remote
			return pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, jobId, localPlayer)
		end

		local function getBody(url)
			local ok, res = pcall(function()
				return game:HttpGet(url)
			end)
			if ok and type(res) == "string" and res ~= "" then
				return res
			end
			if type(req) == "function" then
				local rOk, r = pcall(req, {
					Url = url,
					Method = "GET",
					Headers = { Accept = "application/json" },
				})
				if rOk and type(r) == "table" and (not r.StatusCode or r.StatusCode < 400) then
					return r.Body
				end
			end
		end

		notify("Đang tìm server", "Quét server <= 3 người ở Sea hiện tại...")

		local cursor = ""
		for _ = 1, 10 do
			local url = "https://games." .. "roblox.com" .. "/v1/games/" .. tostring(game.PlaceId)
				.. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
				.. (cursor ~= "" and "&cursor=" .. HttpService:UrlEncode(cursor) or "")

			local raw = getBody(url)
			local ok, page = pcall(HttpService.JSONDecode, HttpService, raw or "")
			if not ok or type(page) ~= "table" or type(page.data) ~= "table" then
				break
			end

			for _, s in ipairs(page.data) do
				local n = tonumber(s.playing)
				if s.id and s.id ~= game.JobId and n and n >= 1 and n <= 3 then
					notify("Đang chuyển phòng", ("Vào server %d/12 người..."):format(n))
					if joinViaGameRemote(s.id) then
						task.wait(4)
					end
				end
			end

			cursor = page.nextPageCursor or ""
			if cursor == "" then
				break
			end
		end

		notify("Hoàn tất quét", "Không còn server <= 3 người khả dụng")
		isHopping = false
	end)
end)
