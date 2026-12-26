local RunService = game:GetService("RunService")

local parent = script.Parent
local Constants = require(parent.Constants)
local usePanel3DRenderStep = require(parent.usePanel3DRenderStep)

local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local React = require(parent4.React)
local Roact = require(parent4.Roact)
local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object
local GetEngineFeatureSafe = require(parent3.Core.Utility.GetEngineFeatureSafe)

local CurvedSurfaceGuisEnabled = GetEngineFeatureSafe("CurvedSurfaceGuisEnabled")

local v = {
	partSize = Vector2.new(10, 10),
	virtualScreenSize = Vector2.new(10, 10),
	offset = CFrame.new(0, 0, 0),
	lerp = false,
	tilt = 0,
	anchoring = Constants.AnchoringTypes.World,
	faceCamera = false,
	panelName = "PanelBase",
	movementUpdateEvent = RunService.RenderStepped,
	vrService = game:GetService("VRService"),
	alwaysOnTop = true,
	parent = workspace,
	hidden = false,
	curvature = 1,
	zOffset = 0,
	connectPanelManagerFunction = nil,
	partRef = nil,
}

local function Panel3D(p)
	local result = Object.assign({}, v, p)

	local partRef = result.partRef or React.useRef(nil)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	usePanel3DRenderStep(result, partRef)
	React.useEffect(function()
		if result.anchoring ~= Constants.AnchoringTypes.PanelManaged then
			return function() end
		end

		if result.connectPanelManagerFunction == nil then
			return function() end
		end

		if ref ~= nil and result.connectPanelManagerFunction then
			local connectPanelManagerFunction = result.connectPanelManagerFunction
			connectPanelManagerFunction(ref)
			return function()
				local connectPanelManagerFunction = result.connectPanelManagerFunction
				connectPanelManagerFunction(nil)
			end
		end
		return function() end
	end, { ref, result.anchoring, result.connectPanelManagerFunction })

	return React.createElement("Folder", {
		ref = ref2,
		Archivable = false,
	}, {
		WorkspacePortal = React.createElement(Roact.Portal, { target = result.parent }, {
			GUIPart = if result.hidden
				then nil
				else React.createElement("Part", {
					Name = result.panelName .. "_Part",
					ref = partRef,
					Anchored = true,
					CFrame = result.offset * CFrame.Angles(math.rad(result.tilt), 0, 0),
					Size = Vector3.new(result.partSize.X, result.partSize.Y, 0.05),
					Transparency = 1,
					Color = Color3.new(0, 0, 0),
					CanCollide = false,
					CanTouch = false,
				}),
		}),
		AppUI = React.createElement("SurfaceGui", {
			Name = result.panelName .. "_SurfaceGui",
			ref = ref,
			Adornee = partRef,
			Active = true,
			Enabled = not result.hidden,
			CanvasSize = result.virtualScreenSize,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			LightInfluence = 0,
			children = result.children,
			AlwaysOnTop = result.alwaysOnTop,
			Shape = if CurvedSurfaceGuisEnabled and result.curvature ~= 0
				then Enum.SurfaceGuiShape.CurvedHorizontally
				else nil,

			HorizontalCurvature = if CurvedSurfaceGuisEnabled then result.curvature else nil,
			ZOffset = result.zOffset,
		}),
	})
end

return Panel3D