local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Array = require(parent.LuauPolyfill).Array
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Skeleton = Foundation.Skeleton
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local Radius = Foundation.Enums.Radius

local FFlagShareSheetDesktopReadiness = require(ShareSheet.Flags.FFlagShareSheetDesktopReadiness)
local Recipient = require(ShareSheet.Recipients.Recipient)
local ShareSheetConstants = require(ShareSheet.ShareSheetConstants)
local ShareSheetRow = require(script.Parent.ShareSheetRow)
local ShareSheetItemContainer = require(script.Parent.ShareSheetItemContainer)
local getShareSheetRowLayout = require(script.Parent.getShareSheetRowLayout)

local Players = game:GetService("Players")

local function createSkeletonItems(props)
	local children = {}

	local count
	if FFlagShareSheetDesktopReadiness then
		count = props.rowLayout.visibleTileCount
	else
		count = ShareSheetConstants.FIntShareSheetNumAvatarSkeletons
	end

	for i = 1, count do
		local tileWidth = if FFlagShareSheetDesktopReadiness then props.rowLayout.getTileWidth(i) else nil
		children[`Skeleton{i}`] = React.createElement(View, {
			LayoutOrder = i,
			tag = {
				["col align-x-center gap-small auto-y"] = true,
				["size-1700-0"] = not FFlagShareSheetDesktopReadiness,
			},
			Size = if FFlagShareSheetDesktopReadiness then UDim2.fromOffset(tileWidth, 0) else nil,
		}, {
			Avatar = React.createElement(View, {
				LayoutOrder = 1,
				tag = { ["size-full-1700"] = not FFlagShareSheetDesktopReadiness },
				Size = if FFlagShareSheetDesktopReadiness then UDim2.fromOffset(tileWidth, tileWidth) else nil,
				testId = "share-sheet-avatar-skeleton-container",
			}, {
				Skeleton = React.createElement(Skeleton, {
					radius = Radius.Circle,
					testId = "share-sheet-avatar-skeleton",
				}),
			}),
			Text = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "size-full-400", testId = "share-sheet-text-skeleton-container" },
				{
					Skeleton = React.createElement(Skeleton, {
						radius = Radius.Medium,
						testId = "share-sheet-text-skeleton",
					}),
				}
			),
		})
	end

	return children
end

local function getRecipientsToShow(props)
	local recipients = props.socialRowRecipients.recipients
	local function isSelected(recipient): boolean -- 1 equivalent call inferred from this helper
		return props.selectedConversationIds[recipient.id] == true
	end
	local v = props.rowLayout.maxTileCount - 1
	local v2 = v - #Array.filter(recipients, isSelected)

	return Array.filter(recipients, function(recipient): boolean
		if isSelected(recipient) then -- inferred equivalent call
			return true
		end
		v2 -= 1
		return v2 >= 0
	end)
end

local function ShareSheetRecipientItem(props)
	local id = props.recipient.id
	local onActivated = React.useCallback(function()
		props.onConversationActivated(id)
	end, { id, props.onConversationActivated })
	local participantIds = Recipient.getParticipantIds(props.recipient, props.localUserId)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return Recipient.getName(props.recipient, p)
		end)
	end, { props.recipient })
	local label = SignalsReact.useSignalState(computed)

	return React.createElement(ShareSheetItemContainer, {
		primaryUserId = participantIds[1] or props.localUserId,
		secondUserId = participantIds[2],
		isSelected = props.isSelected,
		label = label,
		onActivated = onActivated,
		width = if FFlagShareSheetDesktopReadiness then props.width else nil,
		LayoutOrder = props.LayoutOrder,
	})
end

local function ShareSheetSocialRow(props)
	local userId = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId or 0)
	local localization = useLocalization({ more = "CommonUI.Features.Label.More" })
	local skeletonItems = {}

	local v

	if props.isLoading or props.socialRowRecipients.isLoading then
		skeletonItems = createSkeletonItems(if FFlagShareSheetDesktopReadiness then props else nil)
		v = if FFlagShareSheetDesktopReadiness then props.rowLayout.visibleTileCount else nil
	else
		local recipients
		if FFlagShareSheetDesktopReadiness then
			recipients = getRecipientsToShow(props)
		else
			recipients = props.socialRowRecipients.recipients
		end
		for layoutOrder, recipient in recipients do
			skeletonItems[recipient.id] = React.createElement(ShareSheetRecipientItem, {
				recipient = recipient,
				isSelected = props.selectedConversationIds[recipient.id] == true,
				localUserId = userId,
				onConversationActivated = props.onConversationActivated,
				width = if FFlagShareSheetDesktopReadiness then props.rowLayout.getTileWidth(layoutOrder) else nil,

				LayoutOrder = layoutOrder,
			})
		end

		v = if FFlagShareSheetDesktopReadiness then #recipients + 1 else nil
		skeletonItems.More = React.createElement(ShareSheetItemContainer, {
			icon = IconName.ThreeDotsHorizontal,
			label = localization.more,
			onActivated = props.onMoreActivated,
			width = if FFlagShareSheetDesktopReadiness then props.rowLayout.getTileWidth(v) else nil,
			LayoutOrder = #recipients + 1,
		})
	end

	return React.createElement(
		ShareSheetRow,
		{
			LayoutOrder = props.LayoutOrder,
			margin = if FFlagShareSheetDesktopReadiness then props.rowLayout.margin else nil,
			gap = if FFlagShareSheetDesktopReadiness then props.rowLayout.gap else nil,
			isScrollingEnabled = if FFlagShareSheetDesktopReadiness then props.rowLayout.isScrollingEnabled(v) else nil,
		},
		skeletonItems
	)
end

return ShareSheetSocialRow