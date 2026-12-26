-- 2 of 3 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object
local StackViewInterpolator = require(parent.StackViewInterpolator)
local StackPresentationStyle = require(parent.StackPresentationStyle)

local transitionSpec = {
	frequency = 3,
	dampingRatio = 1,
}

local SlideFromRight = {
	transitionSpec = transitionSpec,
	screenInterpolator = StackViewInterpolator.forHorizontal,
}

local ModalSlideFromBottom = {
	transitionSpec = transitionSpec,
	screenInterpolator = StackViewInterpolator.forVertical,
}

local FadeInPlace = {
	transitionSpec = transitionSpec,
	screenInterpolator = StackViewInterpolator.forFade,
}

local function getDefaultTransitionConfig(_transitionProps, _prevTransitionProps, presentationStyle) -- 1 equivalent call inferred from this helper
	if presentationStyle == StackPresentationStyle.Modal then
		return ModalSlideFromBottom
	elseif presentationStyle == StackPresentationStyle.Overlay then
		return FadeInPlace
	end
	return SlideFromRight
end

local function getTransitionConfig(transitionConfigurer, transitionProps, prevTransitionProps, presentationStyle)
	local defaultConfig = getDefaultTransitionConfig(nil, nil, presentationStyle) -- inferred equivalent call
	if transitionConfigurer then
		return Object.assign(
			table.clone(defaultConfig),
			transitionConfigurer(transitionProps, prevTransitionProps, presentationStyle)
		)
	end

	return defaultConfig
end

return {
	getDefaultTransitionConfig = getDefaultTransitionConfig,
	getTransitionConfig = getTransitionConfig,
	SlideFromRight = SlideFromRight,
	ModalSlideFromBottom = ModalSlideFromBottom,
	FadeInPlace = FadeInPlace,
}