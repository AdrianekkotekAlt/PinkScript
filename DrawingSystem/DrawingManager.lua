-- Oxide Drawing-only renderer coordinator.
-- Requires an environment that exposes Drawing.new.
local RunService = game:GetService("RunService")

local DrawingManager = {}
DrawingManager.__index = DrawingManager

function DrawingManager.new()
    return setmetatable({
        Objects = {},
        Components = {},
        Connection = nil,
        Destroyed = false,
    }, DrawingManager)
end

function DrawingManager:New(kind, properties)
    assert(type(Drawing) == "table" and type(Drawing.new) == "function", "Oxide requires the Drawing API")
    local object = Drawing.new(kind)
    for property, value in pairs(properties or {}) do
        pcall(function() object[property] = value end)
    end
    table.insert(self.Objects, object)
    return object
end

function DrawingManager:Track(component)
    table.insert(self.Components, component)
    return component
end

function DrawingManager:Bind(update)
    if self.Connection then self.Connection:Disconnect() end
    self.Connection = RunService.RenderStepped:Connect(function(delta)
        if not self.Destroyed then update(delta) end
    end)
    return self.Connection
end

function DrawingManager:Remove(object)
    if not object then return end
    pcall(function() object.Visible = false end)
    pcall(function() object:Remove() end)
end

function DrawingManager:ClearObjects()
    for index = #self.Objects, 1, -1 do
        self:Remove(self.Objects[index])
        self.Objects[index] = nil
    end
end

function DrawingManager:Destroy()
    self.Destroyed = true
    if self.Connection then self.Connection:Disconnect(); self.Connection = nil end
    for index = #self.Components, 1, -1 do
        local component = self.Components[index]
        if component.Destroy then pcall(function() component:Destroy() end) end
        self.Components[index] = nil
    end
    self:ClearObjects()
end

return DrawingManager
