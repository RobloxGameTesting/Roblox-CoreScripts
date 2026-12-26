local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local MomentType = require(MomentsCreation.Enums.MomentType)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local createEditSession = require(MomentsCreation.Stores.createEditSession)
local TextOverlayControls = require(MomentsCreation.Components.TextOverlay.TextOverlayControls)
local TextOverlayLayer = require(MomentsCreation.Components.TextOverlay.TextOverlayLayer)
local FFlagMomentsTextOverlayOnPhotos = require(MomentsCreation.Flags.FFlagMomentsTextOverlayOnPhotos)
local FFlagMomentsCreateAvatarPosts = require(parent.SharedFlags).FFlagMomentsCreateAvatarPosts

local EventNames = MomentsCommon.Analytics.EventNames

return {
	kind = "text",
	presentation = "Step",
	step = CreationFlowState.TextOverlay,
	zIndex = 3,
	cta = {
		icon = BuilderIcons.Icon.TextUppercaseALowercaseA,
		localizationKey = "Feature.Moments.Action.AddText",
		analyticsEvent = EventNames.EditingFlowTextOverlayButtonPressed,
		commitAnalyticsEvent = EventNames.EditingFlowTextOverlayDoneButtonPressed,
		cancelAnalyticsEvent = EventNames.EditingFlowTextOverlayBackButtonPressed,
		order = 3,
	},
	supportedCaptureTypes = if FFlagMomentsTextOverlayOnPhotos
		then { Enum.CaptureType.Video, Enum.CaptureType.Screenshot }
		else { Enum.CaptureType.Video },
	supportedMomentTypes = if FFlagMomentsCreateAvatarPosts then { MomentType.Avatar } else nil,
	createSession = function()
		return createEditSession()
	end,
	renderEditor = function(controller)
		return React.createElement(TextOverlayControls, { controller = controller, layoutOrder = 2 })
	end,
	renderPreviewLayer = function(controller, ctx)
		return React.createElement(TextOverlayLayer, { controller = controller, ctx = ctx, zIndex = 3 })
	end,
	toEdits = function(textOverlays)
		local textOverlay = textOverlays and textOverlays[1]

		if textOverlay == nil or textOverlay.text == "" then
			return {}
		end
		return { textOverlays = textOverlays }
	end,
}