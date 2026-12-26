local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local Foundation = require(parent2.Foundation)
local React = require(parent2.React)
local ReactOtter = require(parent2.ReactOtter)

local GalleryButtonContentView = require(script.Parent.GalleryButtonContentView)
local Types = require(parent.Types)

local useTokens = Foundation.Hooks.useTokens

local options = {
	dampingRatio = 1,
	frequency = 4,
}

local function getOtherSlot(current): number -- 1 equivalent call inferred from this helper
	return if current == 1 then 2 else 1
end

local function getThumbnailProgress(p, p2) -- 2 equivalent calls inferred from this helper
	return if p2 == 1 then p.thumbnail1 else p.thumbnail2
end

local function getProgressGoal(flag: boolean) -- 3 equivalent calls inferred from this helper
	return ReactOtter.spring(if flag then 1 else 0, options)
end

local function createThumbnailBindings(animatedBinding, p)
	return {
		style = animatedBinding:map(function(value)
			return {
				Color3 = Color3.new(1, 1, 1),
				Transparency = 1 - math.clamp(getThumbnailProgress(value, p), 0, 1), -- inferred equivalent call
			}
		end),
		scale = animatedBinding:map(function(value)
			return math.lerp(0.5, 1, math.clamp(getThumbnailProgress(value, p), 0, 1)) -- inferred equivalent call
		end),
	}
end

local function useGalleryButtonContentViewModel(current)
	local tokens = useTokens()

	local activeSlot, setActiveSlot = React.useState(1)
	local slotCaptures, setSlotCaptures = React.useState({ current })
	local ref = React.useRef(1)
	local ref2 = React.useRef(current)

	local callback = React.useCallback(function()
		setSlotCaptures(function(byActiveSlot)
			return if current then { [activeSlot] = byActiveSlot[activeSlot] } else {}
		end)
	end, { current, activeSlot })

	local animatedBinding, fn = ReactOtter.useAnimatedBinding({
		icon = if current then 1 else 0,
		thumbnail1 = if current then 1 else 0,
		thumbnail2 = 0,
	}, callback)

	React.useEffect(function()
		local refCurrent = ref2.current
		ref2.current = current
		if refCurrent == current then
			return
		end

		local current2 = ref.current
		if refCurrent and current then
			current2 = getOtherSlot(current2) -- inferred equivalent call
			ref.current = current2
		end

		if current then
			setSlotCaptures(function(p)
				local clone = table.clone(p)
				clone[current2] = current
				return clone
			end)
		end
		setActiveSlot(current2)
		fn({
			icon = getProgressGoal(current ~= nil), -- inferred equivalent call
			thumbnail1 = getProgressGoal(current ~= nil and current2 == 1), -- inferred equivalent call
			thumbnail2 = getProgressGoal(current ~= nil and current2 == 2), -- inferred equivalent call
		})
	end, { current })

	local emphasis = tokens.Color.Content.Emphasis

	local result = React.useMemo(function()
		return {
			iconStyle = animatedBinding:map(function(value)
				return {
					Color3 = emphasis.Color3,
					Transparency = math.lerp(emphasis.Transparency, 1, math.clamp(value.icon, 0, 1)),
				}
			end),
			iconScale = animatedBinding:map(function(value): number
				local value2 = (value.icon - 0.1) / 0.9
				return math.lerp(1, 0.5, math.clamp(value2, 0, 1))
			end),
			thumbnails = {
				[1] = createThumbnailBindings(animatedBinding, 1),
				[2] = createThumbnailBindings(animatedBinding, 2),
			},
		}
	end, { animatedBinding, emphasis })

	return {
		activeSlot = activeSlot,
		slotCaptures = slotCaptures,
		iconStyle = result.iconStyle,
		iconScale = result.iconScale,
		thumbnails = result.thumbnails,
	}
end

return useGalleryButtonContentViewModel