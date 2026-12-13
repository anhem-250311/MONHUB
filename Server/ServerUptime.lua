local function FindServerStartTime()
	local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
	local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
	if not locations then return nil end

	local oldest = nil
	for _, loc in ipairs(locations:GetChildren()) do
		local t = loc:GetAttribute("TimeIn")
		if type(t) == "number" and t > 1e9 then
			if not oldest or t < oldest then
				oldest = t
			end
		end
	end
	return oldest
end

local function FormatUptime(sec)
	local total = math.max(math.floor(sec), 0)
	local h = math.floor(total / 3600)
	local m = math.floor((total % 3600) / 60)
	local s = total % 60
	return string.format("Server Uptime : %02dh %02dm %02ds", h, m, s)
end

local setUptimeInfo = info("Server Uptime : --h --m --s")

task.spawn(function()
	local startTime = nil
	while not destroyed and ScreenGui.Parent do
		startTime = startTime or FindServerStartTime()
		if startTime then
			setUptimeInfo(FormatUptime(workspace:GetServerTimeNow() - startTime))
		else
			setUptimeInfo("Server Uptime : N/A")
		end
		task.wait(1)
	end
end)
