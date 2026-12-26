local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local ArgCheck = require(parent.ArgCheck)
local React = require(parent.React)
local Dash = require(parent.Dash)

local useStore = require(script.Parent.useStore)

local function fn(a, b): boolean
	return a == b
end

function useSelectorWithStore(current, callback, store)
	local _, fn2 = React.useReducer(function(x: number)
		return x + 1
	end, 0)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)

	local state = store:getState()
	local current2

	local success, message = pcall(function()
		if current ~= ref2.current or state ~= ref3.current or ref.current then
			local result = current(state)

			if ref4.current == nil or not callback(result, ref4.current) then
				current2 = result
			else
				current2 = ref4.current
			end
		else
			current2 = ref4.current
		end
	end)

	if not success then
		if ref.current then
			message = string.format(
				"%s\nThe error may be correlated with this previous error:\n%s\n\n",
				tostring(message),
				tostring(ref.current)
			)
		end

		error(message)
	end

	React.useLayoutEffect(function()
		ref2.current = current
		ref3.current = state
		ref4.current = current2
		ref.current = nil
	end)

	React.useLayoutEffect(function()
		local function checkForUpdates(current) -- 1 equivalent call inferred from this helper
			local success, current3 = pcall(function(): boolean
				if current == ref3.current then
					return false
				end

				assert(ref2.current, "latestSelector")
				local current3 = ref2.current(current)

				if callback(current3, ref4.current) then
					return false
				end

				ref4.current = current3
				ref3.current = current
				return true
			end)
			if not success then
				current3 = current3 or "Error"

				ref.current = current3
			end

			if current3 then
				fn2(nil)
			end
		end
		local changedConnection = store.changed:connect(checkForUpdates)

		checkForUpdates(store:getState()) -- inferred equivalent call

		return function()
			changedConnection:disconnect()
		end
	end, { store })

	return current2
end

function useSelector(current, callback)
	ArgCheck.isNotNil(current, "selector")
	ArgCheck.assert(Dash.isCallable(current), "useSelector expects 'selector' to be callable")
	ArgCheck.isTypeOrNil(callback, "function", "equalityFn")

	local store = useStore()

	local selectorWithStore = useSelectorWithStore(current, callback or fn, store)

	return selectorWithStore
end

return useSelector