local setUptimeInfo = info("Time In Server : 00h 00m 00s")

local function FormatUptime(sec)
	local total = math.max(math.floor(sec), 0)
	local h = math.floor(total / 3600)
	local m = math.floor((total % 3600) / 60)
	local s = total % 60
	return string.format("Time In Server : %02dh %02dm %02ds", h, m, s)
end

task.spawn(function()
	while not destroyed and ScreenGui.Parent do
		setUptimeInfo(FormatUptime(workspace.DistributedGameTime))
		task.wait(1)
	end
end)

local TeleportService = game:GetService("TeleportService")
