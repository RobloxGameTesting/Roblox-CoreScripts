local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local createEditSession = require(MomentsCreation.Stores.createEditSession)
local TrimmingView = require(MomentsCreation.Components.TrimmingView)

local EventNames = MomentsCommon.Analytics.EventNames

return {
	kind = "trim",
	presentation = "Step",
	step = CreationFlowState.Trimming,
	zIndex = 1,
	cta = {
		icon = BuilderIcons.Icon.ThreeBarsVerticalTrianglesHorizontal,
		localizationKey = "Feature.Moments.Action.TrimVideo",
		analyticsEvent = EventNames.EditingFlowTrimButtonPressed,
		commitAnalyticsEvent = EventNames.EditingFlowTrimDoneButtonPressed,
		cancelAnalyticsEvent = EventNames.EditingFlowTrimBackButtonPressed,
		order = 1,
	},
	supportedCaptureTypes = { Enum.CaptureType.Video },
	createSession = function()
		return createEditSession()
	end,
	renderEditor = function(controller)
		return React.createElement(TrimmingView, { controller = controller, layoutOrder = 2 })
	end,
	toEdits = function(trim)
		return { trim = trim }
	end,
}