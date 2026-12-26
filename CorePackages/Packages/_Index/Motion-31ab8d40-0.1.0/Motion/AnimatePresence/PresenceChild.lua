-- 3 of 3 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Motion = script.Parent.Parent
local Packages = Motion.Parent
local React = require(Packages.React)
local useIdFallback = require(script.Parent.utils).useIdFallback

local PresenceContext = require(script.Parent.PresenceContext)

local function newChildrenMap() -- 1 equivalent call inferred from this helper
	return {}
end

local function PresenceChild(props)
	if not props.children or typeof(props.children) == "string" then
		error("PresenceChild: children must be a React.Element")
	end

	if not props.children.type then
		error("PresenceChild: children must be a React.Element")
	end

	if
		props.onExitComplete
		and typeof(props.onExitComplete) ~= "function"
		and not props.onExitComplete._isMockFunction
	then
		error("PresenceChild: onExitComplete must be a function")
	end

	local children = props.children
	local isPresent = props.isPresent
	local onExitComplete = props.onExitComplete
	local passThroughData = props.passThroughData
	local presenceId = props.presenceId

	local presenceChildrenRef = React.useRef(newChildrenMap()) -- inferred equivalent call
	local presenceChildren = presenceChildrenRef.current

	local function handleExitComplete(childId: string)
		presenceChildren[childId] = true

		local allComplete = true
		for _, isComplete in pairs(presenceChildren) do
			if not isComplete then
				allComplete = false
				break
			end
		end

		if allComplete and onExitComplete then
			onExitComplete()
		end
	end

	local isActuallyPresent = isPresent ~= false
	local contextValue = {
		id = presenceId or useIdFallback(),
		isPresent = isActuallyPresent,
		passThroughData = passThroughData,
		onExitComplete = handleExitComplete,
	}

	if isPresent ~= nil then
		for key, _ in pairs(presenceChildren) do
			presenceChildren[key] = false
		end
	end

	return React.createElement(PresenceContext.Provider, { value = contextValue }, children)
end

return PresenceChild