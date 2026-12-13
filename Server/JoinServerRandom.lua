local isRandomHopping = false

nut("Join Server Random", function()
	if isRandomHopping then
		return
	end
	isRandomHopping = true

	task.spawn(function()
		local HttpService = game:GetService("HttpService")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local TeleportService = game:GetService("TeleportService")
		local localPlayer = game:GetService("Players").LocalPlayer
		local req = request or http_request or (syn and syn.request)

		if not localPlayer then
			isRandomHopping = false
			return
		end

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

		local url = "https://games." .. "roblox.com" .. "/v1/games/" .. tostring(game.PlaceId)
			.. "/servers/Public?limit=100&excludeFullGames=true"

		local raw = getBody(url)
		local ok, page = pcall(HttpService.JSONDecode, HttpService, raw or "")
		if ok and type(page) == "table" and type(page.data) == "table" then
			local pool = {}
			for _, s in ipairs(page.data) do
				local n = tonumber(s.playing)
				local maxP = tonumber(s.maxPlayers) or 12
				if s.id and s.id ~= game.JobId and n and n >= 1 and n < maxP then
					table.insert(pool, s.id)
				end
			end

			while #pool > 0 do
				local idx = math.random(1, #pool)
				local targetId = table.remove(pool, idx)
				if joinViaGameRemote(targetId) then
					task.wait(4)
				end
			end
		end

		isRandomHopping = false
	end)
end)
