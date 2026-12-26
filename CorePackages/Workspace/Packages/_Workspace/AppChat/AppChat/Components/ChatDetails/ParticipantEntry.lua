local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local FFlagAppChatUseProfileFrameThumbnail = require(AppChat.Flags.FFlagAppChatUseProfileFrameThumbnail)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize

local useUserData = require(AppChat.Hooks.useUserData)
local useTokens = Foundation.Hooks.useTokens
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local useIsRobloxSubscriber = require(parent.UserProfiles).Hooks.useIsRobloxSubscriber

local text = string.rep("W", 20)

local v = { showDivider = true }

local function ParticipantEntry(entry)
	local union = Cryo.Dictionary.union(v, entry)
	local userData = useUserData(union.userId)
	local tokens = useTokens()

	local isRobloxSubscriber = useIsRobloxSubscriber(if FFlagEnableBlackbirdCheck then union.userId else nil)

	local callback = React.useCallback(function()
		if union.onActivated then
			union.onActivated()
		end
	end, { union.onActivated })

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

	return React.createElement(Foundation.View, {
		Name = "ParticipantEntryContainer",
		tag = {
			["row align-y-center gap-medium size-full padding-x-medium"] = true,
			["stroke-thin stroke-muted"] = union.showDivider,
		},
		onActivated = if union.onActivated then callback else nil,
	}, {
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
				DisplayName = if FFlagEnableBlackbirdCheck and isRobloxSubscriber
					then React.createElement(Foundation.View, {
						tag = "row align-y-center gap-xxsmall auto-xy",
						LayoutOrder = 1,
						Visible = userData.isLoading:map(function(value)
							return not value
						end),
					}, {
						NameText = React.createElement(Foundation.Text, {
							tag = "shrink auto-xy text-title-large text-truncate-end content-emphasis",
							Text = userData.combinedName,
							LayoutOrder = 1,
						}),
						SubscriptionBadge = React.createElement(Foundation.Icon, {
							LayoutOrder = 2,
							name = Foundation.Enums.IconName.RobloxPlus,
							size = Foundation.Enums.IconSize.Small,
							style = tokens.Color.Content.Emphasis,
						}),
					})
					else React.createElement(Foundation.Text, {
						tag = "auto-xy text-title-large text-truncate-end content-emphasis",
						Text = userData.combinedName,
						LayoutOrder = 1,
						Visible = userData.isLoading:map(function(value)
							return not value
						end),
					}),
				PresenceText = React.createElement(Foundation.Text, {
					tag = "auto-xy text-caption-medium text-truncate-end content-muted",

					Text = if union.statusText
						then userData.presenceText:map(function(value: string)
							return value .. " . " .. union.statusText
						end)
						else userData.presenceText,
					LayoutOrder = 3,
					Visible = userData.isLoading:map(function(value)
						return not value
					end),
				}),
			}
		),

		ChildrenContainer = if union.children
			then React.createElement(Foundation.View, {
				tag = "row align-x-right align-y-center auto-y",
				LayoutOrder = 3,
				selection = { Selectable = false },
				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			}, union.children)
			else nil,
	})
end

return React.memo(ParticipantEntry)