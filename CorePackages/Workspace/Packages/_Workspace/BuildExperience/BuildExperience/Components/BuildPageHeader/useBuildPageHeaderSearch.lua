local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)

local FIntBuildCompactSearchFadeMilliseconds = require(BuildExperience.Flags.FIntBuildCompactSearchFadeMilliseconds)
local createSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore.createSearchQueryStore)
local releaseFocusWithin = require(BuildExperience.utils.releaseFocusWithin)

local function useBuildPageHeaderSearch(p)
	local searchQueryStore = p.searchQueryStore
	local ref = React.useRef(nil)
	local isSearchActive = searchQueryStore.useIsSearchActive()
	local isCompactSearchOpen = p.isCompact and isSearchActive
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion
	local motion, fn = Motion.useMotion({ progress = if isCompactSearchOpen then 1 else 0 })

	React.useEffect(function()
		if not isSearchActive then
			releaseFocusWithin(ref.current)
		end
	end, { isSearchActive })

	local ref2 = React.useRef(p.isCompact)
	ref2.current = p.isCompact

	React.useEffect(function()
		return function()
			if ref2.current then
				searchQueryStore.endSearch()
			else
				searchQueryStore.setIsSearchActive(false)
			end
		end
	end, { searchQueryStore })

	React.useEffect(function()
		fn(Motion.createState({ progress = if isCompactSearchOpen then 1 else 0 }, {
			default = Motion.transition({
				duration = if reducedMotion then 0 else FIntBuildCompactSearchFadeMilliseconds / 1000,
				easingStyle = Enum.EasingStyle.Quad,
			}),
		}))
	end, { fn, isCompactSearchOpen, reducedMotion })

	return {
		isCompactSearchOpen = isCompactSearchOpen,
		fadeProgress = motion.progress,
		headerRef = ref,
	}
end

return useBuildPageHeaderSearch