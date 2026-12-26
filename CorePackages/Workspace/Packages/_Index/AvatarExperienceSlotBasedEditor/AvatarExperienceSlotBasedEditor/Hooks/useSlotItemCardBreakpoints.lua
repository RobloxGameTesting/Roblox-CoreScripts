local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMigrateBuilderIcons = AvatarExperienceFlags.FFlagAXMigrateBuilderIcons
local FFlagAXInventorySearchRestoreSelection = AvatarExperienceFlags.FFlagAXInventorySearchRestoreSelection

local function getItemWidth(x: number, visibleItemCount: number, itemGap: number): number -- 1 equivalent call inferred from this helper
	local product = (visibleItemCount - 1) * itemGap
	return math.floor((x - product) / visibleItemCount)
end

local function getItemCardWidthParameters(itemGap: number, responsive: string, orientation: string) -- 1 equivalent call inferred from this helper
	if
		responsive == Responsive.BreakpointConfig.Enum.Medium
		or orientation == Responsive.BreakpointConfig.Enum.Portrait
	then
		return {
			visibleItemCount = 6,
			itemGap = itemGap,
		}
	end

	return nil
end

local function useSlotItemCardBreakpoints(vector2: Vector2?)
	local tokens = useTokens()
	local responsive = Responsive.useResponsive()
	local orientation = Responsive.useOrientation()
	local small = tokens.Gap.Small
	local size_1600 = tokens.Size.Size_1600
	local size_2100 = tokens.Size.Size_2100

	local medium = tokens.Padding.Medium
	local size_1000 = tokens.Size.Size_1000
	local isPortrait = orientation == Responsive.BreakpointConfig.Enum.Portrait

	local sum = (if isPortrait then tokens.Typography.CaptionSmall else tokens.Typography.CaptionMedium).FontSize
		+ tokens.Gap.Small
	local v = if orientation == Responsive.BreakpointConfig.Enum.Portrait then size_1600 else size_2100

	local slotCardTotalHeight = v + sum + medium * 2
	local navigationFrameHeight = slotCardTotalHeight + size_1000

	local clearAllButtonStyles = {
		text = {
			Size = UDim2.fromScale(1, 0),
			fontStyle = tokens.Typography.CaptionMedium,
		},
	}

	local iconFrameStyles

	if isPortrait then
		iconFrameStyles = {
			Size = UDim2.fromOffset(tokens.Size.Size_500, tokens.Size.Size_500),
			iconSize = IconSize.XSmall,
		}
	else
		iconFrameStyles = {
			Size = UDim2.fromOffset(
				if FFlagAXMigrateBuilderIcons then tokens.Size.Size_600 else tokens.Size.Size_800,
				if FFlagAXMigrateBuilderIcons then tokens.Size.Size_600 else tokens.Size.Size_800
			),
			iconSize = IconSize.Small,
		}
	end

	local slotItemCardThumbnailStyles = { iconFrameStyles = iconFrameStyles }

	local scrollingFramePadding = {
		buttonPadding = tokens.Padding.Medium,
		contentPadding = UDim.new(0, tokens.Padding.Medium),
	}

	if vector2 ~= nil then
		local x = vector2.X
		local itemCardWidthParameters = getItemCardWidthParameters(small, responsive, orientation) -- inferred equivalent call

		if itemCardWidthParameters then
			v = math.min(
				math.max(
					getItemWidth(x, itemCardWidthParameters.visibleItemCount, itemCardWidthParameters.itemGap), -- inferred equivalent call
					size_1600
				),
				size_2100
			)

			if v >= size_1600 and v < size_2100 then
				local iconFrameStyles2

				if isPortrait then
					iconFrameStyles2 = {
						Size = UDim2.fromOffset(tokens.Size.Size_500, tokens.Size.Size_500),
						iconSize = IconSize.XSmall,
					}
				else
					iconFrameStyles2 = {
						Size = UDim2.fromOffset(
							if FFlagAXMigrateBuilderIcons then tokens.Size.Size_600 else tokens.Size.Size_800,
							if FFlagAXMigrateBuilderIcons then tokens.Size.Size_600 else tokens.Size.Size_800
						),
						iconSize = IconSize.Small,
					}
				end

				slotItemCardThumbnailStyles.iconFrameStyles = iconFrameStyles2

				scrollingFramePadding = {
					buttonPadding = tokens.Padding.Small,
					contentPadding = UDim.new(0, tokens.Padding.Small),
				}
				clearAllButtonStyles.text.Size = UDim2.fromScale(0.8, 0)
				clearAllButtonStyles.text.fontStyle = tokens.Typography.CaptionSmall
			end

			slotCardTotalHeight = v + sum + medium * 2
			navigationFrameHeight = slotCardTotalHeight + size_1000
		end
	end

	return {
		navHeight = size_1000,
		itemCardSize = UDim2.fromOffset(v, v),
		clearAllButtonStyles = clearAllButtonStyles,
		navigationFrameHeight = navigationFrameHeight,
		slotItemCardThumbnailStyles = slotItemCardThumbnailStyles,
		scrollingFramePadding = scrollingFramePadding,
		enableSnapToSelectedSlot = if FFlagAXInventorySearchRestoreSelection
			then true
			else orientation == Responsive.BreakpointConfig.Enum.Landscape,
		slotCardTotalHeight = slotCardTotalHeight,
	}
end

return useSlotItemCardBreakpoints