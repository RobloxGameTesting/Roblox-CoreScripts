local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local FFlagAppChatUseProfileFrameThumbnail = require(AppChat.Flags.FFlagAppChatUseProfileFrameThumbnail)

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local GetSelectedUsersStore = require(AppChat.Stores.GetSelectedUsersStore)
local useUserData = require(AppChat.Hooks.useUserData)

local function MemberEntry(props)
	local tokens = useTokens()
	local selectedUsersStore = GetSelectedUsersStore(false)
	local signalState = useSignalState(selectedUsersStore.getSelectedUserIdAtIndex(props.index))

	local userData = useUserData(signalState or "")

	local callback = React.useCallback(function()
		if signalState then
			selectedUsersStore.removeUserId(signalState)
		end
	end, { signalState })

	return React.createElement(Foundation.View, {
		tag = "auto-xy",
		onActivated = if signalState then callback else nil,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		LayoutOrder = props.index,
	}, {
		UserContainer = React.createElement(
			Foundation.View,
			{ tag = "col size-0-full auto-x flex-x-fill align-x-center gap-xsmall" },
			{
				Avatar = if signalState
					then React.createElement(Foundation.Avatar, {
						userId = userData.id,
						userPresence = userData.presence,
						size = Foundation.Enums.InputSize.Large,
						backgroundStyle = tokens.Color.Shift.Shift_300,
						includeProfileFrame = FFlagAppChatUseProfileFrameThumbnail,
						LayoutOrder = 1,
					})
					else React.createElement(Foundation.Image, {
						tag = "content-emphasis",
						Image = "rbxasset://textures/ui/LuaChatV2/ic-friend-empty-border.png",
						aspectRatio = {
							AspectRatio = 1,
							AspectType = Enum.AspectType.FitWithinMaxSize,
							DominantAxis = Enum.DominantAxis.Height,
						},
						Size = UDim2.fromOffset(tokens.Size.Size_1200, tokens.Size.Size_1200),
						LayoutOrder = 1,
					}),
				Label = React.createElement(Foundation.Text, {
					tag = "auto-y text-truncate-end text-caption-small",
					Text = userData.combinedName,
					textStyle = tokens.Color.Content.Default,
					fontStyle = tokens.Typography.CaptionSmall,
					LayoutOrder = 2,
				}),
			}
		),
		RemoveIcon = if signalState
			then React.createElement(
				Foundation.View,
				{ tag = "auto-xy position-top-right anchor-top-right bg-over-media-0 radius-circle", ZIndex = 2 },
				{
					Icon = React.createElement(Foundation.Icon, {
						style = tokens.Color.Content.Emphasis,
						name = Foundation.Enums.IconName.CircleX,
						variant = Foundation.Enums.IconVariant.Filled,
						size = Foundation.Enums.IconSize.Small,
						ZIndex = 2,
					}),
				}
			)
			else nil,
	})
end

return React.memo(MemberEntry)