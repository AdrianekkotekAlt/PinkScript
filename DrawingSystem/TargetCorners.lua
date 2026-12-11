local TargetCorners = {}
TargetCorners.__index = TargetCorners

function TargetCorners.new(manager, settings)
    local self = setmetatable({Manager = manager, Settings = settings, Lines = {}}, TargetCorners)
    for index = 1, 8 do
        self.Lines[index] = manager:New("Line", {Color = settings.Color, Thickness = settings.Thickness, Transparency = settings.Transparency, Visible = false})
    end
    manager:Track(self)
    return self
end

function TargetCorners:SetVisible(visible)
    for _, line in ipairs(self.Lines) do line.Visible = visible end
end

function TargetCorners:Update(rect, now)
    if not rect then self:SetVisible(false); return end
    local x, y, w, h = rect.X, rect.Y, rect.W, rect.H
    local length = math.min(self.Settings.Length, w * 0.5, h * 0.5)
    local shift = self.Settings.Animated and math.sin(now * self.Settings.AnimationSpeed) * 2 or 0
    local p = {
        Vector2.new(x, y + length), Vector2.new(x, y), Vector2.new(x + length, y),
        Vector2.new(x + w - length, y), Vector2.new(x + w, y), Vector2.new(x + w, y + length),
        Vector2.new(x + w, y + h - length), Vector2.new(x + w, y + h),
        Vector2.new(x + w - length, y + h), Vector2.new(x + length, y + h),
        Vector2.new(x, y + h), Vector2.new(x, y + h - length),
    }
    local pairs = {{1,2},{2,3},{4,5},{5,6},{7,8},{8,9},{10,11},{11,12}}
    for index, pair in ipairs(pairs) do
        local a, b = p[pair[1]], p[pair[2]]
        if index % 2 == 0 then a = a + Vector2.new(shift, 0); b = b + Vector2.new(shift, 0)
        else a = a + Vector2.new(0, shift); b = b + Vector2.new(0, shift) end
        local line = self.Lines[index]
        line.From = a; line.To = b; line.Color = self.Settings.Color
        line.Thickness = self.Settings.Thickness; line.Transparency = self.Settings.Transparency; line.Visible = true
    end
end

function TargetCorners:Destroy() self:SetVisible(false) end
return TargetCorners
