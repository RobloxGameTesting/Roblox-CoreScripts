local AnalyticsMetricChart = script:FindFirstAncestor("AnalyticsMetricChart")
local parent = AnalyticsMetricChart.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local MetricChartTypes = require(script.Parent.MetricChartTypes)
local MetricChartView = require(script.Parent.MetricChartView)
local deriveChartAxes = require(AnalyticsMetricChart.Utils.deriveChartAxes)

local function useMetricChartViewModel(data)
	local tokens = Foundation.Hooks.useTokens()
	local textSizeOffset = Foundation.Hooks.useTextSizeOffset()

	local bodySmall = tokens.Typography.BodySmall
	local font = bodySmall.Font

	local labelFontSize = bodySmall.FontSize + (textSizeOffset or 0)

	local inspectedIndex, setInspectedIndex = React.useState(nil)
	local state, setState = React.useState(false)

	local v = if data.series ~= nil then data.series[1] else nil
	local points = if v ~= nil then v.points else nil
	local chartAxes = React.useMemo(function()
		return deriveChartAxes(points)
	end, { points })
	local max = #chartAxes.points

	local callback = React.useCallback(function(vector2: Vector2)
		if max == 0 then
			return
		end
		setInspectedIndex(math.clamp(math.round(vector2.X) + 1, 1, max))
	end, { max })

	local onHoverEnded = React.useCallback(function()
		if not state then
			setInspectedIndex(nil)
		end
	end, { state })

	local onDragStart = React.useCallback(function(vector2: Vector2)
		setState(true)
		callback(vector2)
	end, { callback })

	local onDragEnded = React.useCallback(function()
		setState(false)
		setInspectedIndex(nil)
	end, {})

	local texts = { data.plotId }
	if points ~= nil then
		for _, point in points do
			table.insert(texts, `{point.time}:{point.value}`)
		end
	end
	local plotKey = table.concat(texts, "|")

	local yTicks = {}
	for k, position in chartAxes.yTicks do
		yTicks[k] = {
			position = position,
			label = data.yAxisFormatter({ value = position }),
		}
	end

	local xAxisLabels = {}
	if points ~= nil then
		for k, point in points do
			xAxisLabels[k] = data.xAxisFormatter({ value = point.time })
		end
	end

	local tooltip
	if inspectedIndex ~= nil and points ~= nil and inspectedIndex >= 1 and inspectedIndex <= #points then
		local point = points[inspectedIndex]
		tooltip = {
			date = data.tooltipFormatters.formatXForPoint(point.time),
			valueText = data.tooltipFormatters.formatSeriesValueForPoint({
				y = point.value,
				seriesId = if v ~= nil then v.id else nil,
			}),
		}
	end

	local success = tokens.Color.System.Success

	return {
		layoutOrder = data.layoutOrder,
		plotKey = plotKey,
		title = data.title,
		summary = data.summary,
		valueText = data.valueText,
		icon = data.icon,
		deltaText = data.deltaText,
		isDeltaPositive = data.isDeltaPositive,
		hasData = data.hasData,
		hideHeader = data.hideHeader == true,
		points = chartAxes.points,
		minX = chartAxes.minX,
		maxX = chartAxes.maxX,
		minY = chartAxes.minY,
		maxY = chartAxes.maxY,
		yTicks = yTicks,
		xAxisLabels = xAxisLabels,
		labelFont = font,
		labelFontSize = labelFontSize,
		inspectedIndex = inspectedIndex,
		tooltip = tooltip,
		onHoverStart = callback,
		onHoverMoved = callback,
		onHoverEnded = onHoverEnded,
		onPress = callback,
		onDragStart = onDragStart,
		onDragMoved = callback,
		onDragEnded = onDragEnded,
		colors = {
			line = tokens.Color.System.Emphasis,
			grid = tokens.Color.Stroke.Default,
			axisLabel = tokens.Color.Content.Default,
			muted = tokens.Color.Content.Muted,
			emphasis = tokens.Color.Content.Emphasis,
			surface = tokens.Color.Surface.Surface_100,
			positive = success,
			positiveBackground = {
				Color3 = success.Color3,
				Transparency = tokens.Color.Shift.Shift_300.Transparency,
			},
			tooltipBackground = tokens.Color.System.Contrast,

			tooltipContent = tokens.Inverse.Content.Emphasis,
		},
		testId = data.testId,
	}
end

return useMetricChartViewModel