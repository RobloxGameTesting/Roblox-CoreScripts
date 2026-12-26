local parent = script:FindFirstAncestor("CollectionViews").Parent
local React = require(parent.React)

local function useHorizontalWindowStartIndex(p, object, p2: number, flag: boolean)
	local state, setState = React.useState(1)

	local callback = React.useCallback(
		function()
			if flag then
				if p.current ~= nil then
					local x = p.current.CanvasPosition.X
					local x2 = object:getValue().X
					local sum = x2 + p2
					if sum > 0 then
						setState(math.max(1, math.floor(x / sum)))
					else
						setState(1)
					end
				end
			else
				setState(1)
			end
		end,
		{
			flag,
			p,
			object,
			p2,
		}
	)

	React.useEffect(function()
		callback()
	end, { callback })

	React.useEffect(
		function()
			if not flag then
				return nil
			end
			local connections = {}
			if p.current ~= nil then
				callback()
				table.insert(
					connections,
					p.current:GetPropertyChangedSignal("CanvasPosition"):Connect(callback)
				)

				table.insert(
					connections,
					p.current:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(callback)
				)
			end

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			p,
			callback,
			flag,
		}
	)

	return state
end

return useHorizontalWindowStartIndex