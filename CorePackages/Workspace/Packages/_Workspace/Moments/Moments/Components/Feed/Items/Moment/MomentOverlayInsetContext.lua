local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)

local context = React.createContext(0)

local context2 = if FFlagMomentsHideNavBarOnScroll then React.createContext(nil) else nil

local function useMomentOverlayInset()
	return React.useContext(context)
end

local function useMomentOverlayInsetRatio()
	if context2 == nil then
		return nil
	end

	return React.useContext(context2)
end

local function mapSlidingInsetPadding(object, p: number, p2: number)
	return object:map(function(value: number)
		return UDim.new(0, p2 + math.round(p * value))
	end)
end

return {
	Context = context,
	RatioContext = context2,
	useMomentOverlayInset = useMomentOverlayInset,
	useMomentOverlayInsetRatio = useMomentOverlayInsetRatio,
	mapSlidingInsetPadding = mapSlidingInsetPadding,
}