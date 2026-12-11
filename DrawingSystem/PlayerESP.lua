local Players = game:GetService("Players")
local Camera = workspace.CurrentCamera

local PlayerESP = {}
PlayerESP.__index = PlayerESP

local function makeBox(manager, color)
    return manager:New("Square", {
        Color = color, Thickness = 1, Transparency = 1,
        Filled = false, Visible = false,
    })
end

function PlayerESP.new(manager, settings)
    local self = setmetatable({
        Manager = manager, Settings = settings, Entries = {},
    }, PlayerESP)
    manager:Track(self)
    return self
end

function PlayerESP:_entry(player)
    if self.Entries[player] then return self.Entries[player] end
    local entry = {
        Player = player,
        Box = makeBox(self.Manager, self.Settings.Color),
        Name = self.Manager:New("Text", {Color = self.Settings.Color, Size = 13, Center = true, Outline = true, Visible = false}),
        Distance = self.Manager:New("Text", {Color = self.Settings.Color, Size = 12, Center = true, Outline = true, Visible = false}),
    }
    self.Entries[player] = entry
    return entry
end

function PlayerESP:_remove(player)
    local entry = self.Entries[player]
    if not entry then return end
    for _, object in pairs(entry) do
        if typeof(object) == "userdata" then self.Manager:Remove(object) end
    end
    self.Entries[player] = nil
end

function PlayerESP:Update()
    local localPlayer = Players.LocalPlayer
    local camera = workspace.CurrentCamera or Camera
    if not self.Settings.Enabled or not camera then
        for _, entry in pairs(self.Entries) do
            entry.Box.Visible = false; entry.Name.Visible = false; entry.Distance.Visible = false
        end
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer then
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local entry = self:_entry(player)
            local visible = root and humanoid and humanoid.Health > 0
            if visible then
                local top = character:FindFirstChild("Head") or root
                local topPoint, topOnScreen = camera:WorldToViewportPoint(top.Position + Vector3.new(0, 0.5, 0))
                local bottomPoint, bottomOnScreen = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                visible = topOnScreen and bottomOnScreen and topPoint.Z > 0 and bottomPoint.Z > 0
                if visible then
                    local height = math.abs(bottomPoint.Y - topPoint.Y)
                    local width = height * 0.55
                    local centerX = (topPoint.X + bottomPoint.X) * 0.5
                    entry.Box.Position = Vector2.new(centerX - width * 0.5, topPoint.Y)
                    entry.Box.Size = Vector2.new(width, height)
                    entry.Box.Color = self.Settings.Color
                    entry.Box.Transparency = self.Settings.Transparency
                    entry.Box.Visible = true
                    local distance = (camera.CFrame.Position - root.Position).Magnitude
                    entry.Name.Text = player.DisplayName
                    entry.Name.Position = Vector2.new(centerX, topPoint.Y - 16)
                    entry.Name.Color = self.Settings.Color
                    entry.Name.Visible = self.Settings.ShowNames
                    entry.Distance.Text = string.format("%dm", math.floor(distance + 0.5))
                    entry.Distance.Position = Vector2.new(centerX, bottomPoint.Y + 3)
                    entry.Distance.Color = self.Settings.Color
                    entry.Distance.Visible = self.Settings.ShowDistance
                end
            end
            if not visible then entry.Box.Visible = false; entry.Name.Visible = false; entry.Distance.Visible = false end
        end
    end
end

function PlayerESP:Destroy()
    for player in pairs(self.Entries) do self:_remove(player) end
end

return PlayerESP
