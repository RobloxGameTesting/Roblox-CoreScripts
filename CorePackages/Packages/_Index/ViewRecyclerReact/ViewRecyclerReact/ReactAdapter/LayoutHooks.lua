local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local Layout = require(ViewRecyclerReact.Parent.ViewRecycler).Layout
local React = require(ViewRecyclerReact.Parent.React)

local function useManagedLayout(fn, p)
	local result = React.useMemo(fn, p)
	React.useEffect(function()
		return function()
			result.destroy()
		end
	end, { result })
	return result
end

local function useUniformLayout(data)
	return useManagedLayout(function()
		return Layout.uniform(data)
	end, {
		data.itemLength,
		data.spacing,
		data.paddingBefore,
		data.paddingAfter,
	})
end

local function useMeasuredLayout(p)
	local measured = React.useMemo(function()
		return Layout.measured(p)
	end, {})
	React.useEffect(function()
		return function()
			measured.destroy()
		end
	end, { measured })
	return measured
end

return {
	useMeasuredLayout = useMeasuredLayout,
	useUniformLayout = useUniformLayout,
}