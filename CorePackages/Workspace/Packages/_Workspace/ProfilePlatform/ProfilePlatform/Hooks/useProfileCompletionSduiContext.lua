local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local Foundation = require(parent.Foundation)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local CollectionViews = require(parent.CollectionViews)
local calculateItemWidth = CollectionViews.calculateItemWidth
local AppPage = require(parent.RobloxAppEnums).AppPage
local useTokens = Foundation.Hooks.useTokens

local getSduiServiceDependenciesStore = SduiCoreSystem.getSduiServiceDependenciesStore

local function computePeekFraction(
	containerWidth: number,
	sideMargin: number,
	p: number,
	medium: number,
	size_1500: number
): number -- 1 equivalent call inferred from this helper
	local difference = size_1500 - medium
	if difference <= 0 then
		return 0
	end
	local difference2 = containerWidth - sideMargin - (p - 1) * medium - size_1500
	if difference2 <= 0 then
		return 0
	end
	return math.clamp(p * difference / difference2, 0, 0.5)
end

local function useProfileCompletionSduiContext(p)
	local tokens = useTokens()
	local medium = tokens.Gap.Medium
	local size_1500 = tokens.Size.Size_1500

	local fractionalItemAmount = React.useMemo(function()
		return computePeekFraction(p.containerWidth, p.sideMargin, 1, medium, size_1500) -- inferred equivalent call
	end, { p.containerWidth, p.sideMargin, medium, size_1500 })

	local itemWidth = React.useMemo(function()
		return calculateItemWidth(1, medium, p.sideMargin, p.containerWidth, fractionalItemAmount)
	end, { medium, p.sideMargin, p.containerWidth, fractionalItemAmount })

	local fn, fn2 = React.useMemo(function()
		return Signals.createSignal({
			numColumns = 1,
			fractionalItemAmount = fractionalItemAmount,
			columnGap = medium,
			sideMargin = p.sideMargin,
			verticalPadding = 0,
			itemWidth = itemWidth,
		})
	end, {})

	React.useEffect(function()
		fn2({
			numColumns = 1,
			fractionalItemAmount = fractionalItemAmount,
			columnGap = medium,
			sideMargin = p.sideMargin,
			verticalPadding = 0,
			itemWidth = itemWidth,
		})
	end, { fractionalItemAmount, medium, p.sideMargin, itemWidth, fn2 })

	local getPageLayoutConfig = React.useCallback(function(_)
		return Signals.createComputed(function(p)
			return fn(p)
		end)
	end, { fn })

	local profilePlatform = AppPage.ProfilePlatform
	local result = React.useMemo(function()
		return {
			dependencies = getSduiServiceDependenciesStore().getDependencies(profilePlatform),
			appPage = profilePlatform,
			getPageLayoutConfig = getPageLayoutConfig,
		}
	end, { profilePlatform, getPageLayoutConfig })

	return result
end

return useProfileCompletionSduiContext