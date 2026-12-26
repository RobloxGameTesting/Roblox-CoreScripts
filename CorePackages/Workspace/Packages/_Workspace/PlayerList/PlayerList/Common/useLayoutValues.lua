local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Cryo = require(parent2.Cryo)

local Foundation = require(parent2.Foundation)
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens

local LayoutValuesContext = require(script.Parent.LayoutValuesContext)

local function useLayoutValues()
	local layoutValues = React.useContext(LayoutValuesContext)

	local tokens = useTokens()

	local playerDropDownSizeX = useScaledValue(layoutValues.PlayerDropDownSizeX * 10) / 10
	local v = useScaledValue((layoutValues.EntryBaseSizeX or 150) * 10) / 10
	local playerDropDownSizeXMobile = useScaledValue(layoutValues.PlayerDropDownSizeXMobile * 10) / 10
	local playerNameSizeXMobile = useScaledValue(layoutValues.PlayerNameSizeXMobile * 10) / 10
	local playerListSizeMin = useScaledValue(500)
	local playerListSizeMax = useScaledValue(600)

	local size_100 = tokens.Size.Size_100

	local v2 = {
		PlayerListSizeMin = playerListSizeMin,
		PlayerListSizeMax = playerListSizeMax,
		ContainerPadding = size_100,
		ContainerPosition = UDim2.new(1, -size_100, 0, size_100),
		ExtraContainerPadding = tokens.Size.Size_400,

		PlayerDropDownSizeX = playerDropDownSizeX,
		PlayerDropDownOffset = tokens.Size.Size_100,

		EntryBaseSizeX = if layoutValues.EntryBaseSizeX then v else nil,
		EntrySizeIncreasePerStat = tokens.Size.Size_300,
		PlayerEntrySizeY = tokens.Size.Size_1000,
		TeamEntrySizeY = tokens.Size.Size_600,
		TeamNameTextSize = tokens.FontSize.FontSize_300,
		StatEntrySizeX = tokens.Size.Size_1600,
		TitleBarTextSize = tokens.FontSize.FontSize_250,
		TitleBarSizeY = tokens.Size.Size_500,

		PlayerIconSize = UDim2.new(0, tokens.Size.Size_400, 0, tokens.Size.Size_400),
		InitalPlayerEntryPadding = tokens.Size.Size_300,
		PlayerEntryPadding = tokens.Size.Size_300,
		PlayerEntryNamePadding = tokens.Size.Size_100,
		StatTextPadding = tokens.Size.Size_100,

		PlayerNameSize = UDim2.new(1, -tokens.Size.Size_900, 1, 0),
		PlayerNameTextSize = tokens.FontSize.FontSize_300,
		StatTextSize = tokens.FontSize.FontSize_300,

		ScrollBarOffset = tokens.Size.Size_100,
		ScrollBarSize = tokens.Size.Size_200,

		PlayerDropDownSizeXMobile = playerDropDownSizeXMobile,
		ScrollBarSizeMobile = tokens.Size.Size_50,
		PlayerNameSizeXMobile = playerNameSizeXMobile,
		PlayerIconSizeMobile = UDim2.fromOffset(tokens.Size.Size_500, tokens.Size.Size_500),
		PlayerNameTextSizeMobile = tokens.FontSize.FontSize_350,
		StatTextSizeMobile = tokens.FontSize.FontSize_350,
		PlayerNamePaddingXMobile = tokens.Size.Size_350,
		TeamEntryTextPadding = tokens.Size.Size_400,
		TeamEntryTextPaddingMobile = tokens.Size.Size_350,

		PlayerIconBackgroundSize = UDim2.new(0, 66, 0, 66),

		DropDownButtonSizeY = tokens.Size.Size_1400,
		DropDownButtonTextSize = tokens.FontSize.FontSize_400,
		DropDownPadding = tokens.Size.Size_250,
		DropDownRightOptionSize = tokens.Size.Size_1400,
		DropDownIconSize = tokens.Size.Size_900,
		DropDownHeaderSizeY = tokens.Size.Size_2000,
		DropDownHeaderBackgroundSize = tokens.Size.Size_1800,
		DropDownHeaderDisplayNameTextSize = tokens.FontSize.FontSize_400,
		DropDownHeaderPlayerNameTextSize = tokens.FontSize.FontSize_300,
		DropDownScreenSidePadding = size_100,
		PlayerScrollListSizeTwoTabsOnLegacy = UDim2.new(1, 0, 1, -tokens.Size.Size_1100),
	}

	return Cryo.Dictionary.join(layoutValues, v2)
end

return useLayoutValues