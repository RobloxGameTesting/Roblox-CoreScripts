local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)

local FFlagBuildUpdatedSearchUXForGA = require(BuildExperience.Flags.FFlagBuildUpdatedSearchUXForGA)
local FIntBuildExperienceHomeTabsSlideMilliseconds = require(BuildExperience.Flags.FIntBuildExperienceHomeTabsSlideMilliseconds)

local function useBuildHomeTabsPageLayout(data)
	local v = math.max(0, FIntBuildExperienceHomeTabsSlideMilliseconds) / 1000

	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion

	local tabOrder = React.useMemo(function()
		local result = {}
		for i, tab in data.tabs do
			result[tostring(tab.id)] = i - 1
		end
		return result
	end, { data.tabs })

	local page = tabOrder[data.activeTab] or 0
	local motion, fn = Motion.useMotion({ page = page })

	if FFlagBuildUpdatedSearchUXForGA then
		React.useLayoutEffect(function()
			fn(Motion.createState({ page = page }, {
				default = Motion.transition({
					duration = if reducedMotion then 0 else v,
					easingStyle = Enum.EasingStyle.Quad,
				}),
			}))
		end, { page, fn, reducedMotion, v })
	else
		local ref = React.useRef(data.showTabs)
		local showTabs = data.showTabs
		React.useLayoutEffect(function()
			local v2 = showTabs and ref.current and not reducedMotion
			ref.current = showTabs
			fn(Motion.createState({ page = page }, {
				default = Motion.transition({
					duration = if v2 then v else 0,
					easingStyle = Enum.EasingStyle.Quad,
				}),
			}))
		end, { page, fn, reducedMotion, showTabs, v })
	end

	return {
		pageOffset = motion.page,
		tabOrder = tabOrder,
	}
end

return useBuildHomeTabsPageLayout