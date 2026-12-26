local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local ReframePanel = require(MomentsCreation.Components.Reframe.ReframePanel)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local createReframeSession = require(MomentsCreation.Reframe.createReframeSession)
local isDmrReady = require(MomentsCreation.Capture.isDmrReady)

return {
	kind = "reframe",
	presentation = "Step",
	step = CreationFlowState.Reframe,
	zIndex = 1,
	cta = {
		icon = BuilderIcons.Icon.FrameCamera,
		localizationKey = "Feature.Moments.Reframe.Tool.Cta",
		order = 0,
	},

	supportedCaptureTypes = { Enum.CaptureType.Video },

	isAvailable = function(p)
		return isDmrReady(p.capture)
	end,
	createSession = function()
		return createReframeSession()
	end,
	layout = "SidePanel",
	renderEditor = function(controller, placement)
		return React.createElement(ReframePanel, {
			controller = controller,
			placement = placement or "Below",
			layoutOrder = 2,
		})
	end,
	toEdits = function(_)
		return {}
	end,
}