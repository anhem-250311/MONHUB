-- Aimbot Blox Fruits — NEAREST 360 SILENT (no keybind, spoof v5)
-- Aim thằng gần mình nhất (3D). Không FOV, không circle, không keybind.
-- KHÔNG đụng Camera.CFrame -> màn hình đứng yên.
-- Spoof ray từ camera + mouse.X/Y + Workspace:Raycast (origin gần camera).
-- Giữ: hitbox expander, UI info, 2 lớp bắn.

local G = getgenv()
if type(G.setting) ~= "table" then G.setting = {} end
local setting = G.setting

setting.MaxDistance  = setting.MaxDistance or 2000
setting.SilentAim    = setting.SilentAim ~= nil and setting.SilentAim or true
setting.WallCheck    = setting.WallCheck ~= nil and setting.WallCheck or false
setting.HitboxSize   = setting.HitboxSize or Vector3.new(100, 100, 100)
setting.StickSpeed   = setting.StickSpeed or 0.02
setting.RushSpeed    = setting.RushSpeed or 30
setting.SpoofMouse   = setting.SpoofMouse ~= nil and setting.SpoofMouse or true
setting.SpoofMouseXY = setting.SpoofMouseXY ~= nil and setting.SpoofMouseXY or true
setting.SpoofRay     = setting.SpoofRay ~= nil and setting.SpoofRay or true
setting.SpoofRaycast = setting.SpoofRaycast ~= nil and setting.SpoofRaycast or true
setting.SkillKey     = setting.SkillKey or Enum.KeyCode.Z

local Players    = game:GetService("Players")
local CoreGui    = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInput  = game:GetService("UserInputService")
local Workspace  = game:GetService("Workspace")

local localPlayer   = Players.LocalPlayer
local currentCamera = Workspace.CurrentCamera
local mouse         = localPlayer:GetMouse()

local Playersaimbot   = nil
local PlayersPosition = nil
local hitboxOriginals = {}

local holdingSkill = false
local rushing       = false

local oldGui = CoreGui:FindFirstChild("infoplayers")
if oldGui then oldGui:Destroy() end

-- ============================================================
-- GUI
-- ============================================================
local infoplayers        = Instance.new("ScreenGui")
local Main               = Instance.new("Frame")
local MainCorner         = Instance.new("UICorner")
local Profile            = Instance.new("Frame")
local ProfileCorner      = Instance.new("UICorner")
local ImageProfile       = Instance.new("ImageLabel")
local ImageProfileCorner = Instance.new("UICorner")
local HealthPlayers      = Instance.new("TextLabel")
local NamePlayers        = Instance.new("TextLabel")
local Healthbar          = Instance.new("Frame")
local HealthbarCorner    = Instance.new("UICorner")
local Healthgreen        = Instance.new("Frame")
local HealthgreenCorner  = Instance.new("UICorner")

infoplayers.Name = "infoplayers"
infoplayers.Parent = CoreGui
infoplayers.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

Main.Name = "Main"
Main.Parent = infoplayers
Main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Main.Position = UDim2.new(0.01, 0, 0.3, 0)
Main.Size = UDim2.new(0, 263, 0, 120)
MainCorner.Parent = Main

Profile.Name = "Profile"
Profile.Parent = Main
Profile.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Profile.Position = UDim2.new(0.0570342205, 0, 0.149425298, 0)
Profile.Size = UDim2.new(0, 60, 0, 60)
ProfileCorner.CornerRadius = UDim.new(0, 100)
ProfileCorner.Parent = Profile

ImageProfile.Name = "ImageProfile"
ImageProfile.Parent = Profile
ImageProfile.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ImageProfile.BackgroundTransparency = 0
ImageProfile.Position = UDim2.new(0, 1, 0, 1)
ImageProfile.Size = UDim2.new(0, 58, 0, 58)
ImageProfile.Image = ""
ImageProfileCorner.CornerRadius = UDim.new(0, 100)
ImageProfileCorner.Parent = ImageProfile

HealthPlayers.Name = "HealthPlayers"
HealthPlayers.Parent = Profile
HealthPlayers.BackgroundTransparency = 1
HealthPlayers.Position = UDim2.new(1.24220526, 0, 0.377586216, 0)
HealthPlayers.Size = UDim2.new(0, 173, 0, 22)
HealthPlayers.Font = Enum.Font.FredokaOne
HealthPlayers.Text = "Health | N/A"
HealthPlayers.TextColor3 = Color3.fromRGB(255, 255, 255)
HealthPlayers.TextSize = 19
HealthPlayers.TextXAlignment = Enum.TextXAlignment.Left
HealthPlayers.TextYAlignment = Enum.TextYAlignment.Bottom

NamePlayers.Name = "NamePlayers"
NamePlayers.Parent = Profile
NamePlayers.BackgroundTransparency = 1
NamePlayers.Position = UDim2.new(1.24220526, 0, 0.0109195411, 0)
NamePlayers.Size = UDim2.new(0, 173, 0, 22)
NamePlayers.Font = Enum.Font.FredokaOne
NamePlayers.Text = "Name | N/A"
NamePlayers.TextColor3 = Color3.fromRGB(255, 255, 255)
NamePlayers.TextSize = 19
NamePlayers.TextXAlignment = Enum.TextXAlignment.Left
NamePlayers.TextYAlignment = Enum.TextYAlignment.Bottom

Healthbar.Name = "Healthbar"
Healthbar.Parent = Profile
Healthbar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Healthbar.Position = UDim2.new(1.23333335, 0, 0.850000024, 0)
Healthbar.Size = UDim2.new(0, 155, 0, 8)
HealthbarCorner.Parent = Healthbar

Healthgreen.Name = "Healthgreen"
Healthgreen.Parent = Healthbar
Healthgreen.BackgroundColor3 = Color3.fromRGB(0, 227, 110)
Healthgreen.Size = UDim2.new(0, 155, 0, 8)
HealthgreenCorner.Parent = Healthgreen

-- ============================================================
-- helpers
-- ============================================================
local function getCharacterFolder()
    return Workspace:FindFirstChild("Characters") or Workspace
end

local function setHitbox(playerName, part, size)
    if not part or not part:IsA("BasePart") then return end
    if not hitboxOriginals[playerName] then
        hitboxOriginals[playerName] = part.Size
    end
    pcall(function() part.Size = size end)
end

local function resetHitbox(playerName)
    if not hitboxOriginals[playerName] then return end
    local charFolder = getCharacterFolder()
    local charModel = charFolder:FindFirstChild(playerName) or Workspace:FindFirstChild(playerName)
    if charModel then
        local hrp = charModel:FindFirstChild("HumanoidRootPart")
        if hrp and hrp:IsA("BasePart") then
            pcall(function() hrp.Size = hitboxOriginals[playerName] end)
        end
    end
    hitboxOriginals[playerName] = nil
end

local function resetAllHitboxes()
    for name in pairs(hitboxOriginals) do resetHitbox(name) end
end

local function getDirToTarget()
    if not PlayersPosition then return nil end
    local char = localPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local dir = PlayersPosition - hrp.Position
    if dir.Magnitude < 0.05 then return nil end
    return dir.Unit, dir
end

local function getRayToTarget(origin)
    if not PlayersPosition then return nil end
    origin = origin or currentCamera.CFrame.Position
    local d = PlayersPosition - origin
    if d.Magnitude < 0.05 then return nil end
    return Ray.new(origin, d.Unit * 5000)
end

-- ============================================================
-- NEAREST 3D PICKER
-- ============================================================
local function pickBestTarget()
    local charFolder = getCharacterFolder()
    local myHrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHrp then return nil, nil end
    local myPos = myHrp.Position

    local bestName, bestPos
    local bestDist = math.huge

    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= localPlayer then
            local charModel = charFolder:FindFirstChild(v.Name)
                or charFolder:FindFirstChild(v.DisplayName)
            if charModel then
                local hrp = charModel:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local pos3d = hrp.Position
                    local dist = (pos3d - myPos).Magnitude
                    if dist > 0 and dist <= setting.MaxDistance and dist < bestDist then
                        local passWall = true
                        if setting.WallCheck then
                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Exclude
                            params.FilterDescendantsInstances = { localPlayer.Character }
                            local ray = Workspace:Raycast(myPos, pos3d - myPos, params)
                            if ray then passWall = false end
                        end
                        if passWall then
                            bestDist = dist
                            bestName = v.Name
                            bestPos  = pos3d
                        end
                    end
                end
            end
        end
    end

    return bestName, bestPos
end

-- ============================================================
-- scan loop (0.1s)
-- ============================================================
local lastScan = 0
RunService.Heartbeat:Connect(function()
    if os.clock() - lastScan < 0.1 then return end
    lastScan = os.clock()

    pcall(function()
        local bestName, bestPos = pickBestTarget()
        if bestName and bestPos then
            if Playersaimbot ~= bestName then
                if Playersaimbot then resetHitbox(Playersaimbot) end
                Playersaimbot   = bestName
                PlayersPosition = bestPos

                local charFolder = getCharacterFolder()
                local charModel = charFolder:FindFirstChild(bestName)
                if charModel then
                    local hrp = charModel:FindFirstChild("HumanoidRootPart")
                    if hrp then setHitbox(bestName, hrp, setting.HitboxSize) end
                end
            else
                PlayersPosition = bestPos
            end
        end
    end)
end)

-- ============================================================
-- UI update (0.2s)
-- ============================================================
local lastUi = 0
RunService.Heartbeat:Connect(function()
    if os.clock() - lastUi < 0.2 then return end
    lastUi = os.clock()
    if not Playersaimbot then return end

    pcall(function()
        local v = Players:FindFirstChild(Playersaimbot)
        if not v then
            Playersaimbot = nil
            PlayersPosition = nil
            return
        end
        local charFolder = getCharacterFolder()
        local charModel = charFolder:FindFirstChild(v.Name) or charFolder:FindFirstChild(v.DisplayName)
        if not charModel then return end
        local hum = charModel:FindFirstChildOfClass("Humanoid")
        if not hum then return end

        NamePlayers.Text   = "Name | " .. v.Name
        HealthPlayers.Text = "Health | " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)

        local hp = (hum.MaxHealth > 0) and (hum.Health / hum.MaxHealth) or 0
        pcall(function()
            Healthgreen:TweenSize(UDim2.new(hp, 0, 0, 8),
                Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.15)
        end)
        pcall(function()
            ImageProfile.Image = Players:GetUserThumbnailAsync(
                v.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        end)
    end)
end)

-- ============================================================
-- TRACKING PHÍM SKILL
-- ============================================================
UserInput.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == setting.SkillKey then holdingSkill = true end
end)
UserInput.InputEnded:Connect(function(input)
    if input.KeyCode == setting.SkillKey then holdingSkill = false end
end)

-- ============================================================
-- __namecall hook
--  FireServer Vector3, Humanoid:Move/MoveTo/WalkTo,
--  GetMouseLocation/GetMouseDelta,
--  Camera ray methods, Workspace:Raycast (origin gần camera)
-- ============================================================
do
    local ok, err = pcall(function()
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        setreadonly(mt, false)

        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()

            -- 1. FireServer — thay mọi Vector3 trong args
            if method == "FireServer" and Playersaimbot and PlayersPosition then
                local args = { ... }
                local changed = false
                for i = 1, #args do
                    if typeof(args[i]) == "Vector3" then
                        args[i] = PlayersPosition
                        changed = true
                    end
                end
                if changed then
                    return old(self, table.unpack(args))
                end
            end

            -- 2. Humanoid:Move(dir, ...)
            if method == "Move" and Playersaimbot and PlayersPosition
                and typeof(self) == "Instance" and self:IsA("Humanoid") then
                local char = localPlayer.Character
                if char and self.Parent == char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local d = PlayersPosition - hrp.Position
                        if d.Magnitude > 0.05 then
                            local args = { ... }
                            if #args >= 1 and typeof(args[1]) == "Vector3" then
                                args[1] = d.Unit
                                return old(self, table.unpack(args))
                            end
                        end
                    end
                end
            end

            -- 3. Humanoid:MoveTo / WalkTo
            if (method == "MoveTo" or method == "WalkTo")
                and Playersaimbot and PlayersPosition
                and typeof(self) == "Instance" and self:IsA("Humanoid") then
                local char = localPlayer.Character
                if char and self.Parent == char then
                    return old(self, PlayersPosition, ...)
                end
            end

            -- 4. UserInputService:GetMouseLocation / GetMouseDelta
            if setting.SpoofMouse and self == UserInput and Playersaimbot and PlayersPosition then
                if method == "GetMouseLocation" then
                    local sp = currentCamera:WorldToViewportPoint(PlayersPosition)
                    if sp then return Vector2.new(sp.X, sp.Y) end
                elseif method == "GetMouseDelta" then
                    return Vector2.new(0, 0)
                end
            end

            -- 5. Camera ray methods -> ray về target
            --    KHÔNG đổi Camera.CFrame, màn hình đứng yên
            if setting.SpoofRay and Playersaimbot and PlayersPosition
                and self == currentCamera
                and (method == "ViewportPointToRay" or method == "ScreenPointToRay") then
                local ray = getRayToTarget(currentCamera.CFrame.Position)
                if ray then return ray end
            end

            -- 6. Workspace:Raycast — chỉ redirect khi origin gần camera
            if setting.SpoofRaycast and Playersaimbot and PlayersPosition
                and self == Workspace and method == "Raycast" then
                local args = { ... }
                local origin = args[1]
                if typeof(origin) == "Vector3" then
                    local camPos = currentCamera.CFrame.Position
                    if (origin - camPos).Magnitude < 20 then
                        local d = PlayersPosition - origin
                        if d.Magnitude > 0.05 then
                            args[2] = d.Unit * 5000
                            return old(self, table.unpack(args))
                        end
                    end
                end
            end

            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
    if not ok then warn("[Aimbot] namecall hook failed: " .. tostring(err)) end
end

-- ============================================================
-- __newindex hook — MoveDirection / WalkDirection / Velocity
-- ============================================================
do
    local ok, err = pcall(function()
        local mt = getrawmetatable(game)
        local old = mt.__newindex
        setreadonly(mt, false)
        mt.__newindex = newcclosure(function(t, k, v)
            if Playersaimbot and PlayersPosition then
                if (k == "MoveDirection" or k == "WalkDirection")
                    and typeof(v) == "Vector3" and v.Magnitude > 0.05
                    and typeof(t) == "Instance" and t:IsA("Humanoid") then
                    local dir = getDirToTarget()
                    if dir then return old(t, k, dir) end
                end
                if (k == "Velocity" or k == "VectorVelocity")
                    and typeof(v) == "Vector3" and v.Magnitude > 0.1
                    and typeof(t) == "Instance"
                    and (t:IsA("BodyVelocity") or t:IsA("LinearVelocity"))
                    and localPlayer.Character and t.Parent == localPlayer.Character then
                    local dir = getDirToTarget()
                    if dir then return old(t, k, dir * v.Magnitude) end
                end
            end
            return old(t, k, v)
        end)
        setreadonly(mt, true)
    end)
    if not ok then warn("[Aimbot] newindex hook failed: " .. tostring(err)) end
end

-- ============================================================
-- RenderStepped — stick MoveDirection + tính rushing
-- ============================================================
local lastStick = 0
RunService.RenderStepped:Connect(function()
    if os.clock() - lastStick < setting.StickSpeed then return end
    lastStick = os.clock()

    if not Playersaimbot or not PlayersPosition then
        rushing = false
        return
    end
    local char = localPlayer.Character
    if not char then rushing = false return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then rushing = false return end
    local hum = char:FindFirstChildOfClass("Humanoid")

    local vel = 0
    pcall(function() vel = hrp.AssemblyLinearVelocity.Magnitude end)
    if vel < 1 then pcall(function() vel = hrp.Velocity.Magnitude end) end
    rushing = vel > setting.RushSpeed

    if not hum then return end
    local dir = getDirToTarget()
    if not dir then return end

    if hum.MoveDirection.Magnitude > 0.1 then
        pcall(function() hum.MoveDirection = dir end)
    end
    if hum.WalkDirection and hum.WalkDirection.Magnitude > 0.1 then
        pcall(function() hum.WalkDirection = dir end)
    end
end)

-- ============================================================
-- __index hook — mouse.Hit / Target / X / Y (KHÔNG đụng Camera)
-- ============================================================
do
    local ok, err = pcall(function()
        local mt = getrawmetatable(game)
        local oldIndex = mt.__index
        setreadonly(mt, false)
        mt.__index = newcclosure(function(t, k)
            if setting.SpoofMouse and Playersaimbot and PlayersPosition and t == mouse then
                if k == "Hit" then
                    return CFrame.new(PlayersPosition)
                elseif k == "Target" then
                    local charFolder = getCharacterFolder()
                    local charModel = charFolder:FindFirstChild(Playersaimbot)
                    if charModel then
                        return charModel:FindFirstChild("HumanoidRootPart") or charModel
                    end
                    return nil
                end
            end
            if setting.SpoofMouseXY and Playersaimbot and PlayersPosition and t == mouse then
                if k == "X" or k == "Y" then
                    local sp = currentCamera:WorldToViewportPoint(PlayersPosition)
                    if sp then
                        if sp.Z > 0 then
                            return (k == "X") and sp.X or sp.Y
                        else
                            local vs = currentCamera.ViewportSize
                            return (k == "X") and (vs.X / 2) or (vs.Y / 2)
                        end
                    end
                end
            end
            return oldIndex(t, k)
        end)
        setreadonly(mt, true)
    end)
    if not ok then warn("[Aimbot] index hook failed: " .. tostring(err)) end
end

-- ============================================================
-- chuột trái — RemoteFunctionShoot (khi SilentAim = false)
-- ============================================================
mouse.Button1Down:Connect(function()
    if not Playersaimbot or not PlayersPosition then return end
    if setting.SilentAim then return end

    pcall(function()
        local lp = localPlayer
        if not lp.Character then return end
        local tool = lp.Character:FindFirstChildOfClass("Tool")
        if not tool then return end
        local rfs = tool:FindFirstChild("RemoteFunctionShoot")
        if not rfs then return end
        local target = Players:FindFirstChild(Playersaimbot)
        if not target or not target.Character then return end
        local targetHrp = target.Character:FindFirstChild("HumanoidRootPart")
        if not targetHrp then return end
        rfs:InvokeServer(PlayersPosition, targetHrp)
    end)
end)

-- ============================================================
-- keep-alive: update vị trí target (0.5s)
-- ============================================================
task.spawn(function()
    while task.wait(0.5) do
        if Playersaimbot then
            pcall(function()
                local target = Players:FindFirstChild(Playersaimbot)
                if target and target.Character then
                    local hrp = target.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then PlayersPosition = hrp.Position end
                end
            end)
        end
    end
end)

-- ============================================================
-- cleanup
-- ============================================================
G._cleanupAimbot = function()
    resetAllHitboxes()
    pcall(function() infoplayers:Destroy() end)
    Playersaimbot = nil
    PlayersPosition = nil
end

print("[+] Nearest 360 Silent Aimbot loaded (spoof v5 — ray + mouseXY)")
print("    MaxDistance  =", setting.MaxDistance)
print("    SilentAim    =", tostring(setting.SilentAim))
print("    SpoofMouse   =", tostring(setting.SpoofMouse))
print("    SpoofMouseXY =", tostring(setting.SpoofMouseXY))
print("    SpoofRay     =", tostring(setting.SpoofRay))
print("    SpoofRaycast =", tostring(setting.SpoofRaycast))
print("    SkillKey     =", setting.SkillKey.Name)
