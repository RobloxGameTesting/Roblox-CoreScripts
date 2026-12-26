local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AnalyticsMetricChart = require(parent.AnalyticsMetricChart)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useMetricChartContent = require(script.Parent.useMetricChartContent)

local deriveChartAxes = AnalyticsMetricChart.deriveChartAxes

local function useMetricChartViewModel(p)
	local metricChartContent = useMetricChartContent(p)
	local tokens = Foundation.Hooks.useTokens()
	local textSizeOffset = Foundation.Hooks.useTextSizeOffset()

	local bodySmall = tokens.Typography.BodySmall
	local font = bodySmall.Font

	local labelFontSize = bodySmall.FontSize + (textSizeOffset or 0)

	local inspectedIndex, setInspectedIndex = React.useState(nil)
	local state, setState = React.useState(false)

	local v = if metricChartContent.series ~= nil then metricChartContent.series[1] else nil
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

	local texts = { metricChartContent.plotId }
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
			label = metricChartContent.yAxisFormatter({ value = position }),
		}
	end

	local xAxisLabels = {}
	if points ~= nil then
		for k, point in points do
			xAxisLabels[k] = metricChartContent.xAxisFormatter({ value = point.time })
		end
	end

	local tooltip
	if inspectedIndex ~= nil and points ~= nil and inspectedIndex >= 1 and inspectedIndex <= #points then
		local point = points[inspectedIndex]
		tooltip = {
			date = metricChartContent.tooltipFormatters.formatXForPoint(point.time),
			valueText = metricChartContent.tooltipFormatters.formatSeriesValueForPoint({
				y = point.value,
				seriesId = if v ~= nil then v.id else nil,
			}),
		}
	end

	local success = tokens.Color.System.Success

	return {
		layoutOrder = metricChartContent.layoutOrder,
		plotKey = plotKey,
		title = metricChartContent.title,
		summary = metricChartContent.summary,
		valueText = metricChartContent.valueText,
		icon = metricChartContent.icon,
		deltaText = metricChartContent.deltaText,
		isDeltaPositive = metricChartContent.isDeltaPositive,
		hasData = metricChartContent.hasData,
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
		testId = metricChartContent.testId,
	}
end

return useMetricChartViewModel