nut("Rejoin Server", function()
	if not LocalPlayer then return end

	local placeId = game.PlaceId
	local jobId = game.JobId

	pcall(function()
		if jobId ~= "" then
			TeleportService:TeleportToPlaceInstance(placeId, jobId, LocalPlayer)
		else
			TeleportService:Teleport(placeId, LocalPlayer)
		end
	end)
end)
