local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local RunService = game:GetService("RunService")

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local View = Foundation.View
local useEventConnection = ReactUtils.useEventConnection
local useTokens = Foundation.Hooks.useTokens

local function RingingIndicator(props)
	local tokens = useTokens()
	local state, setState = React.useBinding(0)

	useEventConnection(RunService.Heartbeat, function(x: number)
		setState((state:getValue() + x) % 1.2)
	end)

	local default = tokens.Color.Content.Default
	local result = React.useMemo(function()
		return state:map(function(value: number)
			return math.floor(value / 1.2 * 3) + 1
		end)
	end, { state })
	local children = React.useMemo(function()
		local children = {}
		for i = 1, 3 do
			children[`Dot{i}`] = React.createElement(View, {
				LayoutOrder = i,
				Size = UDim2.fromOffset(3, 3),
				backgroundStyle = result:map(function(value: number)
					return {
						Color3 = default.Color3,
						Transparency = if value == i then default.Transparency else 0.7,
					}
				end),
				tag = "radius-circle",
			})
		end
		return children
	end, { result, default })

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-x-center align-y-center gap-xxsmall size-400-400",
		testId = props.testId,
	}, children)
end

return RingingIndicator