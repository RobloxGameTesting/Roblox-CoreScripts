local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(Foundation.Components.Types)

local useTokens = require(Foundation.Providers.Style.useTokens)

local function truncatePath(path, count: number) -- 2 equivalent calls inferred from this helper
	local result = {}
	for i = 1, count do
		if path[i] then
			result[i] = path[i]
		end
	end
	return result
end

local function buildPath(list, key: number, p) -- 2 equivalent calls inferred from this helper
	local path = truncatePath(list, key - 1) -- inferred equivalent call
	path[key] = p
	return path
end

local function useSubmenuHover()
	local tokens = useTokens()
	local time_100 = tokens.Time.Time_100
	local time_300 = tokens.Time.Time_300

	local state, setState = React.useState({})
	local ref = React.useRef({})
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	ref.current = state

	local callback = React.useCallback(function()
		if ref2.current then
			task.cancel(ref2.current)
			ref2.current = nil
		end
		if ref3.current then
			task.cancel(ref3.current)
			ref3.current = nil
		end
	end, {})

	local openAtDepth = React.useCallback(function(key: number, p, flag: boolean?)
		callback()

		if ref.current[key] == p then
			return
		end

		if flag then
			setState(function(list)
				return buildPath(list, key, p) -- inferred equivalent call
			end)

			return
		end

		ref2.current = task.delay(time_100, function()
			setState(function(list)
				return buildPath(list, key, p) -- inferred equivalent call
			end)

			ref2.current = nil
		end)
	end, { callback, time_100 })

	local closeAtDepth = React.useCallback(function(x: number)
		callback()

		if x > #ref.current then
			return
		end

		ref3.current = task.delay(time_300, function()
			setState(function(list)
				if #list < x then
					return list
				end

				return truncatePath(list, x - 1) -- inferred equivalent call
			end)
			ref3.current = nil
		end)
	end, { callback, time_300 })

	local reset = React.useCallback(function()
		callback()
		setState({})
	end, { callback })

	React.useEffect(function()
		return function()
			if ref2.current then
				task.cancel(ref2.current)
			end
			if ref3.current then
				task.cancel(ref3.current)
			end
		end
	end, {})

	return {
		openPath = state,
		openAtDepth = openAtDepth,
		closeAtDepth = closeAtDepth,
		reset = reset,
	}
end

return useSubmenuHover