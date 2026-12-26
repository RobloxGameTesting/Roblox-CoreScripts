local Package = script.Parent.Parent

local React = require(Package.React)
local useEventConnection = require(Package.ReactUtils).useEventConnection

local findLocalTextSource = require(script.Parent.findLocalTextSource)

local function useCanSendToChannel(instance, p: string?)
	local state, setState = React.useState(function()
		return findLocalTextSource(instance, p)
	end)

	local callback = React.useCallback(function()
		setState(findLocalTextSource(instance, p))
	end, { instance, p })

	React.useEffect(callback, { callback })

	useEventConnection(if instance then instance.ChildAdded else nil, callback, { callback })
	useEventConnection(if instance then instance.ChildRemoved else nil, callback, { callback })

	local function evaluateCanSend() -- 2 equivalent calls inferred from this helper
		if instance == nil or p == nil then
			return true
		end
		return state ~= nil and state.CanSend
	end

	local state2, setState2 = React.useState(evaluateCanSend)

	React.useEffect(function()
		setState2(evaluateCanSend()) -- inferred equivalent call
	end, { instance, p, state })

	useEventConnection(if state then state:GetPropertyChangedSignal("CanSend") else nil, function()
		setState2(evaluateCanSend()) -- inferred equivalent call
	end, { instance, p, state })

	return state2
end

return { useCanSendToChannel = useCanSendToChannel }