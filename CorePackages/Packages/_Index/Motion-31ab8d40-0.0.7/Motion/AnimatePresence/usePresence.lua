-- 2 of 2 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Motion = script.Parent.Parent
local Packages = Motion.Parent
local React = require(Packages.React)
local PresenceContext = require(script.Parent.PresenceContext)
local PresenceUtils = require(script.Parent.PresenceUtils)
local isPresent = PresenceUtils.isPresent

local function usePresence()
	local context = React.useContext(PresenceContext)

	local id = context.id
	local _isPresentValue = context.isPresent
	local onExitComplete = context.onExitComplete
	local passThroughData = context.passThroughData

	local safeToRemove = React.useCallback(function()
		if onExitComplete then
			onExitComplete(id)
		end
	end, { onExitComplete, id })

	return {
		isPresent = isPresent(context),
		id = id,
		onExitComplete = safeToRemove,
		passThroughData = passThroughData,
	}
end

return usePresence