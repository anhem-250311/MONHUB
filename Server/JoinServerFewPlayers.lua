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

		notify("Tìm server ít người", "Đang quét " .. sea.name .. "...")

		local tpFailed = false
		local lastErr = ""
		local failConn = TeleportService.TeleportInitFailed:Connect(function(player, _, errMsg)
			if player == localPlayer then
				tpFailed = true
				lastErr = tostring(errMsg or "")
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

		for _ = 1, 15 do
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
				if s.id and s.id ~= game.JobId and not tried[s.id] and n and n >= 2 and n <= 4 then
					table.insert(candidates, { id = s.id, playing = n })
				end
			end

			while #candidates > 0 do
				local pick = table.remove(candidates, math.random(1, #candidates))
				tried[pick.id] = true
				tpFailed = false
				lastErr = ""

				local callOk = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, sea.id, pick.id, localPlayer)
				if callOk then
					local waitUntil = os.clock() + 4
					while os.clock() < waitUntil and not tpFailed do
						task.wait(0.2)
					end
					if not tpFailed then
						notify("Đang vào " .. sea.name, "Server " .. pick.playing .. " người...")
						finish()
						return
					end
				end
			end

			cursor = page.nextPageCursor or ""
			if cursor == "" then
				break
			end
		end

		notify("Không vào được", lastErr ~= "" and lastErr or ("Hết server khả dụng ở " .. sea.name))
		finish()
	end)
end)
