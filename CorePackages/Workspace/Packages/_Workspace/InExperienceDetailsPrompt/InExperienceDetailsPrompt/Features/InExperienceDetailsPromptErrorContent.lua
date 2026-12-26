local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Icon = Foundation.Icon
local Enums = Foundation.Enums
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization

local EnumGameDetailErrorTypes = require(parent.DiscoveryTypes).EnumGameDetailErrorTypes

local function getErrorDisplayMessage(errorType: string, localization) -- 1 equivalent call inferred from this helper
	if errorType == EnumGameDetailErrorTypes.ExperienceUnavailable then
		return localization.experienceUnavailable
	end
	return localization.noInternet
end

local function InExperienceDetailsPromptErrorContent(props)
	local tokens = useTokens()

	local localization = useLocalization({
		experienceUnavailable = "Feature.GamePage.QuickLaunch.LaunchError.TemporarilyUnavailable",
		noInternet = "Feature.EmptyStatePage.Message.NoInternet",
	})

	local errorDisplayMessage = getErrorDisplayMessage(props.errorType, localization) -- inferred equivalent call

	return React.createElement(
		View,
		{ tag = "col size-full-0 auto-y items-center gap-medium padding-bottom-large padding-top-large" },
		{
			Icon = React.createElement(Icon, {
				name = Enums.IconName.TriangleExclamation,
				size = tokens.Size.Size_1700,
				layoutOrder = 1,
			}),
			Message = React.createElement(Text, {
				Text = errorDisplayMessage,
				tag = "text-body-large size-full-0 auto-y text-center text-wrap",
				layoutOrder = 2,
			}),
		}
	)
end

return InExperienceDetailsPromptErrorContent