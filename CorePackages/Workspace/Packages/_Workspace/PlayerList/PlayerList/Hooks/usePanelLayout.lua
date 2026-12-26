local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local useTokens = Foundation.Hooks.useTokens
local useScaledValue = Foundation.Hooks.useScaledValue

local Constants = require(Package.Common.Constants)
local computeMobilePanelSize = require(Package.Common.computeMobilePanelSize)
local computeDesktopPanelHeight = require(Package.Common.computeDesktopPanelHeight)
local PanelContentHeightStore = require(Package.Common.PanelContentHeightStore)
local LayoutValuesContext = require(Package.Common.LayoutValuesContext)
local getDeviceBottomInset = require(Package.Common.getDeviceBottomInset)
local useViewportSize = require(Package.Hooks.useViewportSize)

local FFlagPlayerListReskin = require(Package.Flags.FFlagPlayerListReskin)
local FFlagPlayerListFixPlatformLeaderboardSizing = require(Package.Flags.FFlagPlayerListFixPlatformLeaderboardSizing)

local function usePanelLayout(flag: boolean, p: number, flag2: boolean?)
	local viewportSize = useViewportSize()
	local tokens = useTokens()
	local scale = tokens.Config.UI.Scale

	local layoutValues = React.useContext(LayoutValuesContext)
	local topBarOffset = layoutValues.TopBarOffset or 0

	local signalState = SignalsReact.useSignalState(PanelContentHeightStore.getBodyContentHeight)

	local headerHeight = Constants.HEADER_HEIGHT * scale
	local columnHeaderHeight = Constants.COLUMN_HEADER_HEIGHT * scale
	local rowHeight = Constants.PLATFORM_ROW_HEIGHT * scale
	local product = Constants.ROW_PITCH * scale
	local statWidth = Constants.STAT_COLUMN_WIDTH * scale
	local product2 = Constants.PEOPLE_MIN_WIDTH * scale
	local size_200 = tokens.Size.Size_200
	local scaledValue = useScaledValue(Constants.PANEL_SIZE_MIN_CAP)
	local scaledValue2 = useScaledValue(Constants.PANEL_SIZE_MAX_CAP)

	local maxStatColumns
	if flag then
		maxStatColumns = Constants.MOBILE_MAX_STAT_COLUMNS
	else
		maxStatColumns = Constants.DESKTOP_MAX_STAT_COLUMNS
	end
	local min = math.min(p, maxStatColumns)

	local sum = product2 + min * statWidth
	local panelWidth, panelHeight

	if flag then
		local max = math.max(Constants.MOBILE_EDGE_GAP, Constants.MOBILE_EDGE_GAP * scale)
		local sum2 = topBarOffset + max + getDeviceBottomInset() + max
		local mobilePanelSize = computeMobilePanelSize(viewportSize, scaledValue, scaledValue2, sum2)
		panelWidth = mobilePanelSize.X
		panelHeight = mobilePanelSize.Y
	else
		panelWidth = if flag2 then Constants.PLATFORM_PANEL_WIDTH * scale else 2 * size_200 + sum

		local v = headerHeight + Constants.PANEL_HEADER_DIVIDER_HEIGHT * scale
		if FFlagPlayerListReskin and flag2 then
			v += Constants.PANEL_TABS_HEIGHT * scale
		end
		local sum2 = v + signalState
		local v2 = columnHeaderHeight + Constants.DESKTOP_MIN_VISIBLE_ROWS * product
		if FFlagPlayerListFixPlatformLeaderboardSizing and flag2 then
			v2 = math.max(v2, Constants.PLATFORM_BODY_MIN_HEIGHT * scale)
		end
		local sum3 = v + v2
		panelHeight = computeDesktopPanelHeight(viewportSize.Y, sum2, sum3)
	end

	return {
		panelWidth = panelWidth,
		panelHeight = panelHeight,
		headerHeight = headerHeight,
		columnHeaderHeight = columnHeaderHeight,
		rowHeight = rowHeight,
		statWidth = statWidth,
		maxStatColumns = maxStatColumns,
	}
end

return usePanelLayout