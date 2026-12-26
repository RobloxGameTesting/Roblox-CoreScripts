local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local FFlagAppChatUseProfileFrameThumbnail = require(AppChat.Flags.FFlagAppChatUseProfileFrameThumbnail)

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local GetTextSize = require(parent.Style).GetTextSize

local useSignalState = SignalsReact.useSignalState

local GetSelectedUsersStore = require(AppChat.Stores.GetSelectedUsersStore)
local useUserData = require(AppChat.Hooks.useUserData)

local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local useIsRobloxSubscriber = require(parent.UserProfiles).Hooks.useIsRobloxSubscriber
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local DomLocators = require(AppChat.Utils.DomLocators)

local function noOp() end

local text = string.rep("W", 20)

local function fn(p)
	local userData = useUserData(p.userId)
	local tokens = Foundation.Hooks.useTokens()

	local isRobloxSubscriber = useIsRobloxSubscriber(if FFlagEnableBlackbirdCheck then p.userId else nil)

	local selectedUsersStore = GetSelectedUsersStore(false)
	local isChecked = useSignalState(selectedUsersStore.getIsUserSelected(p.userId))

	local onActivated = React.useCallback(function()
		selectedUsersStore.toggleUserId(p.userId)
	end, { p.userId })

	local udim = React.useMemo(function(): UDim2
		local textSize = GetTextSize(
			text,
			tokens.Typography.TitleLarge.FontSize,
			tokens.Typography.TitleLarge.Font,
			Vector2.zero
		)
		return UDim2.fromOffset(textSize.X, textSize.Y)
	end, { tokens.Typography.TitleLarge.Font, tokens.Typography.TitleLarge.FontSize })

	local udim_2 = React.useMemo(function(): UDim2
		local textSize = GetTextSize(
			"Roblox Studio",
			tokens.Typography.CaptionMedium.FontSize,
			tokens.Typography.CaptionMedium.Font,
			Vector2.zero
		)
		return UDim2.fromOffset(textSize.X, textSize.Y)
	end, { tokens.Typography.CaptionMedium.Font, tokens.Typography.CaptionMedium.FontSize })

	local state
	if FFlagDebugAppChatEnableDomLocators then
		local setState
		state, setState = React.useState("")
		React.__subscribeToBinding(userData.username, function(p)
			setState(p)
		end)
	end

	return React.createElement(
		Foundation.View,
		{
			tag = "row size-full-0 auto-y stroke-muted stroke-thin gap-medium padding-x-medium padding-y-small align-y-center",
			onActivated = onActivated,
			testId = if FFlagDebugAppChatEnableDomLocators
				then DomLocators.selectChatMembersUserCellWithCheckbox(state, isChecked)
				else nil,
		},
		{
			Avatar = React.createElement(Foundation.Avatar, {
				userId = userData.id,
				userPresence = userData.presence,
				size = Foundation.Enums.InputSize.Medium,
				backgroundStyle = tokens.Color.Shift.Shift_300,
				includeProfileFrame = FFlagAppChatUseProfileFrameThumbnail,
				LayoutOrder = 1,
			}),

			UserInfo = React.createElement(
				Foundation.View,
				{ tag = "col fill auto-y clip", LayoutOrder = 2 },
				{
					UserDataSkeleton = React.createElement(Foundation.Skeleton, {
						Size = UDim2.new(udim.X, udim.Y + udim_2.Y),
						Visible = userData.isLoading,
						LayoutOrder = 1,
					}),
					DisplayNameRow = if FFlagEnableBlackbirdCheck
						then React.createElement(Foundation.View, {
							tag = "row auto-xy align-y-center gap-xsmall",
							LayoutOrder = 1,
							Visible = userData.isLoading:map(function(value)
								return not value
							end),
						}, {
							DisplayName = React.createElement(Foundation.Text, {
								tag = "auto-xy text-title-large text-truncate-end content-emphasis",
								Text = userData.combinedName,
								LayoutOrder = 1,
							}),
							SubscriptionBadge = if isRobloxSubscriber
								then React.createElement(Foundation.Icon, {
									LayoutOrder = 2,
									name = Foundation.Enums.IconName.RobloxPlus,
									size = Foundation.Enums.IconSize.Small,
									style = tokens.Color.Content.Emphasis,
								})
								else nil,
						})
						else nil,

					DisplayName = if not FFlagEnableBlackbirdCheck
						then React.createElement(Foundation.Text, {
							tag = "auto-xy text-title-large text-truncate-end content-emphasis",
							Text = userData.combinedName,
							LayoutOrder = 1,
							Visible = userData.isLoading:map(function(value)
								return not value
							end),
						})
						else nil,

					PresenceText = React.createElement(Foundation.Text, {
						tag = "auto-xy text-caption-medium text-truncate-end content-muted",
						Text = userData.presenceText,
						LayoutOrder = 3,
						Visible = userData.isLoading:map(function(value)
							return not value
						end),
					}),
				}
			),

			CheckboxContainer = React.createElement(Foundation.View, {
				tag = "auto-xy padding-x-medium",
				onActivated = noOp,
				isDisabled = true,
				LayoutOrder = 3,
				selection = { Selectable = false },
			}, {
				checkbox = React.createElement(Foundation.Checkbox, {
					label = "",
					isChecked = isChecked,
					size = Foundation.Enums.InputSize.XSmall,
					onActivated = noOp,
					Selectable = false,
				}),
			}),
		}
	)
end

return React.memo(fn)