local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local ThirdPartyChatSettingsLoaded = require(AppChat.Actions.ThirdPartyChatSettingsLoaded)

local function AppChatRemoveThirdPartyRestriction()
	local dispatch = useDispatch()
	React.useEffect(function()
		if dispatch then
			dispatch(ThirdPartyChatSettingsLoaded(Enum.ChatRestrictionStatus.NotRestricted))
		end
	end, { dispatch })
	return nil
end

return AppChatRemoveThirdPartyRestriction