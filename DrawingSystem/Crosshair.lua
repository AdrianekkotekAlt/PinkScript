local UserInputService = game:GetService("UserInputService")
local Crosshair = {}
Crosshair.__index = Crosshair

function Crosshair.new(manager, settings)
    local self = setmetatable({Manager = manager, Settings = settings, Lines = {}}, Crosshair)
    for index = 1, 4 do self.Lines[index] = manager:New("Line", {Visible = false, Color = settings.Color, Thickness = settings.Thickness, Transparency = settings.Transparency}) end
    self.Dot = manager:New("Circle", {Visible = false, Color = settings.Color, Filled = true, Radius = 2, Transparency = settings.Transparency})
    manager:Track(self)
    return self
end

function Crosshair:Update(now)
    if not self.Settings.Enabled then for _, line in ipairs(self.Lines) do line.Visible = false end; self.Dot.Visible = false; return end
    local position = UserInputService:GetMouseLocation()
    local size = self.Settings.Size + (self.Settings.Animated and math.sin(now * self.Settings.AnimationSpeed) * 2 or 0)
    local gap = self.Settings.Gap
    local points = {
        {Vector2.new(position.X, position.Y - gap - size), Vector2.new(position.X, position.Y - gap)},
        {Vector2.new(position.X + gap, position.Y), Vector2.new(position.X + gap + size, position.Y)},
        {Vector2.new(position.X, position.Y + gap), Vector2.new(position.X, position.Y + gap + size)},
        {Vector2.new(position.X - gap - size, position.Y), Vector2.new(position.X - gap, position.Y)},
    }
    for index, line in ipairs(self.Lines) do line.From = points[index][1]; line.To = points[index][2]; line.Color = self.Settings.Color; line.Thickness = self.Settings.Thickness; line.Transparency = self.Settings.Transparency; line.Visible = true end
    self.Dot.Position = position; self.Dot.Visible = self.Settings.CenterDot; self.Dot.Color = self.Settings.Color; self.Dot.Transparency = self.Settings.Transparency
end

function Crosshair:Destroy() for _, line in ipairs(self.Lines) do line.Visible = false end; self.Dot.Visible = false end
return Crosshair
