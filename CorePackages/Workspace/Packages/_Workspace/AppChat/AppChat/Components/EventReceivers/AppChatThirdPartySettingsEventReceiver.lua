local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useProperty = require(parent.GuiObjectUtils).useProperty
local ThirdPartyChatSettingsLoaded = require(AppChat.Actions.ThirdPartyChatSettingsLoaded)
local ThirdPartyUserService = game:GetService("ThirdPartyUserService")

local function AppChatThirdPartySettingsEventReceiver()
	local dispatch = useDispatch()
	local property = useProperty(ThirdPartyUserService, "FriendCommunicationRestrictionStatus")
	local preferredInput = Responsive.usePreferredInput()
	React.useEffect(function()
		if dispatch and property then
			local currentProperty = property

			if preferredInput ~= Responsive.Input.Directional and property == Enum.ChatRestrictionStatus.Unknown then
				currentProperty = Enum.ChatRestrictionStatus.NotRestricted
			end
			dispatch(ThirdPartyChatSettingsLoaded(currentProperty))
		end
	end, { dispatch, property, preferredInput })
	return nil
end

return AppChatThirdPartySettingsEventReceiver