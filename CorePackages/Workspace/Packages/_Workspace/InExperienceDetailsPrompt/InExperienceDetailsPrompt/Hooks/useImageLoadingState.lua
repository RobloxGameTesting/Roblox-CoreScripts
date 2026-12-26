local ContentProvider = game:GetService("ContentProvider")
local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)

local function useImageLoadingState(kind: string?)
	local state, setState = React.useState(false)

	React.useEffect(function()
		if not kind or kind == "" then
			setState(false)
			return
		end

		local assetFetchStatus = ContentProvider:GetAssetFetchStatus(kind)
		if assetFetchStatus == Enum.AssetFetchStatus.Success then
			setState(true)
			return
		end

		setState(false)
		local flag = true

		task.spawn(function()
			ContentProvider:PreloadAsync({ kind }, function(a, b)
				if flag and a == kind and b == Enum.AssetFetchStatus.Success then
					setState(true)
				end
			end)
		end)

		return function()
			flag = false
		end
	end, { kind })

	return state
end

return useImageLoadingState