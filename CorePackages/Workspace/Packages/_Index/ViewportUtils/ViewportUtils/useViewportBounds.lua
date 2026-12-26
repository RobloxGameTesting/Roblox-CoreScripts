local ViewportUtils = script:FindFirstAncestor("ViewportUtils")
local parent = ViewportUtils.Parent
local Display = require(parent.Display)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)

local intersectBounds = require(script.Parent.intersectBounds)
local useClipAncestorBounds = require(script.Parent.useClipAncestorBounds)

local defineFastFlag = game:DefineFastFlag("LuaAppFixFrameBoundsImpressions", false)

local FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold = SharedFlags.FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold
local defineFastFlag2 = game:DefineFastFlag("LuaAppThrottleViewportBoundsScreenSize", false)
local FIntLuaAppViewportBoundsScreenSizeThreshold = SharedFlags.FIntLuaAppViewportBoundsScreenSizeThreshold

local FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions = SharedFlags.FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions
local FFlagLuaAppRespectClipAncestorImpressions = SharedFlags.FFlagLuaAppRespectClipAncestorImpressions
local defineFastFlag3 = game:DefineFastFlag("LuaAppUseViewportBoundsInsetFix", false)
local FFlagUnifyShortcutBarFixImpressions = SharedFlags.FFlagUnifyShortcutBarFixImpressions

local function boundsEqual(a, b): boolean -- 1 equivalent call inferred from this helper
	return a.min == b.min and a.max == b.max
end

local function screenSizeBoundsEqual(a, b): boolean
	return FIntLuaAppViewportBoundsScreenSizeThreshold > math.abs(a.max.X - b.max.X)
		and FIntLuaAppViewportBoundsScreenSizeThreshold > math.abs(a.max.Y - b.max.Y)
		and a.min.X == b.min.X
		and a.min.Y == b.min.Y
end

local zeros = { min = Vector2.zero, max = Vector2.zero }

local function calculateClampedViewportBounds(absolutePosition: Vector2?, absoluteSize: Vector2?, p)
	local vector = absolutePosition or Vector2.zero
	local vector_2 = vector + (absoluteSize or Vector2.zero)

	local x = math.max(p.min.X, vector.X)
	local x2 = math.min(p.max.X, vector_2.X)
	local y = math.max(p.min.Y, vector.Y)
	local y2 = math.min(p.max.Y, vector_2.Y)

	if defineFastFlag and (x >= x2 or y >= y2) then
		return zeros
	end

	return { min = Vector2.new(x, y), max = Vector2.new(x2, y2) }
end

local function useViewportBounds(p, flag: boolean?, flag2: boolean?, value: number?)
	local y = if FFlagUnifyShortcutBarFixImpressions then value or 0 else nil
	local v

	if defineFastFlag2 then
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local displayStore = Display.GetDisplayStore(p)
				local viewportSize = displayStore.getViewportSize(p)
				local topBarHeight = displayStore.getTopBarHeight(p)

				local guiInset = if defineFastFlag3 then nil else displayStore.getGuiInset(p)
				return {
					min = Vector2.new(0, topBarHeight),
					max = Vector2.new(
						viewportSize.X,
						if defineFastFlag3 or flag then viewportSize.Y else viewportSize.Y - guiInset.bottom
					) - (if FFlagUnifyShortcutBarFixImpressions then Vector2.new(0, y) else Vector2.zero),
				}
			end, screenSizeBoundsEqual)
		end, { flag, if FFlagUnifyShortcutBarFixImpressions then y else nil })

		v = SignalsReact.useSignalState(computed)
	else
		local signalState = SignalsReact.useSignalState(function(p)
			return Display.GetDisplayStore(p).getViewportSize(p)
		end)
		local signalState2 = SignalsReact.useSignalState(function(p)
			return Display.GetDisplayStore(p).getTopBarHeight(p)
		end)

		local signalState3 = if defineFastFlag3
			then nil
			else SignalsReact.useSignalState(function(p)
				return Display.GetDisplayStore(p).getGuiInset(p)
			end)

		v = React.useMemo(
			function()
				return {
					min = Vector2.new(0, signalState2),
					max = Vector2.new(
						signalState.X,
						if defineFastFlag3 or flag then signalState.Y else signalState.Y - signalState3.bottom
					) - (if FFlagUnifyShortcutBarFixImpressions then Vector2.new(0, y) else Vector2.zero),
				}
			end,
			{
				signalState2,
				signalState,
				if defineFastFlag3 then nil else signalState3,
				flag,
				if FFlagUnifyShortcutBarFixImpressions then y else nil,
			}
		)
	end

	local clipAncestorBounds =
		if FFlagLuaAppRespectClipAncestorImpressions then useClipAncestorBounds(if flag2 then p else nil) else nil

	local state, setState = React.useState(zeros)

	local fn = if defineFastFlag
		then React.useCallback(function(p)
			setState(function(p2)
				if boundsEqual(p2, p) then -- inferred equivalent call
					return p2
				end
				return p
			end)
		end, {})
		else setState

	React.useEffect(
		function()
			local connections = {}
			local current
			if p then
				current = p.current
			end

			if current then
				local absolutePosition = current.AbsolutePosition
				local absoluteSize = current.AbsoluteSize
				local lastAbsolutePosition = if defineFastFlag then absolutePosition else nil
				local lastAbsoluteSize = if defineFastFlag2 then absoluteSize else nil
				fn(
					if FFlagLuaAppRespectClipAncestorImpressions then intersectBounds({
						min = absolutePosition,
						max = absolutePosition + absoluteSize,
					}, v) else calculateClampedViewportBounds(
						absolutePosition,
						absoluteSize,
						v
					)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
						absolutePosition = current.AbsolutePosition

						if defineFastFlag then
							local offset = absolutePosition - lastAbsolutePosition
							if
								FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold > math.abs(offset.X)
								and FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold > math.abs(offset.Y)
							then
								return
							end
							lastAbsolutePosition = absolutePosition
						end

						fn(
							if FFlagLuaAppRespectClipAncestorImpressions then intersectBounds({
								min = absolutePosition,
								max = absolutePosition + absoluteSize,
							}, v) else calculateClampedViewportBounds(
								absolutePosition,
								absoluteSize,
								v
							)
						)
					end)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
						absoluteSize = current.AbsoluteSize

						if defineFastFlag2 then
							local vector = absoluteSize - lastAbsoluteSize
							if
								FIntLuaAppViewportBoundsScreenSizeThreshold > math.abs(vector.X)
								and FIntLuaAppViewportBoundsScreenSizeThreshold > math.abs(vector.Y)
							then
								return
							end
							lastAbsoluteSize = absoluteSize
						end

						fn(if FFlagLuaAppRespectClipAncestorImpressions then intersectBounds({
							min = absolutePosition,
							max = absolutePosition + absoluteSize,
						}, v) else calculateClampedViewportBounds(absolutePosition, absoluteSize, v))
					end)
				)
			else
				fn(v)
			end

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			p,
			v,
			if FFlagLuaAppRespectClipAncestorImpressions then fn else nil,
		}
	)

	local v2 = if FFlagLuaAppRespectClipAncestorImpressions
		then React.useMemo(function()
			return if clipAncestorBounds then intersectBounds(state, clipAncestorBounds) else state
		end, { state, clipAncestorBounds })
		else state

	return
		if FFlagLuaAppRespectClipAncestorImpressions then v2 else state,
		if FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions then v else nil
end

return useViewportBounds