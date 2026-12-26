local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local Foundation = require(parent.Foundation)
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local View = Foundation.View
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset
local GameCollections = require(parent.GameCollections)
local CollectionCarousel = require(parent.CollectionViews).CollectionCarousel
local useGetGameTileHeight = GameCollections.useGetGameTileHeight
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens

local function EventsSkeleton(props)
	local localization = useLocalization({ events = TextKeys.EventsListTitle })

	local textSizeOffset = useTextSizeOffset()
	local designTokens = useDesignTokens()
	local getItemHeight = useGetGameTileHeight(
		false,
		"Event",
		true,
		false,
		false,
		textSizeOffset,
		designTokens.Size.Size_700 + designTokens.Size.Size_200
	)

	local renderItem = React.useCallback(function(_, layoutOrder: number, size)
		return React.createElement(View, {
			tag = "col gap-medium radius-medium",
			LayoutOrder = layoutOrder,
			Size = size,
		}, {
			ThumbnailSkeleton = React.createElement(Skeleton, {
				LayoutOrder = 1,
				Size = UDim2.fromScale(1, 0.6),
				radius = Radius.Medium,
			}),
			NameSkeleton = React.createElement(Skeleton, {
				LayoutOrder = 2,
				Size = UDim2.fromScale(0.8, 0.15),
				radius = Radius.Medium,
			}),
			ButtonSkeleton = React.createElement(Skeleton, {
				LayoutOrder = 3,
				Size = UDim2.fromScale(1, 0.1),
				radius = Radius.Medium,
			}),
		}), "Skeleton_" .. layoutOrder
	end, {})

	local items = React.useMemo(function()
		local result = {}
		for i = 1, props.numSkeletons do
			table.insert(result, i)
		end
		return result
	end, { props.numSkeletons })

	return React.createElement(CollectionCarousel, {
		scrollingFrameRef = nil,
		title = localization.events,
		hideHeaderButton = true,
		items = items,
		renderItem = renderItem,
		getItemHeight = getItemHeight,
		numColumns = 1,
		columnGap = designTokens.Size.Size_300,
		fractionalItemAmount = 0.33,
		sideMargin = 0,
	})
end

return EventsSkeleton