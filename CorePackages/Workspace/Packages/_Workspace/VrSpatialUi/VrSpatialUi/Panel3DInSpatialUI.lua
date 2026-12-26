local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")
local GuiService = game:GetService("GuiService")
local parent = VrSpatialUi.Parent
local UIBlox = require(parent.UIBlox)
local React = require(parent.React)
local __subscribeToBinding = React.__subscribeToBinding
local Constants = UIBlox.Core.VR.Constants
local Panel3D = UIBlox.Core.VR.Panel3D

local UIManager = require(VrSpatialUi.UIManager)
local Constants2 = require(VrSpatialUi.Constants)
local registerRoactPanel = require(VrSpatialUi.registerRoactPanel)
local useHeadScale = require(VrSpatialUi.Hooks.useHeadScale)
local InExperienceUIVRIXP = require(parent.SharedExperimentDefinition).InExperienceUIVRIXP

local function Panel3DInSpatialUI(props)
	local scaledPartSizeInPixel = UIManager.getInstance():getScaledPartSizeInPixel(props.panelType)
	local panelSizeInPixel = UIManager.getInstance():getPanelSizeInPixel(props.panelType)
	local ref = if InExperienceUIVRIXP:isSpatialUIScalingFixEnabled() then React.useRef(nil) else nil
	local headScale = useHeadScale(ref, scaledPartSizeInPixel)

	local fn
	return React.createElement(Panel3D, {
		panelName = props.panelType,
		partRef = ref,
		partSize = if InExperienceUIVRIXP:isSpatialUIScalingFixEnabled()
			then scaledPartSizeInPixel
			else scaledPartSizeInPixel * headScale,
		virtualScreenSize = if InExperienceUIVRIXP:isSpatialUIScalingFixEnabled()
			then panelSizeInPixel
			else panelSizeInPixel * headScale,
		offset = CFrame.new(0, 0, 0),
		lerp = true,
		tilt = 0,
		anchoring = Constants.AnchoringTypes.PanelManaged,
		faceCamera = true,
		curvature = 0,
		parent = GuiService.CoreGuiFolder,
		connectPanelManagerFunction = function(p)
			if p then
				registerRoactPanel(
					p,
					props.panelType,
					props.visibilityObservable,
					props.keepVisibleWhenTopBarHidden
				)
				if props.keepVisibleWhenTopBarHidden and props.controlsVisible and p.current then
					local current = p.current
					local adornee = current.Adornee
					local active, canQuery = current.Active, adornee.CanQuery
					local function updateInput(flag: boolean) -- 1 equivalent call inferred from this helper
						current.Active = active and flag
						adornee.CanQuery = canQuery and flag
					end
					local fn2 = __subscribeToBinding(props.controlsVisible, updateInput)
					updateInput(props.controlsVisible:getValue()) -- inferred equivalent call
					fn = function()
						fn2()
						current.Active, adornee.CanQuery = active, canQuery
					end
				end
			else
				if fn then
					fn()
					fn = nil
				end
				UIManager.getInstance():removeRoactPanel(props.panelType)
			end
		end,
		zOffset = props.zOffset or 1,
	}, {
		ContentContainer = if props.requireCanvasGroup
			then React.createElement("CanvasGroup", {
				BackgroundTransparency = 1,
				Name = "AnimatablePanelManagedContent",
				BorderSizePixel = 0,
				GroupTransparency = 0,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				Content = props.renderFunction(
					if InExperienceUIVRIXP:isSpatialUIScalingFixEnabled() then panelSizeInPixel else panelSizeInPixel * headScale
				),
			})
			else props.renderFunction(
				if InExperienceUIVRIXP:isSpatialUIScalingFixEnabled() then panelSizeInPixel else panelSizeInPixel * headScale
			),
	})
end

return React.memo(Panel3DInSpatialUI)