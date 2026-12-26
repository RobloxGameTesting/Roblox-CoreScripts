local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local TextKeys = require(ProfilePlatform.Common.TextKeys)

local UIBlox = require(parent.UIBlox)
local PlayerContext = UIBlox.App.Indicator.PlayerContext

local function ContextualPlayedTogether(props)
	local experienceName = props.experienceName

	local localization = useLocalization({
		playedTogetherText = if experienceName ~= ""
			then { TextKeys.PlayedTogetherInGameDescription, experience_name = experienceName }
			else TextKeys.PlayedTogether,
	})

	return React.createElement(PlayerContext, { text = localization.playedTogetherText })
end

return ContextualPlayedTogether