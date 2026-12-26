local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local React = require(parent.React)
local usePrevious = require(parent.RoactUtils).Hooks.usePrevious
local ArgCheck = require(parent.ArgCheck)

local defineFastFlag = game:DefineFastFlag("LuaAppEnableWaitForPropWrapperAssert", false)

local function WaitForPropWrapper(data)
	local waitForProp = data.waitForProp
	local maxUpdatesToDelay = data.maxUpdatesToDelay
	local wrappedComponent = data.wrappedComponent

	local previous = usePrevious(waitForProp)
	local state, setState = React.useState(maxUpdatesToDelay)
	local flag = previous ~= nil and waitForProp == nil and maxUpdatesToDelay ~= nil and maxUpdatesToDelay > state

	React.useEffect(function()
		if not maxUpdatesToDelay then
			return
		end

		if waitForProp ~= nil then
			return
		end

		if flag then
			task.delay(0, function()
				setState(maxUpdatesToDelay)
			end)
		elseif state and state > 0 then
			task.delay(0, function()
				setState(state - 1)
			end)
		end
	end, { waitForProp, maxUpdatesToDelay, state, flag })

	local flag2 = true
	if waitForProp == nil and maxUpdatesToDelay ~= nil then
		if flag or state and state > 0 then
			flag2 = false
		elseif defineFastFlag then
			ArgCheck.assert(
				waitForProp,
				`Missing data for prop for this game collection, after waiting {maxUpdatesToDelay} updates`
			)
		end
	end

	if flag2 then
		return wrappedComponent
	end
	return nil
end

return WaitForPropWrapper