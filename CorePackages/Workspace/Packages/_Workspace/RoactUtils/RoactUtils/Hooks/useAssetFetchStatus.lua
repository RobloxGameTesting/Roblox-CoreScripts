local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local ContentProvider = game:GetService("ContentProvider")

local React = require(parent.React)

local function useAssetFetchStatus(kind: string?)
	local state, setState = React.useState(Enum.AssetFetchStatus.None)

	React.useEffect(function()
		setState(Enum.AssetFetchStatus.None)

		if not kind or kind == "" then
			return
		end

		local connection = ContentProvider:GetAssetFetchStatusChangedSignal(kind):Connect(function(p)
			setState(p)
		end)

		local assetFetchStatus = ContentProvider:GetAssetFetchStatus(kind)
		setState(assetFetchStatus)

		return function()
			connection:Disconnect()
		end
	end, { kind })

	return state
end

return useAssetFetchStatus