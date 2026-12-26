local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

local TooltipContext = require(script.Parent.TooltipContext)

function TooltipProvider(props)
	local state, setState = React.useState(nil)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(nil)

	local ref4 = React.useRef({})

	local callback = React.useCallback(function(current)
		setState(current)
		ref.current = current

		if ref.current and ref2.current and ref.current.id == ref2.current.id then
			ref2.current = nil
		end
	end, {})

	local callback2 = React.useCallback(function(id: string)
		if ref and ref.current and ref.current.id == id then
			callback(nil)
		end
		if ref2 and ref2.current and ref2.current.id == id then
			ref2.current = nil
		end

		local found
		for _, v in pairs(ref4.current) do
			if v.id == id then
				found = v
				break
			end
		end

		if found and found.priority and ref4.current[found.priority] then
			ref4.current[found.priority] = nil
		end
	end, { state })

	ref3.current = React.useCallback(function()
		if ref.current or ref2.current then
			return
		end

		local current = ref4.current
		local currents = {}

		for _, current2 in pairs(current) do
			table.insert(currents, current2)
		end

		table.sort(currents, function(a, b)
			return a.priority > b.priority
		end)

		local current2 = currents[1]
		if not current2 then
			return
		end

		ref2.current = current2

		task.delay(current2.showDelay / 1000, function()
			callback(current2)

			task.delay(current2.dismissDelay / 1000, function()
				callback2(current2.id)
				if ref3.current then
					ref3.current()
				end
			end)
		end)
	end, { state })

	local function fn() -- 3 equivalent calls inferred from this helper
		if ref3.current then
			ref3.current()
		end
	end

	local value = React.useMemo(function()
		return {
			registerTooltip = function(id: string, priority: number, showDelay: number, dismissDelay: number)
				if not ref4.current[priority] then
					table.insert(ref4.current, priority, {
						id = id,
						priority = priority,
						showDelay = showDelay,
						dismissDelay = dismissDelay,
					})
					fn() -- inferred equivalent call
				end
			end,
			unregisterTooltip = function(p: string)
				callback2(p)
				fn() -- inferred equivalent call
			end,
			dismissTooltip = function(p: string, _: string?)
				callback2(p)
				fn() -- inferred equivalent call
			end,
			isCurrentTooltip = function(id: string)
				return state and state.id == id
			end,
		}
	end, { state })

	return React.createElement(TooltipContext.Provider, { value = value }, props.children)
end

return TooltipProvider