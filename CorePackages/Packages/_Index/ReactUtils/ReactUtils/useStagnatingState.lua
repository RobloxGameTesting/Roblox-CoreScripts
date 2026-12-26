local ReactUtils = script:FindFirstAncestor("ReactUtils")

local React = require(ReactUtils.Parent.React)

local function shallowEqual(current, current2): boolean
	if current == current2 then
		return true
	end

	if typeof(current) ~= typeof(current2) then
		return false
	end

	if typeof(current) == "table" then
		assert(typeof(current2) == "table", "Luau")

		if #current ~= #current2 then
			return false
		end

		for k in current do
			if current[k] ~= current2[k] then
				return false
			end
		end

		for k in current2 do
			if current[k] ~= current2[k] then
				return false
			end
		end

		return true
	end

	return current == current2
end

local function useStagnatingState(value, current)
	local ref = React.useRef(current)
	local ref2 = React.useRef(0)

	if not shallowEqual(ref.current, current) then
		ref.current = current
		ref2.current += 1
	end

	local state, setState = React.useState({
		tick = ref2.current,
		value = value,
	})

	local callback = React.useCallback(function(value2)
		if typeof(value2) == "function" then
			setState(function(p)
				local value3 = if p.tick == ref2.current then p.value else value
				return {
					tick = ref2.current,
					value = value2(value3),
				}
			end)
		else
			setState({
				tick = ref2.current,
				value = value2,
			})
		end
	end, { value })

	return if state.tick == ref2.current then state.value else value, callback
end

return useStagnatingState