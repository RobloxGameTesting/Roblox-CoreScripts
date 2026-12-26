local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local DialogSize = Foundation.Enums.DialogSize
local Divider = Foundation.Divider
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local FFlagShareSheetDesktopReadiness = require(ShareSheet.Flags.FFlagShareSheetDesktopReadiness)
local FFlagShareSheetOmitsEmptyActions = require(ShareSheet.Flags.FFlagShareSheetOmitsEmptyActions)

local FIntShareSheetPeoplePickerEnabledSnapPointHundredthsPercent = require(ShareSheet.ShareSheetConstants).FIntShareSheetPeoplePickerEnabledSnapPointHundredthsPercent
local PeoplePicker = require(ShareSheet.Components.PeoplePicker)
local ShareSheetActionRow = require(script.Parent.ShareSheetActionRow)
local useMeasuredRows = require(script.Parent.useMeasuredRows)
local ShareSheetSocialRow = require(script.Parent.ShareSheetSocialRow)
local ShareSendRow = require(script.Parent.ShareSendRow)
local Recipient = require(ShareSheet.Recipients.Recipient)
local RecipientSource = require(ShareSheet.Recipients.RecipientSource)
local ShareSheetTelemetry = require(ShareSheet.telemetry.ShareSheetTelemetry)

local function setDefaultContentScrollingFrameRef(state)
	if state then
		state.AutomaticSize = Enum.AutomaticSize.Y
		state.ScrollBarThickness = 0
	end
end

local function setPeoplePickerContentScrollingFrameRef(state)
	if state then
		state.AutomaticSize = Enum.AutomaticSize.None
		state.ScrollBarThickness = 0
	end
end

local function ShareSheetView(props)
	local hasKey = next(props.selectedConversationIds) ~= nil or props.isSending == true
	local peoplePicker = props.peoplePicker
	local isPeoplePickerDisplayed = props.isPeoplePickerDisplayed

	local v = if FFlagShareSheetOmitsEmptyActions then hasKey or not isPeoplePickerDisplayed else nil

	local measuredRows = if FFlagShareSheetDesktopReadiness then useMeasuredRows() else nil

	local v2
	if FFlagShareSheetDesktopReadiness then
		v2 = measuredRows.isLayoutReady and not isPeoplePickerDisplayed and not hasKey
	end

	local snapPoints
	local centerSheetHeight
	if isPeoplePickerDisplayed then
		local v3 = FIntShareSheetPeoplePickerEnabledSnapPointHundredthsPercent / 10000
		snapPoints = { v3 }
		centerSheetHeight = v3
	end
	local onClose = React.useCallback(function()
		props.onCloseWithReason(ShareSheetTelemetry.CloseReason.UserDismissed)
	end, { props.onCloseWithReason })

	local createElement = React.createElement
	local root = Sheet.Root
	local props2 = {
		centerSheetHeight = centerSheetHeight,
		isOpen = props.isOpen,
		onClose = onClose,
		preferCenterSheet = true,
		size = if FFlagShareSheetDesktopReadiness then DialogSize.Large else nil,
		snapPoints = snapPoints,
	}
	local header = React.createElement(
		Sheet.Header,
		{
			hasCloseAffordance = not isPeoplePickerDisplayed,
		},
		if isPeoplePickerDisplayed then {
			Picker = React.createElement(PeoplePicker.PeoplePickerHeader, peoplePicker.headerProps),
		} else {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.shareLabel,
				tag = "auto-xy text-heading-small content-emphasis",
			}),
		}
	)
	local reactCreateElement = React.createElement
	local content = Sheet.Content
	local props3 = {
		scrollingFrameRef = if isPeoplePickerDisplayed
			then setPeoplePickerContentScrollingFrameRef
			else setDefaultContentScrollingFrameRef,

		isContentFullBleed = not isPeoplePickerDisplayed,
	}
	local createElement2 = React.createElement

	local props4 = {
		tag = {
			["col size-full"] = isPeoplePickerDisplayed,
			["col size-full-0 auto-y"] = not isPeoplePickerDisplayed,
			["gap-xlarge"] = not isPeoplePickerDisplayed,
		},
		onAbsoluteSizeChanged = if FFlagShareSheetDesktopReadiness and not isPeoplePickerDisplayed
			then measuredRows.onAbsoluteSizeChanged
			else nil,
	}
	local children

	if isPeoplePickerDisplayed then
		children = {
			PeoplePicker = React.createElement(PeoplePicker.PeoplePickerList, peoplePicker.listProps),
		}
	else
		children = {
			SocialRow = if FFlagShareSheetDesktopReadiness and props.shouldShowSocialRow and not measuredRows.isLayoutReady
				then React.createElement(
					View,
					{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 1, testId = "share-sheet-rows-loading" },
					{
						Tile = React.createElement(View, { tag = "size-full-1700", LayoutOrder = 1 }),
						Label = React.createElement(Text, {
							tag = "size-full-0 auto-y text-body-small",
							Text = " ",
							LayoutOrder = 2,
						}),
					}
				)
				elseif props.shouldShowSocialRow then React.createElement(ShareSheetSocialRow, {
					socialRowRecipients = props.socialRowRecipients,
					isLoading = props.isSocialRowLoading,
					onConversationActivated = props.onConversationActivated,
					onMoreActivated = props.onMoreActivated,
					selectedConversationIds = props.selectedConversationIds,
					rowLayout = if FFlagShareSheetDesktopReadiness then measuredRows.layout else nil,
					LayoutOrder = 1,
				})
				else nil,

			RowDivider = if props.shouldShowSocialRow
				then React.createElement(Divider, {
					LayoutOrder = 2,
					testId = "share-sheet-row-divider",
				})
				else nil,

			ActionRow = if FFlagShareSheetDesktopReadiness and v2
				then React.createElement(ShareSheetActionRow, {
					canShare = props.canShareLink,
					context = props.context,
					recipientSource = props.recipientSource,
					telemetryId = props.telemetryId,
					url = props.url,
					rowLayout = measuredRows.layout,
					LayoutOrder = 3,
				})
				else nil,
		}
	end

	local children2 = {
		ContentLayout = createElement2(View, props4, children),
	}
	local children3 = {
		Header = header,
		Content = reactCreateElement(content, props3, children2),

		Actions = if (if FFlagShareSheetDesktopReadiness then hasKey else not FFlagShareSheetOmitsEmptyActions or v)
			then React.createElement(Sheet.Actions, nil, {
				Footer = if hasKey then React.createElement(ShareSendRow, {
						isLoading = props.isSending,
						label = props.sendLabel,
						messagePlaceholder = props.messagePlaceholder,
						onActivated = props.onSendActivated,
						onFocusGained = props.onComposerFocused,
					})
					elseif not FFlagShareSheetDesktopReadiness and not isPeoplePickerDisplayed
					then React.createElement(ShareSheetActionRow, {
						canShare = props.canShareLink,
						context = props.context,
						recipientSource = props.recipientSource,
						telemetryId = props.telemetryId,
						url = props.url,
						rowLayout = nil,
						LayoutOrder = nil,
					})
					else nil,
			})
			else nil,
	}
	return createElement(root, props2, children3)
end

return ShareSheetView