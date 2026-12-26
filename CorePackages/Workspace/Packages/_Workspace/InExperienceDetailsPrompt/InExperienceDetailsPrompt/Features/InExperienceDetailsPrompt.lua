local inExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = inExperienceDetailsPrompt.Parent
local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Sheet = Foundation.Sheet
local useScaledValue = Foundation.Hooks.useScaledValue

local DataHydration = require(parent.DataHydration)

local InExperienceDetailsPromptErrorContent = require(inExperienceDetailsPrompt.Features.InExperienceDetailsPromptErrorContent)
local InExperienceDetailsPromptHeader = require(inExperienceDetailsPrompt.Features.InExperienceDetailsPromptHeader)
local InExperienceDetailsPromptContent = require(inExperienceDetailsPrompt.Features.InExperienceDetailsPromptContent)
local InExperienceDetailsPromptActions = require(inExperienceDetailsPrompt.Features.InExperienceDetailsPromptActions)

local FFlagLuaAppIedpOverlayAndNavigationFix = require(parent.SharedFlags).FFlagLuaAppIedpOverlayAndNavigationFix
local FFlagLuaAppIedpFixPlayButton = require(parent.SharedFlags).FFlagLuaAppIedpFixPlayButton

local function sheetChildren(props)
	if props.errorType then
		return {
			Content = React.createElement(Sheet.Content, nil, {
				ErrorContent = React.createElement(InExperienceDetailsPromptErrorContent, {
					errorType = props.errorType,
				}),
			}),
		}
	end

	return {
		Header = React.createElement(InExperienceDetailsPromptHeader, {
			name = props.name,
			imageUri = props.imageUri,
			creator = props.creator,
		}),
		Content = React.createElement(Sheet.Content, nil, {
			MainContent = React.createElement(InExperienceDetailsPromptContent, {
				ageRecommendation = props.ageRecommendation,
				rating = props.rating,
			}),
		}),
		Actions = React.createElement(InExperienceDetailsPromptActions, {
			playability = props.playability,
			onJoin = props.onJoin,
			rootPlaceId = if FFlagLuaAppIedpFixPlayButton then props.rootPlaceId else nil,
			playabilityRetrievalStatus = props.playabilityRetrievalStatus,
		}),
	}
end

local function InExperienceDetailsPrompt(props)
	local scaledValue = useScaledValue(260)

	return React.createElement(Sheet.Root, {
		ref = props.focusRootRef,
		sheetRef = if FFlagLuaAppIedpOverlayAndNavigationFix then props.sheetRef else nil,
		preferCenterSheet = true,
		snapPoints = { scaledValue },
		onClose = props.onClose,
	}, sheetChildren(props))
end

return InExperienceDetailsPrompt