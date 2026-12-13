local isHopping = false

nut("Join Server Few Players", function()
	if isHopping then return end
	isHopping = true

	task.spawn(function()
		local HttpService = game:GetService("HttpService")
		local TeleportService = game:GetService("TeleportService")
		local localPlayer = game:GetService("Players").LocalPlayer
		local req = request or http_request or (syn and syn.request)

		if not localPlayer then
			isHopping = false
			return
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

		local cursor = ""
		for _ = 1, 10 do
			local url = "https://games." .. "roblox.com" .. "/v1/games/" .. game.PlaceId
				.. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
				.. (cursor ~= "" and "&cursor=" .. HttpService:UrlEncode(cursor) or "")

			local raw = getBody(url)
			local ok, page = pcall(HttpService.JSONDecode, HttpService, raw or "")
			if not ok or type(page) ~= "table" or type(page.data) ~= "table" then
				break
			end

			for _, s in ipairs(page.data) do
				local n = tonumber(s.playing)
				if s.id ~= game.JobId and n and n <= 3 then
					if pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, s.id, localPlayer) then
						task.wait(3)
						isHopping = false
						return
					end
				end
			end

			cursor = page.nextPageCursor or ""
			if cursor == "" then
				break
			end
		end

		-- Mở khóa lại nút nếu quét hết 10 trang mà chưa tìm được server <= 3 người
		isHopping = false
	end)
end)
