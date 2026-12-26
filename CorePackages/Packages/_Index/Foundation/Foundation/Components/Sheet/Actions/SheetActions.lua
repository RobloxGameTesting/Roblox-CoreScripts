local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local Sheet = script:FindFirstAncestor("Sheet")
local SheetContext = require(Sheet.SheetContext)
local SheetType = require(Sheet.SheetType)

local useTokens = require(Foundation.Providers.Style.useTokens)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local View = require(Foundation.Components.View)

local function SheetActions(props, ref)
	local tokens = useTokens()

	local sheet = React.useContext(SheetContext)
	local sheetHeightAvailable = sheet.sheetHeightAvailable
	local actionsHeight = sheet.actionsHeight
	local setActionsHeight = sheet.setActionsHeight
	local hasActionsDivider = sheet.hasActionsDivider
	local safeAreaPadding = sheet.safeAreaPadding
	local bottomPadding = sheet.bottomPadding
	local sheetType = sheet.sheetType
	local testId = sheet.testId
	assert(
		sheetHeightAvailable
			and actionsHeight
			and setActionsHeight
			and hasActionsDivider
			and safeAreaPadding
			and bottomPadding
			and testId,
		"SheetActions must be used within a Sheet"
	)

	local innerSurface = sheet.innerSurface

	React.useLayoutEffect(function()
		return function()
			setActionsHeight(0)
		end
	end, { setActionsHeight })

	local isBottom = sheetType == SheetType.Bottom

	local element = React.createElement(View, {
		tag = {
			["row gap-small size-full-0 auto-y"] = true,
			["bg-surface-100"] = isBottom,
		},
		padding = {
			top = UDim.new(0, tokens.Margin.Small),
			left = UDim.new(0, tokens.Margin.Small),
			right = UDim.new(0, tokens.Margin.Small),
			bottom = UDim.new(0, bottomPadding + tokens.Margin.Small),
		},
		stroke = {
			Color = tokens.Color.Stroke.Default.Color3,
			Transparency = tokens.Color.Stroke.Default.Transparency,
			Thickness = hasActionsDivider:map(function(flag: boolean)
				if flag then
					return tokens.Stroke.Standard
				end
				return 0
			end),
		},

		onAbsoluteSizeChanged = if isBottom
			then function(guiObject)
				setActionsHeight(guiObject.AbsoluteSize.Y - bottomPadding)
			end
			else nil,
		ZIndex = 1,

		testId = `{testId}--actions`,
		Position = if isBottom
			then React.joinBindings({
				sheetHeightAvailable = sheetHeightAvailable,
				actionsHeight = actionsHeight,
			}):map(function(value)
				return UDim2.new(0, 0, 1, -math.min(value.sheetHeightAvailable, value.actionsHeight))
			end)
			else nil,
		LayoutOrder = 3,

		ref = ref,
		onActivated = function() end,
		selection = { Selectable = false },
		stateLayer = { affordance = StateLayerAffordance.None },
	}, props.children)

	if isBottom then
		return innerSurface and ReactRoblox.createPortal(element, innerSurface)
	end

	return element
end

return React.memo(React.forwardRef(SheetActions))