local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent
local React = require(parent.React)

local getHardwareSafeAreaInsets = require(script.Parent.getHardwareSafeAreaInsets)

local function useHardwareInsets(instance)
	local state, setState = React.useState(getHardwareSafeAreaInsets)

	React.useEffect(function()
		local absoluteSizeChangedConnection

		if instance then
			absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				setState(function(data)
					local hardwareSafeAreaInsets = getHardwareSafeAreaInsets()

					if
						hardwareSafeAreaInsets.bottom ~= data.bottom
						or hardwareSafeAreaInsets.top ~= data.top
						or hardwareSafeAreaInsets.left ~= data.left
						or hardwareSafeAreaInsets.right ~= data.right
					then
						return hardwareSafeAreaInsets
					end
					return data
				end)
			end)
		end

		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { instance })

	return state
end

return useHardwareInsets