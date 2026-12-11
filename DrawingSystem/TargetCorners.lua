-- Four-element rounded-rectangle perimeter renderer.
local TargetCorners = {}
TargetCorners.__index = TargetCorners

local function distance(a, b) return (b - a).Magnitude end

function TargetCorners.new(manager, settings)
    local self = setmetatable({Manager = manager, Settings = settings, Lines = {}}, TargetCorners)
    for index = 1, 4 do
        self.Lines[index] = manager:New("Line", {
            Color = settings.Color, Thickness = settings.Thickness,
            Transparency = settings.Transparency, Visible = false,
        })
    end
    manager:Track(self)
    return self
end

function TargetCorners:SetVisible(visible)
    for _, line in ipairs(self.Lines) do line.Visible = visible end
end

function TargetCorners:_path(rect, radius)
    local x, y, w, h = rect.X, rect.Y, rect.W, rect.H
    local r = math.clamp(radius, 0, math.min(w, h) * 0.5)
    local path = {}
    local function add(length, point) table.insert(path, {Start = 0, Length = length, Point = point}) end
    local function line(a, b) add(distance(a, b), function(t) return a:Lerp(b, t) end) end
    local function arc(center, startAngle, endAngle)
        add(math.abs(endAngle - startAngle) * r, function(t)
            local angle = startAngle + (endAngle - startAngle) * t
            return center + Vector2.new(math.cos(angle), math.sin(angle)) * r
        end)
    end

    line(Vector2.new(x + r, y), Vector2.new(x + w - r, y))
    arc(Vector2.new(x + w - r, y + r), -math.pi * 0.5, 0)
    line(Vector2.new(x + w, y + r), Vector2.new(x + w, y + h - r))
    arc(Vector2.new(x + w - r, y + h - r), 0, math.pi * 0.5)
    line(Vector2.new(x + w - r, y + h), Vector2.new(x + r, y + h))
    arc(Vector2.new(x + r, y + h - r), math.pi * 0.5, math.pi)
    line(Vector2.new(x, y + h - r), Vector2.new(x, y + r))
    arc(Vector2.new(x + r, y + r), math.pi, math.pi * 1.5)

    local total = 0
    for _, segment in ipairs(path) do segment.Start = total; total += segment.Length end
    return path, total
end

function TargetCorners:_pointAt(path, total, normalized)
    local distanceAlongPath = (normalized % 1) * total
    for _, segment in ipairs(path) do
        if distanceAlongPath <= segment.Start + segment.Length then
            local alpha = segment.Length > 0 and (distanceAlongPath - segment.Start) / segment.Length or 0
            return segment.Point(alpha)
        end
    end
    return path[#path].Point(1)
end

function TargetCorners:Update(rect, now)
    if not rect then self:SetVisible(false); return end
    local path, perimeter = self:_path(rect, self.Settings.Radius or 18)
    local mode = self.Settings.AnimationMode or "InOut"
    local speed = self.Settings.AnimationSpeed or 4
    local animated = self.Settings.Animated == true
    local phase = animated and (now * speed / 24) or 0
    local pulse = animated and (math.sin(now * speed) + 1) * 0.5 or 0.5
    local baseLength = math.clamp(self.Settings.Length or 28, 4, perimeter * 0.18)
    local markerLength = mode == "InOut" and (baseLength * (0.55 + pulse * 0.75)) or baseLength
    local markerSpan = markerLength / perimeter

    for index, line in ipairs(self.Lines) do
        local anchor = (index - 1) * 0.25
        local start = mode == "Clockwise" and (anchor + phase) or anchor
        line.From = self:_pointAt(path, perimeter, start)
        line.To = self:_pointAt(path, perimeter, start + markerSpan)
        line.Color = self.Settings.Color
        line.Thickness = self.Settings.Thickness
        line.Transparency = self.Settings.Transparency
        line.Visible = true
    end
end

function TargetCorners:Destroy() self:SetVisible(false) end
return TargetCorners
