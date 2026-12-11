local UserInputService = game:GetService("UserInputService")
local FOVCircle = {}
FOVCircle.__index = FOVCircle

function FOVCircle.new(manager, settings)
    local self = setmetatable({Manager = manager, Settings = settings, Circle = manager:New("Circle", {Filled = false, Visible = false})}, FOVCircle)
    manager:Track(self); return self
end
function FOVCircle:Update()
    local circle = self.Circle
    circle.Visible = self.Settings.Enabled
    circle.Position = UserInputService:GetMouseLocation()
    circle.Radius = self.Settings.Radius
    circle.Color = self.Settings.Color
    circle.Thickness = self.Settings.Thickness
    circle.Transparency = self.Settings.Transparency
end
function FOVCircle:Destroy() self.Circle.Visible = false end
return FOVCircle
