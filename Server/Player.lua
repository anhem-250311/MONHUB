local setPlayerInfo = info("Player : 0/12")

local function UpdatePlayers(delta)
	local count = math.max(#Players:GetPlayers() + (delta or 0), 0)
	local maxP = Players.MaxPlayers
	setPlayerInfo(string.format("Player : %d/%d", count, maxP > 0 and maxP or 12))
end

UpdatePlayers(0)
Track(Players.PlayerAdded:Connect(function()
	UpdatePlayers(0)
end))
Track(Players.PlayerRemoving:Connect(function()
	UpdatePlayers(-1)
end))
