local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")
local parent = VrSpatialUi.Parent
local CoreGui = game:GetService("CoreGui")

local curvedSurfaceGuisEnabled = game:GetEngineFeature("CurvedSurfaceGuisEnabled")
local Constants = require(VrSpatialUi.Constants)
local SpatialUIType = Constants.SpatialUIType
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object
local VRService = game:GetService("VRService")

local v = {
	spatialPanelProps = nil,
	screenGuiProps = nil,
	type = SpatialUIType.ScreenUI,
}

local screenGui = {
	Name = "ScreenGui",
	ResetOnSpawn = false,
	DisplayOrder = 0,
	ZIndexBehavior = nil,
}

local v2 = {
	name = "",
	partSize = Constants.DEFAULT_VR_PANEL_SIZE,
	virtualScreenSize = Constants.DEFAULT_VR_PANEL_SIZE * Constants.VR_PANEL_RESOLUTION_MULTIPLIER,
	cframe = CFrame.new(0, 0, 0),
	alwaysOnTop = true,
	hidden = false,
	curvature = 1,
	transparency = 1,
}

local function createPanelPart(data)
	local part = Instance.new("Part")
	part.Name = data.name .. "_Part"
	part.CFrame = data.cframe
	part.CastShadow = false
	part.Size = Vector3.new(data.partSize.X, data.partSize.Y, 0.002)
	part.Transparency = if data.transparency then data.transparency else 1
	part.Color = Color3.new(0, 0, 0)
	part.CanCollide = false
	part.CanTouch = false
	part.Anchored = true
	part.Parent = workspace
	return part
end

local function createPanel(p)
	local result = Object.assign({}, v, p)
	if result.type == SpatialUIType.SpatialUIPartOnly then
		local data = Object.assign({}, v2, result.spatialPanelProps)
		local panelPart = createPanelPart(data)
		panelPart.CanQuery = false
		return {
			type = result.type,
			panelObject = panelPart,
		}
	elseif result.type == SpatialUIType.SpatialUI then
		local data = Object.assign({}, v2, result.spatialPanelProps)
		local panelPart = createPanelPart(data)
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Parent = CoreGui
		surfaceGui.Name = data.name .. "_SurfaceGui"
		surfaceGui.Enabled = not data.hidden
		surfaceGui.CanvasSize = data.virtualScreenSize
		surfaceGui.AlwaysOnTop = data.alwaysOnTop
		if curvedSurfaceGuisEnabled and data.curvature ~= 0 then
			surfaceGui.Shape = Enum.SurfaceGuiShape.CurvedHorizontally
		else
			surfaceGui.Shape = Enum.SurfaceGuiShape.Flat
		end
		surfaceGui.HorizontalCurvature = if curvedSurfaceGuisEnabled then data.curvature else 0
		surfaceGui.Active = true
		surfaceGui.Adornee = panelPart
		surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		surfaceGui.LightInfluence = 0
		surfaceGui.ZOffset = 0
		surfaceGui.Face = Enum.NormalId.Back
		return {
			type = result.type,
			panelObject = surfaceGui,
		}
	elseif result.type == SpatialUIType.ScreenUI then
		local result2 = Object.assign({}, screenGui, result.screenGuiProps)
		local screenGui2 = Instance.new("ScreenGui")
		screenGui2.Parent = CoreGui
		screenGui2.Name = result2.Name
		screenGui2.ResetOnSpawn = result2.ResetOnSpawn
		screenGui2.DisplayOrder = result2.DisplayOrder
		if result2.ZIndexBehavior then
			screenGui2.ZIndexBehavior = result2.ZIndexBehavior
		end
		return {
			type = result.type,
			panelObject = screenGui2,
		}
	end
	print("Invalid panel type: " .. tostring(result.type))
	return nil
end

return function(p)
	if VRService.VREnabled then
		local panel = createPanel(Constants.COMPAT_PANEL_PROPS_MAP[p.panelType])
		if panel == nil then
			return nil
		end
		return {
			panelObject = panel.panelObject,
			uiType = panel.type,
			panelType = p.panelType,
			panelPositionProps = Constants.SPATIAL_PANEL_POSITION_PROPS_MAP[p.panelType],
			headScale = 1,
		}
	end
	local panel = createPanel({
		type = SpatialUIType.ScreenUI,
		screenGuiProps = p.screenGuiProps,
	})
	if panel == nil then
		return nil
	end
	return {
		panelObject = panel.panelObject,
		uiType = panel.type,
		panelType = p.panelType,
		panelPositionProps = nil,
	}
end