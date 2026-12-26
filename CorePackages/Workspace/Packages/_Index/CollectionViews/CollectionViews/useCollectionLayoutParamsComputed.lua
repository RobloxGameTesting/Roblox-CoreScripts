local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local Signals = require(parent.Signals)
local Display = require(parent.Display)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local defineFastFlag = game:DefineFastFlag("LuaAppFixComputedSideMarginResponsiveBreakpoint", false)

local CollectionLayoutCalculators = require(CollectionViews.CollectionLayoutCalculators)
local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)

local GAME_CAROUSEL_SIDE_COMPACT_PADDING = DiscoveryTypes.Constants.GAME_CAROUSEL_SIDE_COMPACT_PADDING
local GAME_CAROUSEL_SIDE_WIDE_PADDING = DiscoveryTypes.Constants.GAME_CAROUSEL_SIDE_WIDE_PADDING

local function useCollectionLayoutParamsComputed(instance, p: number?)
	local CollectionLayoutCalculators2 = CollectionLayoutCalculators
	local tokens = useTokens()
	local preferredInput = usePreferredInput()
	local appPolicy = useAppPolicy(function(p)
		return p.useGridPageLayout()
	end)

	local fn, fn2 = React.useMemo(function()
		return Signals.createSignal(false)
	end, {})
	local breakpointXOrSmaller = useBreakpointXOrSmaller(
		if defineFastFlag then Responsive.Keys.Small else Responsive.Keys.Medium
	)
	fn2(breakpointXOrSmaller)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local getViewportSize = Display.GetDisplayStore(p).getViewportSize
			local viewportSize = getViewportSize(p)

			return viewportSize and viewportSize.X or 0
		end)
	end, {})

	local fn3, fn4 = React.useMemo(function()
		local result = computed(false)
		return Signals.createSignal(result)
	end, {})

	local computed2 = React.useMemo(
		function()
			return Signals.createComputed(function(p2)
				if p then
					return p
				elseif not appPolicy then
					local result = fn(p2)
					if result then
						return GAME_CAROUSEL_SIDE_COMPACT_PADDING
					end
					return GAME_CAROUSEL_SIDE_WIDE_PADDING
				end
				local result = computed(p2)
				local result2 = fn3(p2)
				return CollectionLayoutCalculators2.calculateSideMargin(result2, tokens, result)
			end)
		end,
		{
			computed,
			fn3,
			fn,
			p,
			CollectionLayoutCalculators2,
			tokens,
			appPolicy,
		}
	)

	local computed3 = React.useMemo(function()
		return Signals.createComputed(function(p)
			local result = computed(p)
			local result2 = fn3(p)
			return CollectionLayoutCalculators2.calculateColumnGap(result2, tokens, result)
		end)
	end, { computed, fn3, CollectionLayoutCalculators2, tokens })

	local callback = React.useCallback(function(p)
		return Signals.createComputed(function(p2)
			local result = fn3(p2)
			local result2 = computed2(p2)
			local result3 = computed3(p2)

			return CollectionLayoutCalculators2.calculateNumColumns(result, result2, result3, p, tokens)
		end)
	end, { fn3, computed2, computed3, CollectionLayoutCalculators2, tokens })

	local callback2 = React.useCallback(function(vector2: Vector2)
		local x = vector2.X
		fn4(x)
	end, { fn4 })

	React.useEffect(function()
		local absoluteSizeChangedConnection
		if instance then
			callback2(instance.AbsoluteSize)
			absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				callback2(instance.AbsoluteSize)
			end)
		end
		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { callback2, instance })

	local callback3 = React.useCallback(
		function(p)
			return Signals.createComputed(function(p2)
				local numColumns = callback(p)(p2)
				local columnGap = computed3(p2)
				local sideMargin = computed2(p2)

				local fractionalItemAmount = CollectionLayoutCalculators2.calculateFractionalItemAmount(
					p,
					preferredInput
				)
				local verticalPadding = CollectionLayoutCalculators2.calculateVerticalPadding(tokens, p)
				local maxTilesToShow = CollectionLayoutCalculators2.calculateMaxTilesToShow(preferredInput)

				return {
					numColumns = numColumns,
					fractionalItemAmount = fractionalItemAmount,
					columnGap = columnGap,
					sideMargin = sideMargin,
					verticalPadding = verticalPadding,
					maxTilesToShow = maxTilesToShow,
				}
			end)
		end,
		{
			callback,
			computed3,
			computed2,
			preferredInput,
			tokens,
			CollectionLayoutCalculators2,
		}
	)

	return callback3
end

return useCollectionLayoutParamsComputed