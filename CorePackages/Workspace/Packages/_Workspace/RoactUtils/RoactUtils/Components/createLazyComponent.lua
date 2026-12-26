local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local React = require(parent.React)

local types = require(RoactUtils.types)

local defineFastFlag = game:DefineFastFlag("LuaAppLazyComponentAsyncChunkLoad", false)

local function createLazyComponent(callback)
	local memo = React.memo(function(props)
		if defineFastFlag then
			local state, setState = React.useState({ state = "idle" })

			if state.state == "idle" then
				task.spawn(function()
					setState({ state = "pending" })
					local success, result = pcall(callback)
					if success then
						setState({ state = "resolved", component = result })
					else
						setState({ state = "failed", error = result })
					end
				end)
				return nil
			elseif state.state == "failed" then
				error(state.error, 0)
			elseif state.state == "pending" then
				return nil
			end

			return React.createElement(state.component, props)
		end
		local result = React.useMemo(callback, {})
		return React.createElement(result, props)
	end)

	return function(props)
		return React.createElement(memo, props)
	end
end

return createLazyComponent