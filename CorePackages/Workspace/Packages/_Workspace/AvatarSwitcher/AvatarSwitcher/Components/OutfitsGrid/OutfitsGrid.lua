local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local VirtualizedList = require(parent.VirtualizedList)
local FlatList = VirtualizedList.FlatList

local OutfitsRow = require(AvatarSwitcher.Components.OutfitsRow)
local types = require(AvatarSwitcher.types)

local windowSize = game:DefineFastInt("AvatarSwitcherGridWindowSize", 10)
local initialNumToRender = game:DefineFastInt("AvatarSwitcherGridInitialNumToRender", 10)
local onEndReachedThreshold = game:DefineFastInt("AvatarSwitcherGridOnEndReachedThreshold", 200) / 100

local FFlagAvatarSwitcherUiFixes = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherUiFixes

local defineFastInt = if FFlagAvatarSwitcherUiFixes then game:DefineFastInt("AvatarSwitcherTileSize", 98) else 108

local function OutfitsGrid(props)
	local tokens = useTokens()

	local desiredItemsCount, setDesiredItemsCount = React.useState(3)

	React.useEffect(function()
		task.spawn(function()
			props.fetchNextOutfitsPage()
		end)
	end, {})

	local data = React.useMemo(function()
		local result = {}
		for i = 1, #props.outfits, desiredItemsCount do
			local list = { unpack(props.outfits, i, i + desiredItemsCount - 1) }
			table.insert(result, list)
		end
		return result
	end, { props.outfits, desiredItemsCount })

	local renderItem = React.useCallback(function(p)
		return React.createElement(OutfitsRow, {
			outfits = p.item,
			desiredItemsCount = desiredItemsCount,
			rowNumber = p.index,
			disabled = props.disabled,
		})
	end, { desiredItemsCount })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		setDesiredItemsCount(math.max(3, math.floor(x / defineFastInt)))
	end, {})

	return (React.createElement(Foundation.View, {
		tag = "size-full-full",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		padding = {
			left = UDim.new(0, -tokens.Padding.XXSmall),
			right = UDim.new(0, -tokens.Padding.XXSmall),
		},
	}, {
		ClipFrame = React.createElement(Foundation.View, {
			tag = "size-full-full clip",
			padding = {
				top = UDim.new(0, tokens.Padding.XXSmall),
				left = UDim.new(0, tokens.Padding.XXSmall),
				right = UDim.new(0, tokens.Padding.XXSmall),
			},
		}, {
			OutfitsList = React.createElement(FlatList, {
				renderItem = renderItem,
				data = data,
				onEndReached = props.fetchNextOutfitsPage,
				windowSize = windowSize,
				initialNumToRender = initialNumToRender,
				onEndReachedThreshold = onEndReachedThreshold,
				contentContainerStyle = { BackgroundTransparency = 1 },
				style = {
					BackgroundTransparency = 1,
					ScrollBarThickness = 0,
					ClipsDescendants = false,
				},
				ListFooterComponent = not props.lastPageReached and React.createElement(
					Foundation.View,
					{ tag = "size-0-full position-top-center padding-small" },
					{ React.createElement(Foundation.Loading) }
				),
			}),
		}),
	}))
end

return OutfitsGrid