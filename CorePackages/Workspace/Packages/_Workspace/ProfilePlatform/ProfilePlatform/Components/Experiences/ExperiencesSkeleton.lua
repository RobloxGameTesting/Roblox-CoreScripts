local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local SquareCollectionGridView = require(ProfilePlatform.BaseComponents.CollectionGridViews.SquareCollectionGridView)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local Foundation = require(parent.Foundation)
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local View = Foundation.View
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset

local overrides = { numColumns = 3 }

local function getTextSizeAdjustedSquareExperienceTileHeight(textSizeOffset: number) -- 1 equivalent call inferred from this helper
	return function(x: number): number
		return x + 80 + textSizeOffset * 3
	end
end

local function ExperiencesSkeleton(props)
	local localization = useLocalization({ experiences = TextKeys.Experiences })

	local textSizeOffset = useTextSizeOffset()
	local textSizeAdjustedSquareExperienceTileHeight = React.useMemo(function()
		return getTextSizeAdjustedSquareExperienceTileHeight(textSizeOffset) -- inferred equivalent call
	end, { textSizeOffset })

	local renderItem = React.useCallback(function(_, layoutOrder: number, size)
		return React.createElement(View, {
			tag = "col gap-small radius-medium",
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
				Size = UDim2.fromScale(0.8, 0.18),
				radius = Radius.Medium,
			}),
			ButtonSkeleton = React.createElement(Skeleton, {
				LayoutOrder = 3,
				Size = UDim2.fromScale(0.6, 0.08),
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

	return React.createElement(SquareCollectionGridView, {
		layoutOrder = props.layoutOrder,
		items = items,
		renderItem = renderItem,
		getItemHeight = textSizeAdjustedSquareExperienceTileHeight,
		title = localization.experiences,
		overrides = overrides,
	})
end

return ExperiencesSkeleton