-- 2 of 2 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Motion = script.Parent.Parent
local Packages = Motion.Parent
local React = require(Packages.React)
local PresenceContext = require(script.Parent.PresenceContext)

local function isPresent(context) -- 1 equivalent call inferred from this helper
	if context == nil then
		return true
	end
	return context.isPresent
end

local function useIsPresent()
	return isPresent(React.useContext(PresenceContext)) -- inferred equivalent call
end

return {
	useIsPresent = useIsPresent,
	isPresent = isPresent,
}