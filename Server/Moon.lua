local Lighting = game:GetService("Lighting")

local MOON_PHASES = {
	["9709149431"] = "8/8 (Full Moon)",
	["9709149052"] = "7/8 (About To Full Moon)",
	["9709143733"] = "6/8",
	["9709150401"] = "5/8",
	["9709149680"] = "4/8",
	["9709135895"] = "3/8",
	["9709139597"] = "2/8",
	["9709150086"] = "1/8 (New Moon)",
}

local setMoonInfo = info("Moon : Đang kiểm tra...")

local function getMoonText()
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if not sky then
		return "Moon : Không thấy Sky"
	end

	local tex = tostring(sky.MoonTextureId or "")
	local assetId = tex:match("%d+")
	if assetId and MOON_PHASES[assetId] then
		return "Moon : " .. MOON_PHASES[assetId]
	end

	return "Moon : Khác (" .. (assetId or "N/A") .. ")"
end

task.spawn(function()
	while ScreenGui and ScreenGui.Parent do
		setMoonInfo(getMoonText())
		task.wait(2)
	end
end)
