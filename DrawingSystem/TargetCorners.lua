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
    local baseLength = math.min(self.Settings.Length, w * 0.5, h * 0.5)
    local mode = self.Settings.AnimationMode or "InOut"
    local animation = self.Settings.Animated and now * self.Settings.AnimationSpeed or 0
    local pulse = self.Settings.Animated and math.sin(animation) or 0
    local bevel = math.min(3, baseLength * 0.22)
    local length = math.max(2, baseLength + (mode == "InOut" and pulse * baseLength * 0.22 or 0))

    -- Each corner owns two Drawing.Line objects. Drawing.Line has no native
    -- radius/path support, so the small inset creates a clean beveled join.
    local corners = {
        {Vector2.new(x, y), Vector2.new(1, 1)},
        {Vector2.new(x + w, y), Vector2.new(-1, 1)},
        {Vector2.new(x + w, y + h), Vector2.new(-1, -1)},
        {Vector2.new(x, y + h), Vector2.new(1, -1)},
    }
    for cornerIndex, corner in ipairs(corners) do
        local origin, direction = corner[1], corner[2]
        local cornerPulse = pulse
        if mode == "Clockwise" and self.Settings.Animated then
            cornerPulse = math.sin(animation - (cornerIndex - 1) * math.pi * 0.5)
        end
        local cornerLength = math.max(2, baseLength + (mode == "Clockwise" and cornerPulse * baseLength * 0.16 or 0))
        local inset = bevel + math.max(0, cornerPulse) * 1.5
        local horizontalStart = origin + Vector2.new(direction.X * inset, 0)
        local horizontalEnd = origin + Vector2.new(direction.X * (inset + cornerLength), 0)
        local verticalStart = origin + Vector2.new(0, direction.Y * inset)
        local verticalEnd = origin + Vector2.new(0, direction.Y * (inset + cornerLength))
        local index = (cornerIndex - 1) * 2
        local segments = {{horizontalStart, horizontalEnd}, {verticalStart, verticalEnd}}
        for offset, segment in ipairs(segments) do
            local line = self.Lines[index + offset]
            local a, b = segment[1], segment[2]
            local directionalShift = mode == "Clockwise" and cornerPulse * 1.5 or pulse * 0.8
            if offset == 1 then a = a + Vector2.new(0, directionalShift); b = b + Vector2.new(0, directionalShift)
            else a = a + Vector2.new(directionalShift, 0); b = b + Vector2.new(directionalShift, 0) end
            line.From = a; line.To = b; line.Color = self.Settings.Color
            line.Thickness = self.Settings.Thickness; line.Transparency = self.Settings.Transparency
            line.Visible = true
        end
    end
end

function TargetCorners:Destroy() self:SetVisible(false) end
return TargetCorners
