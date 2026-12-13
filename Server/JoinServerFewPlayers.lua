local isHopping = false

local SEAS = {
	[2753915549] = "Sea 1",
	[4442272183] = "Sea 2",
	[7449423635] = "Sea 3",
}

nut("Join Server Few Players", function()
	if isHopping then
		return
	end
	isHopping = true

	task.spawn(function()
		local Players = game:GetService("Players")
		local StarterGui = game:GetService("StarterGui")
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer and localPlayer:FindFirstChild("PlayerGui")

		if not playerGui then
			isHopping = false
			return
		end

		local seaName = SEAS[game.PlaceId] or ("Place " .. tostring(game.PlaceId))

		local function notify(title, text)
			pcall(StarterGui.SetCore, StarterGui, "SendNotification", {
				Title = title,
				Text = text,
				Duration = 4,
			})
		end

		local function clickBtn(btn)
			if not btn or not btn:IsA("GuiButton") then
				return false
			end
			if type(firesignal) == "function" then
				pcall(firesignal, btn.MouseButton1Click)
				pcall(firesignal, btn.Activated)
				return true
			end
			return false
		end

		-- 1. Tìm bảng ServerBrowser của Blox Fruits (tự động đúng theo Sea hiện tại)
		local browser = playerGui:FindFirstChild("ServerBrowser")
		if not browser then
			for _, gui in ipairs(playerGui:GetChildren()) do
				if gui:IsA("ScreenGui") and gui.Name:lower():find("server") then
					browser = gui
					break
				end
			end
		end

		-- Nếu bảng chưa mở, tìm nút mở Servers trên thanh UI trên cùng và bấm
		if not browser or (browser:IsA("ScreenGui") and not browser.Enabled) then
			for _, obj in ipairs(playerGui:GetDescendants()) do
				if obj:IsA("GuiButton") then
					local n = obj.Name:lower()
					local t = obj:IsA("TextButton") and obj.Text:lower() or ""
					if n:find("server") or t:find("server") then
						clickBtn(obj)
						task.wait(0.6)
						browser = playerGui:FindFirstChild("ServerBrowser") or browser
						if browser and (not browser:IsA("ScreenGui") or browser.Enabled) then
							break
						end
					end
				end
			end
		end

		if not browser then
			notify("Chưa thấy bảng Server", "Hãy bấm nút Servers ở góc trên màn hình rồi bấm lại")
			isHopping = false
			return
		end

		if browser:IsA("ScreenGui") then
			browser.Enabled = true
		end
		for _, child in ipairs(browser:GetChildren()) do
			if child:IsA("GuiObject") then
				child.Visible = true
			end
		end

		notify("Đang quét " .. seaName, "Tìm phòng 1 - 3 người trong danh sách VNG...")
		task.wait(1.2) -- Đợi game tải danh sách phòng của Sea hiện tại

		-- 2. Quét từng dòng tìm số người "1/12", "2/12", "3/12"
		local bestBtn, bestCount
		for _, lbl in ipairs(browser:GetDescendants()) do
			if lbl:IsA("TextLabel") and lbl.Text then
				local cur, maxP = lbl.Text:match("^(%d+)%s*/%s*(%d+)$")
				local n = tonumber(cur)
				if n and n >= 1 and n <= 3 and tonumber(maxP) == 12 then
					local container = lbl.Parent
					for _ = 1, 3 do
						if not container then
							break
						end
						for _, btn in ipairs(container:GetDescendants()) do
							if btn:IsA("GuiButton") then
								local bn = btn.Name:lower()
								local bt = btn:IsA("TextButton") and btn.Text:lower() or ""
								if bn:find("join") or bt:find("join") or bt:find("vào") then
									if not bestCount or n < bestCount then
										bestCount = n
										bestBtn = btn
									end
									break
								end
							end
						end
						if bestBtn and bestCount == 1 then
							break
						end
						container = container.Parent
					end
				end
			end
		end

		if bestBtn then
			notify("Đang vào " .. seaName, ("Phòng %d/12 người..."):format(bestCount))
			clickBtn(bestBtn)
		else
			notify("Chưa có phòng <= 3", "Bấm Refresh trên bảng Server Browser của game rồi thử lại")
		end

		task.wait(2)
		isHopping = false
	end)
end)
