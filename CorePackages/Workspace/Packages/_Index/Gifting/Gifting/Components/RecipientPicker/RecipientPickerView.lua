local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local GiftSheetLayoutView = require(script.Parent.Parent.GiftSheetLayout.GiftSheetLayoutView)
local GiftStateView = require(script.Parent.Parent.GiftState.GiftStateView)
local RecipientRowView = require(script.Parent.RecipientRowView)

local InputSize = Foundation.Enums.InputSize
local SearchInputShape = Foundation.Enums.SearchInputShape

local snapPoints = { 0.93 }

local function RecipientPickerView(props)
	local children = React.useMemo(function()
		local children = {}
		for layoutOrder, row in props.rows do
			children[`Recipient_{row.userId}`] = React.createElement(RecipientRowView, {
				userId = row.userId,
				displayName = row.displayName,
				username = row.username,
				isAvailable = row.isAvailable,
				unavailableLabel = props.unavailableLabel,
				avatarBackgroundStyle = props.avatarBackgroundStyle,
				onActivated = function()
					props.onRecipientSelected(row.userId)
				end,
				LayoutOrder = layoutOrder,
			})
		end
		return children
	end, { props.rows, props.avatarBackgroundStyle, props.onRecipientSelected, props.unavailableLabel })

	local content = React.createElement(
		Foundation.View,
		{ tag = "col gap-medium size-full-0 auto-y" },
		{
			Search = if props.isSearchVisible
				then React.createElement(Foundation.SearchInput, {
					text = props.searchText,
					placeholder = props.searchPlaceholder,
					onChanged = props.onSearchChanged,
					size = InputSize.Medium,
					shape = SearchInputShape.Pill,
					width = UDim.new(1, 0),
					testId = "recipient-picker-search",
					LayoutOrder = 1,
				})
				else nil,

			SectionTitle = if not props.state
				then React.createElement(Foundation.Text, {
					tag = "size-full-0 auto-y text-title-medium text-align-x-left content-emphasis",
					Text = props.sectionTitle,
					testId = "recipient-picker-section-title",
					LayoutOrder = 2,
				})
				else nil,

			Body = React.createElement(
				Foundation.View,
				{ tag = "col size-full-0 auto-y", LayoutOrder = 3 },
				{
					State = if props.state then React.createElement(GiftStateView, props.state) else nil,
					RecipientList = if not props.state
						then React.createElement(
							Foundation.View,
							{ tag = "col size-full-0 auto-y", LayoutOrder = 1 },
							children
						)
						else nil,
				}
			),
		}
	)

	return React.createElement(GiftSheetLayoutView, {
		isOpen = props.isOpen,
		titleText = props.titleText,
		content = content,
		snapPoints = snapPoints,
		centerSheetHeight = 1,
		onClose = props.onClose,
	})
end

return React.memo(RecipientPickerView)