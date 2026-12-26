local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UserTile = require(parent.UserTile)

local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local Radius = Foundation.Enums.Radius
local userTile = UserTile.UserTile
local LayoutMode = UserTile.LayoutMode
local useTokens = Foundation.Hooks.useTokens

local function getItemLayoutMetrics(tokens) -- 1 equivalent call inferred from this helper
	local size_1400 = tokens.Size.Size_1400
	local small = tokens.Padding.Small
	local xSmall = tokens.Padding.XSmall

	return {
		avatarSize = size_1400,
		rowVerticalPadding = small,
		wrapperVerticalPadding = xSmall,
		estimatedRowHeight = size_1400 + 2 * small + 2 * xSmall,
	}
end

local function PeoplePickerListItem(props)
	local tokens = useTokens()
	local itemLayoutMetrics = getItemLayoutMetrics(tokens) -- inferred equivalent call

	local testId = props.testId or "people-picker-list-item"
	local isLoading = props.isLoading == true
	local leading = props.leading

	return React.createElement(
		View,
		{ tag = "col size-full-0 auto-y" },
		{
			Wrapper = React.createElement(View, {
				tag = "size-full-0 auto-y",
				padding = {
					top = UDim.new(0, itemLayoutMetrics.wrapperVerticalPadding),
					bottom = UDim.new(0, itemLayoutMetrics.wrapperVerticalPadding),
				},
			}, {
				Row = React.createElement(View, {
					tag = "row align-y-center gap-medium size-full-0 auto-y radius-medium",
					padding = {
						top = UDim.new(0, itemLayoutMetrics.rowVerticalPadding),
						bottom = UDim.new(0, itemLayoutMetrics.rowVerticalPadding),
					},
					onActivated = if isLoading then nil else props.onActivated,
					selection = { Selectable = not isLoading },
					testId = testId,
				}, {
					Leading = React.createElement(View, {
						Size = UDim2.fromOffset(itemLayoutMetrics.avatarSize, itemLayoutMetrics.avatarSize),
						LayoutOrder = 1,
						testId = if leading.secondUserId then `{testId}--avatar-pile` else `{testId}--avatar`,
					}, {
						Tile = if isLoading
							then React.createElement(Skeleton, {
								radius = Radius.Circle,
								testId = `{testId}--avatar-skeleton`,
							})
							else React.createElement(userTile, {
								userId = leading.userId,
								facePileSecondUserId = leading.secondUserId,
								layoutMode = LayoutMode.compact,
								userPresenceType = leading.userPresence,
							}),
					}),
					Content = React.createElement(
						View,
						{ tag = "row align-y-center fill gap-medium auto-y", LayoutOrder = 2 },
						{
							TextContainer = React.createElement(
								View,
								{ tag = "col fill gap-xsmall auto-y", LayoutOrder = 1 },
								{
									Title = if isLoading
										then React.createElement(
											View,
											{ tag = "size-full-500", LayoutOrder = 1 },
											{
												Shimmer = React.createElement(Skeleton, {
													Size = UDim2.new(0.5, 0, 1, 0),
													radius = Radius.Small,
													testId = `{testId}--title-skeleton`,
												}),
											}
										)
										else React.createElement(Text, {
											Text = props.title,
											tag = "size-full-0 auto-y text-title-large text-wrap text-align-x-left content-emphasis",
											LayoutOrder = 1,
										}),
									Description = if isLoading then React.createElement(
											View,
											{ tag = "size-full-400", LayoutOrder = 2 },
											{
												Shimmer = React.createElement(Skeleton, {
													Size = UDim2.new(0.3, 0, 1, 0),
													radius = Radius.Small,
													testId = `{testId}--description-skeleton`,
												}),
											}
										)
										elseif props.description ~= nil then React.createElement(Text, {
											Text = props.description,
											tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-split",
											LayoutOrder = 2,
										})
										else nil,
								}
							),

							Trailing = if props.trailing ~= nil and not isLoading
								then React.createElement(
									View,
									{ tag = "align-x-center align-y-center auto-xy", LayoutOrder = 2 },
									props.trailing
								)
								else nil,
						}
					),
				}),
			}),
		}
	)
end

return {
	getItemLayoutMetrics = getItemLayoutMetrics,
	Item = PeoplePickerListItem,
}