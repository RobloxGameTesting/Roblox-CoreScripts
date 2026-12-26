local AnalyticsMetricChart = script:FindFirstAncestor("AnalyticsMetricChart")
local parent = AnalyticsMetricChart.Parent

local Foundation = require(parent.Foundation)
local Graphing = require(parent.Graphing)
local React = require(parent.React)
local Style = require(parent.Style)

local chartLayout = require(script.Parent.chartLayout)

local Canvas = Graphing.Canvas
local Curve = Graphing.Curve
local GridLine = Graphing.GridLine
local InputDetector = Graphing.InputDetector
local Point = Graphing.Point

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant

local PLOT_HEIGHT = chartLayout.PLOT_HEIGHT

local v = PLOT_HEIGHT - 28
local yOffset = v + -1

local function renderTooltip(position, tooltip, colors, testId: string, name, onAbsoluteSizeChanged)
	return React.createElement(View, {
		Size = UDim2.fromOffset(0, 30),
		Position = position,
		ZIndex = 30,
		backgroundStyle = colors.tooltipBackground,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		tag = "row align-y-center gap-large anchor-top-center auto-x padding-x-xsmall radius-small",
		testId = `{testId}.Tooltip`,
	}, {
		Date = React.createElement(Text, {
			LayoutOrder = 1,
			Text = tooltip.date,
			tag = "auto-xy text-caption-medium content-inverse-default",
			testId = `{testId}.TooltipDate`,
		}),

		ValueGroup = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row align-y-center gap-xsmall auto-xy" },
			{
				Icon = if name ~= nil
					then React.createElement(Icon, {
						LayoutOrder = 1,
						name = name,
						size = IconSize.XSmall,
						style = colors.tooltipContent,
						testId = `{testId}.TooltipIcon`,
					})
					else nil,

				Value = React.createElement(Text, {
					LayoutOrder = 2,
					Text = tooltip.valueText,
					tag = "auto-xy text-caption-medium content-inverse-emphasis",
					testId = `{testId}.TooltipValue`,
				}),
			}
		),
	})
end

local function renderTitleBlock(props, testId: string) -- 1 equivalent call inferred from this helper
	return React.createElement(Text, {
		LayoutOrder = 1,
		Text = props.title,
		tag = "size-full-0 auto-y text-title-medium text-align-x-left text-truncate-end content-default",
		testId = `{testId}.Title`,
	})
end

local function renderSummary(props, testId: string) -- 1 equivalent call inferred from this helper
	return React.createElement(Text, {
		LayoutOrder = 2,
		Text = props.summary,
		tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
		testId = `{testId}.Summary`,
	})
end

local function renderValueRow(props, testId: string)
	local colors = props.colors
	return React.createElement(
		View,
		{ LayoutOrder = 1, tag = "row align-y-center gap-small size-full-0 auto-y" },
		{
			Stat = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "row align-y-center gap-xsmall auto-xy" },
				{
					Icon = if props.icon ~= nil
						then React.createElement(Icon, {
							LayoutOrder = 1,
							name = props.icon,
							size = IconSize.Medium,
							style = colors.emphasis,
							testId = `{testId}.Icon`,
						})
						else nil,

					Value = React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.valueText,
						tag = "auto-xy text-heading-large content-emphasis",
						testId = `{testId}.Value`,
					}),
				}
			),

			Delta = if props.deltaText ~= nil
				then React.createElement(View, {
					LayoutOrder = 2,
					tag = {
						["row align-y-center gap-xxsmall auto-xy padding-y-xxsmall padding-left-xsmall padding-right-small radius-small"] = true,
						["bg-shift-200"] = not props.isDeltaPositive,
					},
					backgroundStyle = if props.isDeltaPositive then colors.positiveBackground else nil,
					testId = `{testId}.Delta`,
				}, {
					Arrow = React.createElement(Icon, {
						LayoutOrder = 1,
						name = if props.isDeltaPositive then IconName.ArrowWideShortUp else IconName.ArrowWideShortDown,

						size = IconSize.XSmall,
						variant = IconVariant.Filled,
						style = if props.isDeltaPositive then colors.positive else colors.muted,
					}),
					Value = React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.deltaText,
						tag = "auto-xy text-caption-medium content-default",
					}),
				})
				else nil,
		}
	)
end

local function measureGutter(yTicks, labelFontSize: number, labelFont): number
	local maxX = 0
	for _, yTick in yTicks do
		local textSize = Style.GetTextSize(yTick.label, labelFontSize, labelFont, Vector2.new(1000, 100), {
			addTemporaryPadding = false,
		})
		maxX = math.max(maxX, textSize.X)
	end
	return math.max(60, math.ceil(maxX) + 2 + 12)
end

local function renderYAxisLabels(props)
	local axisLabel = props.colors.axisLabel
	local v = PLOT_HEIGHT - 12 - 28
	local clamped = math.max(props.maxY - props.minY, 1e-6)

	local children = {}
	for _, yTick in props.yTicks do
		local yOffset = 12 + (props.maxY - yTick.position) / clamped * v
		children[`YLabel_{yTick.position}`] = React.createElement(Text, {
			Position = UDim2.new(0, 2, 0, yOffset),
			Text = yTick.label,
			textStyle = axisLabel,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			tag = "anchor-center-left auto-xy text-body-small",
			ZIndex = 4,
		})
	end
	return children
end

local function selectXAxisTicks(xAxisLabels, p: number, labelFontSize: number, labelFont)
	local len = #xAxisLabels
	if len <= 2 or p <= 0 then
		return {}
	end

	local maxX = 0
	for _, xAxisLabel in xAxisLabels do
		local textSize = Style.GetTextSize(xAxisLabel, labelFontSize, labelFont, Vector2.new(1000, 100), {
			addTemporaryPadding = false,
		})
		maxX = math.max(maxX, textSize.X)
	end
	if maxX > p then
		return {}
	end
	local v = maxX + 24
	local ratio = p / (len - 1)

	for i = math.min(3, len - 2), 1, -1 do
		local positions = {}
		local positionSet = {}
		for j = 1, i do
			local position = math.clamp(math.round(len * j / (i + 1)), 1, len - 2)
			if not positionSet[position] then
				positionSet[position] = true
				table.insert(positions, position)
			end
		end

		local flag = #positions == i
		for j = 2, #positions do
			if v > (positions[j] - positions[j - 1]) * ratio then
				flag = false
				break
			end
		end

		if flag then
			local result = {}
			for _, position in positions do
				table.insert(result, { position = position, label = xAxisLabels[position + 1] })
			end
			return result
		end
	end

	return {}
end

local function renderXAxisLabels(props, offset: number, p: number, labelFontSize: number, labelFont)
	local axisLabel = props.colors.axisLabel
	local clamped = math.max(props.maxX - props.minX, 1e-6)

	local children = {}
	for _, xAxisTick in selectXAxisTicks(props.xAxisLabels, p, labelFontSize, labelFont) do
		local xOffset = offset + (xAxisTick.position - props.minX) / clamped * p
		children[`XLabel_{xAxisTick.position}`] = React.createElement(Text, {
			Position = UDim2.new(0, xOffset, 0, v + 4),
			Text = xAxisTick.label,
			textStyle = axisLabel,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Top,
			tag = "anchor-top-center auto-xy text-body-small",
			ZIndex = 4,
		})
	end
	return children
end

local function MetricChartView(props)
	local testId = props.testId or "MetricChartView"
	local colors = props.colors
	local labelFont = props.labelFont
	local labelFontSize = props.labelFontSize

	local state, setState = React.useState(0)

	local state2, setState2 = React.useBinding(0)

	local children = {
		ValueRow = if props.hideHeader then nil else renderValueRow(props, testId),
	}

	if props.hasData then
		local offset = measureGutter(props.yTicks, labelFontSize, labelFont)

		local points = {}
		for k, position in props.points do
			points[k] = { Position = position }
		end

		local children2 = {
			Curve = React.createElement(Curve, {
				Points = points,
				Color3 = colors.line.Color3,
				Thickness = 3,
				ZIndex = 3,
				Tag = `data-testid={testId}.Curve`,
			}),
			Input = React.createElement(InputDetector, {
				OnHoverStart = props.onHoverStart,
				OnHoverMoved = props.onHoverMoved,
				OnHoverEnded = props.onHoverEnded,
				OnPress = props.onPress,
				OnDragStart = props.onDragStart,
				OnDragMoved = props.onDragMoved,
				OnDragEnded = props.onDragEnded,
				TreatMouseAsAnchor = true,
				ZIndex = 20,
			}),
		}

		for _, yTick in props.yTicks do
			children2[`Grid_{yTick.position}`] = React.createElement(GridLine, {
				Orientation = "Horizontal",
				Position = yTick.position,
				Color3 = colors.grid.Color3,

				Transparency = colors.grid.Transparency,
				Thickness = 1,
				ZIndex = 1,
			})
		end

		local children3 = renderYAxisLabels(props)

		local v = state - offset - 8
		for k, xAxisLabel in renderXAxisLabels(props, offset, v, labelFontSize, labelFont) do
			children3[k] = xAxisLabel
		end

		local childrenUnclipped = {}

		local tooltip
		local inspectedIndex = props.inspectedIndex
		if inspectedIndex ~= nil and inspectedIndex >= 1 and inspectedIndex <= #props.points then
			local position = props.points[inspectedIndex]

			childrenUnclipped.InspectionLine = React.createElement(GridLine, {
				Orientation = "Vertical",
				Position = position.X,
				Color3 = colors.emphasis.Color3,
				Transparency = 0,
				Thickness = 2,
				ZIndex = 5,
			})
			childrenUnclipped.InspectionPoint = React.createElement(Point, {
				Position = position,
				Color3 = colors.line.Color3,

				OutlineColor3 = colors.surface.Color3,
				OutlineThickness = 2,
				Size = 7,
				ZIndex = 6,
				Tag = `data-testid={testId}.InspectionPoint`,
			})
			if props.tooltip ~= nil then
				local ratio = (position.X - props.minX) / math.max(props.maxX - props.minX, 1e-6)

				local v2 = state - 8
				local statePosition = state2:map(function(value: number): UDim2
					local value2 = offset + ratio * (v2 - offset)
					local halfX = value / 2
					local min = offset + halfX
					local max = v2 - halfX
					local xOffset = if min <= max then math.clamp(value2, min, max) else (offset + v2) / 2
					return UDim2.new(0, xOffset, 0, yOffset)
				end)
				tooltip = renderTooltip(
					statePosition,
					props.tooltip,
					colors,
					testId,
					props.icon,
					function(guiObject)
						setState2(guiObject.AbsoluteSize.X)
					end
				)
			end
		end

		children3[`Canvas_{props.plotKey}`] = React.createElement(Canvas, {
			GraphRect = Rect.new(props.minX, props.minY, props.maxX, props.maxY),
			ViewportPaddingLeft = UDim.new(0, offset),
			ViewportPaddingRight = UDim.new(0, 8),

			ViewportPaddingTop = UDim.new(0, 12),
			ViewportPaddingBottom = UDim.new(0, 28),
			CanvasBackgroundTransparency = 1,
			ViewportBackgroundTransparency = 1,
			childrenUnclipped = childrenUnclipped,
		}, children2)

		children3.Tooltip = tooltip

		children.Chart = React.createElement(View, {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, PLOT_HEIGHT),
			tag = "clip",
			testId = `{testId}.Chart`,
			onAbsoluteSizeChanged = function(guiObject)
				setState(guiObject.AbsoluteSize.X)
			end,
		}, children3)
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-xsmall size-full-0 auto-y",

		testId = testId,
	}, {
		Header = if props.hideHeader
			then nil
			else React.createElement(
				View,
				{ LayoutOrder = 1, tag = "col gap-xxsmall size-full-0 auto-y" },
				{
					Title = renderTitleBlock(props, testId), -- inferred equivalent call
					Summary = if props.summary ~= nil then renderSummary(props, testId) else nil, -- inferred equivalent call
				}
			),
		Slot = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col gap-large size-full-0 auto-y" },
			children
		),
	})
end

return MetricChartView