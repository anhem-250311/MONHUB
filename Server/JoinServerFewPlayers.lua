local isHopping = false

local SEAS = {
	[2753915549] = { name = "Sea 1", id = 2753915549 },
	[4442272183] = { name = "Sea 2", id = 4442272183 },
	[7449423635] = { name = "Sea 3", id = 7449423635 },
}

local function notify(title, text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = title,
			Text = text,
			Duration = 4,
		})
	end)
end

nut("Join Server Few Players", function()
	if isHopping then
		return
	end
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

		local currentPlace = game.PlaceId
		local sea = SEAS[currentPlace] or {
			name = "Place " .. tostring(currentPlace),
			id = currentPlace,
		}

		notify("Tìm server ít người", "Đang lọc cụm gần ở " .. sea.name .. "...")

		local tpFailed = false
		local restrictedCount = 0
		local failConn = TeleportService.TeleportInitFailed:Connect(function(player, _, errMsg)
			if player == localPlayer then
				tpFailed = true
				local msg = tostring(errMsg or ""):lower()
				if msg:find("restrict") or msg:find("773") or msg:find("hạn chế") then
					restrictedCount += 1
				end
			end
		end)

		local function finish()
			if failConn then
				failConn:Disconnect()
				failConn = nil
			end
			isHopping = false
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

		local tried = {}
		local cursor = ""

		for _ = 1, 10 do
			local url = "https://games." .. "roblox.com" .. "/v1/games/" .. tostring(sea.id)
				.. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
				.. (cursor ~= "" and "&cursor=" .. HttpService:UrlEncode(cursor) or "")

			local raw = getBody(url)
			local ok, page = pcall(HttpService.JSONDecode, HttpService, raw or "")
			if not ok or type(page) ~= "table" or type(page.data) ~= "table" then
				break
			end

			local candidates = {}
			for _, s in ipairs(page.data) do
				local n = tonumber(s.playing)
				local ping = tonumber(s.ping)
				if s.id and s.id ~= game.JobId and not tried[s.id] and n and n >= 2 and n <= 5 and ping and ping <= 110 then
					table.insert(candidates, { id = s.id, playing = n, ping = ping })
				end
			end

			table.sort(candidates, function(a, b)
				return a.ping < b.ping
			end)

			for _, pick in ipairs(candidates) do
				if restrictedCount >= 3 then
					break
				end

				tried[pick.id] = true
				tpFailed = false

				local callOk = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, sea.id, pick.id, localPlayer)
				if callOk then
					local waitUntil = os.clock() + 3.5
					while os.clock() < waitUntil and not tpFailed do
						task.wait(0.2)
					end
					if not tpFailed then
						notify("Đang vào " .. sea.name, ("Server %d người (%dms)"):format(pick.playing, pick.ping))
						finish()
						return
					end
				end
			end

			if restrictedCount >= 3 then
				break
			end

			cursor = page.nextPageCursor or ""
			if cursor == "" then
				break
			end
		end

		if restrictedCount >= 3 then
			notify("Bị chặn vùng API", "Tự chuyển sang ghép server tự động...")
			task.wait(1)
			pcall(TeleportService.Teleport, TeleportService, sea.id, localPlayer)
		else
			notify("Không tìm thấy", "Không có server gần <= 5 người ở " .. sea.name)
		end

		finish()
	end)
end)
