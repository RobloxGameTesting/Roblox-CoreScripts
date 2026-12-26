local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED
local useTokens = Foundation.Hooks.useTokens

local TextKeys = require(ProfileQRCode.Common.TextKeys)
local useLocalization = Localization.Hooks.useLocalization
local useLocalUserInfo = require(ProfileQRCode.Utils.useLocalUserInfo)

local function FriendAcceptedSnackbar(props)
	local localUserInfo = useLocalUserInfo(props.acceptedFriendUserId)
	local tokens = useTokens()

	local displayName = if localUserInfo then localUserInfo.displayName or localUserInfo.username else nil

	local localization = useLocalization({
		nowTrusted = { TextKeys.NowTrusted, username = displayName },
		friendAdded = TextKeys.QRFriendAdded,
	})

	React.useEffect(function()
		local thread = task.delay(5, function()
			if props.onDismissed then
				props.onDismissed()
			end
		end)
		return function()
			task.cancel(thread)
		end
	end, { props.onDismissed, props.acceptedFriendUserId })

	return React.createElement(
		View,
		{ tag = "size-full", ZIndex = 101 },
		{
			Message = React.createElement(Snackbar_DEPRECATED, {
				title = if props.newFriendIsTrusted then localization.nowTrusted else localization.friendAdded,
				Position = UDim2.new(0.5, 0, 1, -tokens.Size.Size_500),
				AnchorPoint = Vector2.new(0.5, 1),
			}),
		}
	)
end

return FriendAcceptedSnackbar