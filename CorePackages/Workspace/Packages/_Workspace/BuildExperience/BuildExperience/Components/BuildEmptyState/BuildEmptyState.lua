local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Players = game:GetService("Players")

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperienceCompactEmptyState = require(BuildExperience.Flags.FFlagBuildExperienceCompactEmptyState)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local useTokens = Foundation.Hooks.useTokens

local function BuildEmptyState(props)
	local localPlayer = Players.LocalPlayer
	local displayName = if localPlayer then localPlayer.DisplayName else ""
	local localization = useLocalization({
		newUserSubline = LocalizationStrings.BUILD_NEW_USER_SUBLINE,
		newUserTitle = LocalizationStrings.BUILD_NEW_USER_TITLE,
		subline = LocalizationStrings.BUILD_SUBLINE,
		title = if displayName ~= ""
			then {
				LocalizationStrings.BUILD_GREETING_WITH_NAME,
				DISPLAY_NAME = displayName,
			}
			else LocalizationStrings.BUILD_GREETING,
	})
	local tokens = useTokens()
	local size_
	if FFlagBuildExperienceCompactEmptyState and props.isCompact == true then
		size_ = tokens.Size.Size_1200
	else
		size_ = tokens.Size.Size_1400
	end

	local subline, message

	if props.isNewBuildUser == true then
		subline = localization.newUserSubline
		message = props.message or localization.newUserTitle
	else
		subline = localization.subline
		message = props.message or localization.title
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-center gap-small auto-xy",
		testId = props.testId or "BuildEmptyState",
	}, {
		Nebula = React.createElement(Icon, {
			LayoutOrder = 1,
			name = IconName.Nebula,
			size = size_,
			style = tokens.Color.Content.Emphasis,
			testId = FFlagBuildExperienceCompactEmptyState and "BuildEmptyState.Icon" or nil,
		}),
		Headings = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col align-x-center gap-xxsmall auto-xy" },
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = message,
					tag = "auto-xy text-heading-small content-emphasis",
				}),
				Subline = if props.message == nil
					then React.createElement(Text, {
						LayoutOrder = 2,
						Text = subline,
						tag = "auto-xy text-body-medium content-default",
					})
					else nil,
			}
		),
	})
end

return BuildEmptyState