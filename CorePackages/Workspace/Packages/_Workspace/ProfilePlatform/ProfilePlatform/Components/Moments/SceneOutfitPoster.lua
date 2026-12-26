local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens

local function SceneOutfitPoster(props)
	local tokens = useTokens()
	local uri = props.content.Uri
	local state, setState = React.useState(nil)
	local flag = uri ~= nil and state == uri

	local onLoaded = React.useCallback(function(assetFetchStatus)
		if assetFetchStatus == Enum.AssetFetchStatus.Success then
			setState(uri)
		end
	end, { uri })

	return React.createElement(Image, {
		Image = uri,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = props.zIndex,
		cornerRadius = if props.cornerRadius ~= nil then UDim.new(0, props.cornerRadius) else nil,
		tag = "size-full",
		backgroundStyle = {
			Color3 = tokens.Color.Surface.Surface_100.Color3,
			Transparency = if flag then 0 else 1,
		},
		onLoaded = onLoaded,
	})
end

return SceneOutfitPoster