local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local MomentType = require(MomentsCreation.Enums.MomentType)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local createEditSession = require(MomentsCreation.Stores.createEditSession)
local MusicOverlay = require(MomentsCreation.Components.MusicOverlay)
local MusicPickerV2Container = require(MomentsCreation.Components.MusicPickerV2Container)
local FFlagMomentsCreationMusicPickerV2 = require(MomentsCreation.Flags.FFlagMomentsCreationMusicPickerV2)
local FFlagMomentsCreateAvatarPosts = require(parent.SharedFlags).FFlagMomentsCreateAvatarPosts

local EventNames = MomentsCommon.Analytics.EventNames

return {
	kind = "music",
	presentation = "Overlay",
	step = CreationFlowState.Music,
	zIndex = 2,
	cta = {
		icon = BuilderIcons.Icon.MusicNote,
		localizationKey = "Feature.Moments.Action.AddMusic",
		analyticsEvent = EventNames.EditingFlowMusicButtonPressed,
		commitAnalyticsEvent = EventNames.EditingFlowMusicDoneButtonPressed,
		cancelAnalyticsEvent = EventNames.EditingFlowMusicBackButtonPressed,
		order = 2,
	},
	supportedCaptureTypes = { Enum.CaptureType.Video, Enum.CaptureType.Screenshot },
	supportedMomentTypes = if FFlagMomentsCreateAvatarPosts then { MomentType.Avatar } else nil,
	createSession = function()
		return createEditSession()
	end,
	renderEditor = function(controller)
		if FFlagMomentsCreationMusicPickerV2 then
			return React.createElement(MusicPickerV2Container, { controller = controller })
		end
		return React.createElement(MusicOverlay, { controller = controller })
	end,
	toEdits = function(music)
		return { music = music }
	end,
}