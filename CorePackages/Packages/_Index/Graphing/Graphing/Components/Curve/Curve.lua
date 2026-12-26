local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local CanvasContext = require(Graphing.CanvasContext)
local StyleUtil = require(Graphing.Util.StyleUtil)
local Types = require(Graphing.Types)
local useViewportBinding = require(Graphing.Util.useViewportBinding)
local useViewportVisibility = useViewportBinding.useViewportVisibility

local maxControlPoints
local function getMaxPointsPerPath() -- 1 equivalent call inferred from this helper
	if not maxControlPoints then
		local path2D = Instance.new("Path2D")
		maxControlPoints = path2D:GetMaxControlPoints()
		path2D:Destroy()
	end
	assert(maxControlPoints, "MAX_POINTS_PER_PATH was nil")
	return maxControlPoints
end

local function curvePointsToControlPoints(canvas, items)
	local path2DControlPoints = {}
	for _, item in items do
		local plotToView = canvas.plotToView(item.Position)
		local v = if item.LeftTangent then item.LeftTangent else Vector2.new(0, 0)
		local v2 = if item.RightTangent then item.RightTangent else Vector2.new(0, 0)
		local vector = canvas.plotToView(item.Position + v) - plotToView
		local vector_2 = canvas.plotToView(item.Position + v2) - plotToView

		table.insert(
			path2DControlPoints,
			Path2DControlPoint.new(
				UDim2.fromScale(plotToView.X, plotToView.Y),
				UDim2.fromScale(vector.X, vector.Y),
				UDim2.fromScale(vector_2.X, vector_2.Y)
			)
		)
	end

	return path2DControlPoints
end

local function applyControlPoints(instance, list, maxPointsPerPath: number)
	local sum = 1
	for _, child in instance:GetChildren() do
		local controlPoints = {}
		local len = #list

		for i = sum, sum + maxPointsPerPath - 1 do
			if i > len then
				break
			end
			table.insert(controlPoints, list[i])
		end

		child:SetControlPoints(controlPoints)
		sum += maxPointsPerPath - 1
	end
end

function Curve(props)
	local canvas = React.useContext(CanvasContext)
	local maxPointsPerPath = getMaxPointsPerPath() -- inferred equivalent call
	local ref = React.useRef(nil)
	if ref.current == nil then
		local signal, set = Signals.createSignal(nil)
		ref.current = { get = signal, set = set }
	end
	local current = ref.current

	local pointCount = props.PointCount or props.Points and #props.Points or 0

	React.useLayoutEffect(function()
		local computed

		if props.ObservePoints then
			local observePoints = props.ObservePoints
			computed = Signals.createComputed(function(p)
				canvas.viewportRectGetter(p)
				return curvePointsToControlPoints(canvas, observePoints(p))
			end)
		else
			local points = props.Points or {}
			computed = Signals.createComputed(function(p)
				canvas.viewportRectGetter(p)
				return curvePointsToControlPoints(canvas, points)
			end)
		end

		return Signals.createEffect(function(p)
			local list = computed(p)
			local thickness = if props.ObserveThickness then props.ObserveThickness(p) else nil
			local instance = current.get(p)
			if instance then
				applyControlPoints(instance, list, maxPointsPerPath)
				if thickness then
					for _, child in instance:GetChildren() do
						child.Thickness = thickness
					end
				end
			end
		end)
	end, { canvas, props.ObservePoints, props.Points, props.ObserveThickness })

	local viewportVisibility = useViewportVisibility(function(p)
		local points = props.Points
		if not points or #points == 0 then
			return true
		end

		local x, y = math.huge, math.huge
		local x2, y2 = -math.huge, -math.huge
		for _, point in points do
			local positions = { point.Position }
			if point.LeftTangent then
				table.insert(positions, point.Position + point.LeftTangent)
			end
			if point.RightTangent then
				table.insert(positions, point.Position + point.RightTangent)
			end
			for _, position in positions do
				if x > position.X then
					x = position.X
				end
				if y > position.Y then
					y = position.Y
				end
				if x2 < position.X then
					x2 = position.X
				end
				if y2 < position.Y then
					y2 = position.Y
				end
			end
		end

		return p.isRectInViewport(Rect.new(x, y, x2, y2))
	end, { props.Points })

	if not viewportVisibility then
		return nil
	end

	local tag = props.Tag or ""
	local clipContents = props.ClipContents ~= nil and props.ClipContents

	local children = {}
	local count = 1
	for _ = 2, pointCount, maxPointsPerPath - 1 do
		children[tostring(count)] = React.createElement("Path2D", {
			Color3 = props.Color3 or StyleUtil.CURVE_COLOR3,
			Thickness = props.Thickness or StyleUtil.CURVE_THICKNESS,
			ZIndex = props.ZIndex,
			[React.Tag] = tag,
		})
		count += 1
	end

	return React.createElement(clipContents and "CanvasGroup" or "Frame", {
		ref = current.set,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = props.ZIndex,
	}, children)
end

return Curve