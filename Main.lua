-- Oxide entry point. Put the supplied UI library in this folder as Library.lua
-- (returning the Library table) before loading this file.
local Library = require(script.Parent.Library)
local DrawingManager = require(script.Parent.DrawingSystem.DrawingManager)
local PlayerESP = require(script.Parent.DrawingSystem.PlayerESP)
local TargetCorners = require(script.Parent.DrawingSystem.TargetCorners)
local Crosshair = require(script.Parent.DrawingSystem.Crosshair)
local FOVCircle = require(script.Parent.DrawingSystem.FOVCircle)

Library:SetTheme({
    WindowBg = Color3.fromRGB(16, 16, 20), CardBg = Color3.fromRGB(25, 25, 31),
    Border = Color3.fromRGB(48, 45, 55), Element = Color3.fromRGB(32, 32, 39),
    ElementHover = Color3.fromRGB(43, 40, 50), Accent = Color3.fromRGB(244, 123, 174),
    AccentDim = Color3.fromRGB(110, 45, 78), AccentText = Color3.fromRGB(35, 12, 24),
})

local settings = {
    ESP = {Enabled = false, Color = Color3.fromRGB(244, 123, 174), Transparency = 0.85, ShowNames = true, ShowDistance = true},
    Corners = {Enabled = true, Preview = false, AnimationMode = "InOut", Color = Color3.fromRGB(244, 123, 174), Transparency = 1, Thickness = 2, Length = 28, Radius = 18, Animated = true, AnimationSpeed = 4},
    Crosshair = {Enabled = false, Color = Color3.fromRGB(244, 123, 174), Transparency = 1, Size = 7, Gap = 4, Thickness = 1, CenterDot = false, Animated = false, AnimationSpeed = 4},
    FOV = {Enabled = false, Color = Color3.fromRGB(244, 123, 174), Transparency = 0.7, Radius = 120, Thickness = 1},
}

local manager = DrawingManager.new()
local esp = PlayerESP.new(manager, settings.ESP)
local corners = TargetCorners.new(manager, settings.Corners)
local crosshair = Crosshair.new(manager, settings.Crosshair)
local fov = FOVCircle.new(manager, settings.FOV)

local window = Library:CreateWindow({Title = "Oxide", GuiName = "Oxide", Size = UDim2.fromOffset(720, 500), LoadingAnimation = true})
local combat = window:AddTab({Name = "Combat", Icon = "combat", Subtitle = "Authorized camera assistance"})
local visuals = window:AddTab({Name = "Visuals", Icon = "visuals", Subtitle = "Drawing-only rendering"})
local settingsTab = window:AddTab({Name = "Settings", Icon = "settings", Subtitle = "Interface and preferences"})
local configs = window:AddTab({Name = "Configs", Icon = "folder", Subtitle = "Save and restore"})

local combatPage = combat:AddSubTab("General")
combatPage:AddParagraph({Title = "Drawing foundation", Text = "Oxide visual modules use the Drawing API exclusively. Camera assistance is intentionally left as a project-specific, authorized integration point."})

local visualPage = visuals:AddSubTab("ESP")
visualPage:AddToggle({Name = "Player ESP", Description = "Subdued boxes for visible players", Flag = "ESPEnabled", Default = false, Callback = function(v) settings.ESP.Enabled = v end})
visualPage:AddToggle({Name = "Names", Flag = "ESPNames", Default = true, Callback = function(v) settings.ESP.ShowNames = v end})
visualPage:AddToggle({Name = "Distance", Flag = "ESPDistance", Default = true, Callback = function(v) settings.ESP.ShowDistance = v end})
visualPage:AddColorPicker({Name = "ESP Color", Flag = "ESPColor", Default = settings.ESP.Color, Callback = function(v) settings.ESP.Color = v end})

local targetPage = visuals:AddSubTab("Target")
targetPage:AddToggle({Name = "Corner preview", Description = "Shows animated corners at screen center", Flag = "CornerPreview", Default = false, Callback = function(v) settings.Corners.Preview = v end})
targetPage:AddToggle({Name = "Animated corners", Flag = "CornerAnimation", Default = true, Callback = function(v) settings.Corners.Animated = v end})
targetPage:AddDropdown({Name = "Animation mode", Flag = "CornerAnimationMode", Options = {"InOut", "Clockwise"}, Default = "InOut", Callback = function(v) settings.Corners.AnimationMode = v end})
targetPage:AddSlider({Name = "Corner length", Flag = "CornerLength", Min = 4, Max = 80, Default = 28, Callback = function(v) settings.Corners.Length = v end})
targetPage:AddSlider({Name = "Border radius", Flag = "CornerRadius", Min = 2, Max = 60, Default = 18, Callback = function(v) settings.Corners.Radius = v end})
targetPage:AddSlider({Name = "Animation speed", Flag = "CornerSpeed", Min = 1, Max = 10, Default = 4, Callback = function(v) settings.Corners.AnimationSpeed = v end})

local crosshairPage = visuals:AddSubTab("Crosshair")
crosshairPage:AddToggle({Name = "Crosshair", Flag = "CrosshairEnabled", Default = false, Callback = function(v) settings.Crosshair.Enabled = v end})
crosshairPage:AddSlider({Name = "Size", Flag = "CrosshairSize", Min = 2, Max = 24, Default = 7, Callback = function(v) settings.Crosshair.Size = v end})
crosshairPage:AddSlider({Name = "Gap", Flag = "CrosshairGap", Min = 0, Max = 16, Default = 4, Callback = function(v) settings.Crosshair.Gap = v end})
crosshairPage:AddToggle({Name = "Center dot", Flag = "CrosshairDot", Default = false, Callback = function(v) settings.Crosshair.CenterDot = v end})

local fovPage = visuals:AddSubTab("FOV")
fovPage:AddToggle({Name = "FOV circle", Flag = "FOVEnabled", Default = false, Callback = function(v) settings.FOV.Enabled = v end})
fovPage:AddSlider({Name = "Radius", Flag = "FOVRadius", Min = 20, Max = 500, Default = 120, Callback = function(v) settings.FOV.Radius = v end})

local interfacePage = settingsTab:AddSubTab("Interface")
interfacePage:AddKeybind({Name = "Toggle interface", Flag = "MenuKey", Default = Enum.KeyCode.RightShift, Callback = function(key) end})
interfacePage:AddButton({Name = "Reset visuals", Primary = true, Callback = function()
    settings.ESP.Enabled = false; settings.Crosshair.Enabled = false; settings.FOV.Enabled = false
    Library:Notify({Title = "Oxide", Content = "Visual settings reset", Type = "success"})
end})

local configPage = configs:AddSubTab("Profiles")
configPage:AddInput({Name = "Configuration name", Flag = "ConfigName", Default = "default"})
configPage:AddButton({Name = "Save configuration", Callback = function() Library:SaveConfig(Library:GetFlag("ConfigName", "default")) end})
configPage:AddButton({Name = "Load configuration", Callback = function() Library:LoadConfig(Library:GetFlag("ConfigName", "default")) end})

manager:Bind(function(now)
    esp:Update()
    crosshair:Update(os.clock())
    fov:Update()
    if settings.Corners.Enabled and settings.Corners.Preview then
        local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
        corners:Update({
            X = viewport.X * 0.5 - 90,
            Y = viewport.Y * 0.5 - 120,
            W = 180,
            H = 240,
        }, os.clock())
    else
        -- Target acquisition is deliberately kept external to this renderer.
        corners:SetVisible(false)
    end
end)

return {Library = Library, Manager = manager, Settings = settings, Destroy = function() manager:Destroy(); window:Destroy() end}
