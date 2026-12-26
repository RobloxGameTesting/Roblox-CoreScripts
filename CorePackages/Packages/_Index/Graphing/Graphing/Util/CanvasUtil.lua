local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local Signals = require(parent.Signals)
local MathUtil = require(Graphing.Util.MathUtil)
local Types = require(Graphing.Types)

local CanvasUtil = {}

local signal = Signals.createSignal(Rect.new(0, 0, 1, 1))

local v = { current = nil }

CanvasUtil.DEFAULT_XSCALING = {
	Type = Types.SCALING_LINEAR,
	Direction = Types.DIRECTION_FORWARD,
}

CanvasUtil.DEFAULT_YSCALING = {
	Type = Types.SCALING_LINEAR,
	Direction = Types.DIRECTION_REVERSED,
}

function CanvasUtil.createFunctions(rect: Rect, rect2: Rect, p, p2, p3, value: number?)
	p2 = p2 or CanvasUtil.DEFAULT_XSCALING
	p3 = p3 or CanvasUtil.DEFAULT_YSCALING
	assert(p2, "xAxisScaling was nil")
	assert(p3, "yAxisScaling was nil")

	value = value or 0.0001
	assert(value, "defaultEpsilon was nil")

	local function scaled(value: number, data)
		if data.Type == Types.SCALING_LINEAR then
			return value
		elseif data.Type == Types.SCALING_POWER then
			local power = data.Power
			return MathUtil.signedPow(value, power)
		elseif data.Type == Types.SCALING_LOGARITHMIC then
			local base = data.Base
			return MathUtil.log(base, value)
		end

		assert(false, `Scaling type {data} not supported`)
		return value
	end

	local function unscaled(exponent: number, data)
		if data.Type == Types.SCALING_LINEAR then
			return exponent
		elseif data.Type == Types.SCALING_POWER then
			local power = data.Power
			return MathUtil.signedPow(exponent, 1 / power)
		elseif data.Type == Types.SCALING_LOGARITHMIC then
			local base = data.Base
			return math.pow(base, exponent)
		end

		assert(false, `Scaling type {data} not supported`)
		return exponent
	end

	local rect3 = Rect.new(
		scaled(rect.Min.X, p2),
		scaled(rect.Min.Y, p3),
		scaled(rect.Max.X, p2),
		scaled(rect.Max.Y, p3)
	)
	local rect4 = Rect.new(
		scaled(rect2.Min.X, p2),
		scaled(rect2.Min.Y, p3),
		scaled(rect2.Max.X, p2),
		scaled(rect2.Max.Y, p3)
	)

	local function getViewport()
		return p.current
	end

	local function getGraphRect(): Rect
		return rect
	end

	local function getViewportRect(): Rect
		return rect2
	end

	local function getXAxisScaling()
		return p2
	end

	local function getYAxisScaling()
		return p3
	end

	local function plotToGraphX(x: number) -- 1 equivalent call inferred from this helper
		local inverseLerp = MathUtil.inverseLerp(rect3.Min.X, rect3.Max.X, scaled(x, p2))
		if p2.Direction == Types.DIRECTION_REVERSED then
			inverseLerp = 1 - inverseLerp
		end

		return inverseLerp
	end

	local function plotToGraphY(y: number) -- 1 equivalent call inferred from this helper
		local inverseLerp = MathUtil.inverseLerp(rect3.Min.Y, rect3.Max.Y, scaled(y, p3))
		if p3.Direction ~= Types.DIRECTION_FORWARD then
			inverseLerp = 1 - inverseLerp
		end

		return inverseLerp
	end

	local function plotToGraph(vector: Vector2): Vector2
		return Vector2.new(plotToGraphX(vector.X), plotToGraphY(vector.Y)) -- inferred equivalent call
	end

	local function graphToPlotX(x: number) -- 1 equivalent call inferred from this helper
		if p2.Direction == Types.DIRECTION_REVERSED then
			x = 1 - x
		end
		return unscaled(MathUtil.lerp(rect3.Min.X, rect3.Max.X, x), p2)
	end

	local function graphToPlotY(y: number)
		if p3.Direction ~= Types.DIRECTION_FORWARD then
			y = 1 - y
		end
		return unscaled(MathUtil.lerp(rect3.Min.Y, rect3.Max.Y, y), p3)
	end

	local function graphToPlot(vector: Vector2): Vector2
		return Vector2.new(graphToPlotX(vector.X), graphToPlotY(vector.Y)) -- inferred equivalent call
	end

	local function plotToViewX(x: number) -- 1 equivalent call inferred from this helper
		local inverseLerp = MathUtil.inverseLerp(rect4.Min.X, rect4.Max.X, scaled(x, p2))
		if p2.Direction == Types.DIRECTION_REVERSED then
			inverseLerp = 1 - inverseLerp
		end

		return inverseLerp
	end

	local function plotToViewY(y: number) -- 1 equivalent call inferred from this helper
		local inverseLerp = MathUtil.inverseLerp(rect4.Min.Y, rect4.Max.Y, scaled(y, p3))
		if p3.Direction ~= Types.DIRECTION_FORWARD then
			inverseLerp = 1 - inverseLerp
		end

		return inverseLerp
	end

	local function plotToView(vector: Vector2): Vector2
		return Vector2.new(plotToViewX(vector.X), plotToViewY(vector.Y)) -- inferred equivalent call
	end

	local function viewToPlotX(x: number) -- 1 equivalent call inferred from this helper
		if p2.Direction == Types.DIRECTION_REVERSED then
			x = 1 - x
		end
		return unscaled(MathUtil.lerp(rect4.Min.X, rect4.Max.X, x), p2)
	end

	local function viewToPlotY(y: number)
		if p3.Direction ~= Types.DIRECTION_FORWARD then
			y = 1 - y
		end
		return unscaled(MathUtil.lerp(rect4.Min.Y, rect4.Max.Y, y), p3)
	end

	local function viewToPlot(vector: Vector2): Vector2
		return Vector2.new(viewToPlotX(vector.X), viewToPlotY(vector.Y)) -- inferred equivalent call
	end

	local function absToView(vector: Vector2)
		local current = p.current
		if not current then
			return rect2.Min
		end

		local absolutePosition = current.AbsolutePosition
		local absoluteSize = current.AbsoluteSize
		local x = MathUtil.inverseLerp(absolutePosition.X, absolutePosition.X + absoluteSize.X, vector.X)
		local y = MathUtil.inverseLerp(absolutePosition.Y, absolutePosition.Y + absoluteSize.Y, vector.Y)

		return Vector2.new(x, y)
	end

	local function viewToAbs(vector: Vector2)
		local current = p.current
		if not current then
			return rect2.Min
		end

		local absolutePosition = current.AbsolutePosition
		local absoluteSize = current.AbsoluteSize
		local lerped = MathUtil.lerp(absolutePosition.X, absolutePosition.X + absoluteSize.X, vector.X)
		local lerped2 = MathUtil.lerp(absolutePosition.X, absolutePosition.X + absoluteSize.X, vector.Y)

		return Vector2.new(lerped, lerped2)
	end

	local function absToPlot(vector: Vector2)
		return viewToPlot(absToView(vector))
	end

	local function plotToAbs(vector: Vector2)
		return viewToAbs(plotToView(vector))
	end

	local function mouseToView(vector: Vector3)
		return absToView(Vector2.new(vector.X, vector.Y))
	end

	local function mouseToPlot(vector: Vector3)
		return viewToPlot(mouseToView(vector))
	end

	local function isPointInViewportX(x: number, p: number?): boolean -- 1 equivalent call inferred from this helper
		local v = p or value
		return x >= rect2.Min.X - v and x <= rect2.Max.X + v
	end

	local function isPointInViewportY(y: number, p: number?): boolean -- 1 equivalent call inferred from this helper
		local v = p or value
		return y >= rect2.Min.Y - v and y <= rect2.Max.Y + v
	end

	local function isPointInViewport(vector: Vector2, p: number?)
		return isPointInViewportX(vector.X, p) and isPointInViewportY(vector.Y, p) -- inferred equivalent call
	end

	local function isRectInViewport(rect: Rect, p: number?): boolean
		local v = p or value
		return rect.Min.X <= rect2.Max.X + v
			and rect.Max.X >= rect2.Min.X - v
			and rect.Min.Y <= rect2.Max.Y + v
			and rect.Max.Y >= rect2.Min.Y - v
	end

	return {
		getViewport = getViewport,
		getGraphRect = getGraphRect,
		getViewportRect = getViewportRect,
		getXAxisScaling = getXAxisScaling,
		getYAxisScaling = getYAxisScaling,
		plotToGraph = plotToGraph,
		plotToGraphX = plotToGraphX,
		plotToGraphY = plotToGraphY,
		graphToPlot = graphToPlot,
		graphToPlotX = graphToPlotX,
		graphToPlotY = graphToPlotY,
		plotToView = plotToView,
		plotToViewX = plotToViewX,
		plotToViewY = plotToViewY,
		viewToPlot = viewToPlot,
		viewToPlotX = viewToPlotX,
		viewToPlotY = viewToPlotY,
		absToView = absToView,
		viewToAbs = viewToAbs,
		absToPlot = absToPlot,
		plotToAbs = plotToAbs,
		mouseToView = mouseToView,
		mouseToPlot = mouseToPlot,
		isPointInViewport = isPointInViewport,
		isPointInViewportX = isPointInViewportX,
		isPointInViewportY = isPointInViewportY,
		isRectInViewport = isRectInViewport,
		viewportRectGetter = signal,
	}
end

function CanvasUtil.createStableContext(p, rect: Rect?, rect2: Rect?, p2, p3, value: number?)
	local v = rect or Rect.new(0, 0, 1, 1)
	local v2 = rect2 or v
	local signal, fn = Signals.createSignal(v2)

	local functions = CanvasUtil.createFunctions(
		v,
		v2,
		p,
		p2,
		p3,
		value
	)
	functions.viewportRectGetter = signal

	local function update(rect: Rect, rect3: Rect, p4, p5, value: number?)
		local functions2 = CanvasUtil.createFunctions(
			rect,
			rect3,
			p,
			p4,
			p5,
			value
		)
		for k, v in functions2 do
			if k ~= "viewportRectGetter" then
				functions[k] = v
			end
		end
		fn(rect3)
	end

	return functions, update
end

function CanvasUtil.createDefaultFunctions()
	return CanvasUtil.createFunctions(Rect.new(0, 0, 1, 1), Rect.new(0, 0, 1, 1), v)
end

return CanvasUtil