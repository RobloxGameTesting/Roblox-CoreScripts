-- 4 of 4 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Motion = script:FindFirstAncestor("Motion")
local Packages = Motion.Parent
local React = require(Packages.React)
local PresenceContext = require(Motion.AnimatePresence.PresenceContext)
local useIdFallback = require(Motion.AnimatePresence.utils).useIdFallback

local function PresenceProvider(props)
	if props == nil then
		error("PresenceProvider: props cannot be nil")
	end

	local children = props.children
	local isPresent = props.isPresent
	if isPresent == nil then
		isPresent = true
	end
	local passThroughData = props.passThroughData

	local id
	local success, result = pcall(function()
		id = useIdFallback()
	end)

	if not success then
		warn("PresenceProvider: Error generating ID:", result)
		id = "presence-" .. useIdFallback()
	end

	local childrenPresence
	local success, result = pcall(function()
		childrenPresence = React.useRef({})
	end)

	if not success then
		warn("PresenceProvider: Error creating childrenPresence ref:", result)
		childrenPresence = { current = {} }
	end

	local function onExitComplete(childId)
		if childrenPresence.current then
			childrenPresence.current[childId] = true
		end

		local allComplete = true
		for _childKey, completed in pairs(childrenPresence.current) do
			if not completed then
				allComplete = false
				break
			end
		end

		if allComplete and props.onExitComplete then
			props.onExitComplete()
		end
	end

	local function register(key)
		childrenPresence.current[key] = false

		return function()
			childrenPresence.current[key] = nil
		end
	end

	local contextValue = {
		id = id,
		isPresent = isPresent,
		register = register,
		onExitComplete = onExitComplete,
		passThroughData = passThroughData,
	}

	local _presenceResult
	local success, result = pcall(function()
		_presenceResult = React.createElement(PresenceContext.Provider, { value = contextValue }, children)
	end)

	if not success then
		warn("PresenceProvider: Error creating PresenceContext.Provider:", result)
	end

	return _presenceResult or React.createElement(React.Fragment, {}, children)
end

return PresenceProvider