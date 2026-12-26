local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AppComposition = require(parent.AppComposition)
local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)

local AnimatedChipGroupView = require(script.Parent.AnimatedChipGroupView)
local FFlagBuildFTUXChipFullBleed = require(BuildExperience.Flags.FFlagBuildFTUXChipFullBleed)
local FFlagBuildFTUXChipInfiniteScroll = require(BuildExperience.Flags.FFlagBuildFTUXChipInfiniteScroll)

local FFlagBuildExperienceKeepFTUXChipSkeletonUntilLoaded = require(BuildExperience.Flags.FFlagBuildExperienceKeepFTUXChipSkeletonUntilLoaded)
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens

local function useAnimatedChipGroupViewModel(data)
	local reducedMotion = usePreferences().reducedMotion
	local tokens = useTokens()
	local margin = if FFlagBuildFTUXChipFullBleed then AppComposition.useCompositionLayout().margin else nil
	local count = #data.chips
	local skeletonCount = data.skeletonCount
	if FFlagBuildFTUXChipInfiniteScroll and FFlagBuildExperienceKeepFTUXChipSkeletonUntilLoaded then
		local state, setState = React.useState(0)
		skeletonCount = math.max(data.skeletonCount, state)
		React.useEffect(function()
			local v = if data.skeletonCount == 1 and count > 0 then 1 else 0
			if state ~= v then
				setState(v)
			end
		end, { data.skeletonCount, count, state })
	end
	local v = if data.animateChips and count > 0 then (count - 1) * 0.15 + 0.25 else 0

	local motion, fn = Motion.useMotion({
		seconds = if reducedMotion then v else 0,
	})
	local ref = React.useRef({ count = 0, startTimes = {}, duration = 0 })
	local current = ref.current
	if current.count > count then
		current.count = 0
		current.startTimes = {}
		current.duration = 0
	end
	if data.animateChips then
		local value = if reducedMotion and current.duration == 0 then 0 else motion.seconds:getValue()
		for i = current.count + 1, count do
			local startTime = current.startTimes[i - 1]
			current.startTimes[i] = if startTime == nil then value else math.max(value, startTime + 0.15)
		end
		if current.count < count then
			current.duration = current.startTimes[count] + 0.25
		end
	end
	current.count = count
	local duration = if data.animateChips then current.duration else 0

	React.useEffect(function()
		local clamped = math.max(0, duration - motion.seconds:getValue())
		fn(Motion.createState({ seconds = duration }, {
			default = Motion.transition({
				duration = if reducedMotion then 0 else clamped,
				easingStyle = Enum.EasingStyle.Linear,
			}),
		}))
	end, { fn, duration, reducedMotion, motion.seconds })

	local chipAnimationStates = {}
	for k in data.chips do
		local startTime = current.startTimes[k] or 0
		chipAnimationStates[k] = {
			hasStarted = motion.seconds:map(function(value: number)
				return not data.animateChips or value >= startTime
			end),
			groupTransparency = motion.seconds:map(function(value: number): number
				if not data.animateChips then
					return 0
				end
				local clamped = math.clamp((value - startTime) / 0.25, 0, 1)
				return 1 - clamped
			end),
		}
	end

	return {
		chips = data.chips,
		chipGroupRef = data.chipGroupRef,
		chipAnimationStates = chipAnimationStates,
		skeletonCount = skeletonCount,
		tokens = tokens,
		edgeMargin = margin,
	}
end

return useAnimatedChipGroupViewModel