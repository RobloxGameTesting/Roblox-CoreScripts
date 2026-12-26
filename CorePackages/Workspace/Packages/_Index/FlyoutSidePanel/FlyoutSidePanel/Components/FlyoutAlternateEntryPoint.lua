local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens
local UIBlox = require(parent.UIBlox)
local LoadableImage = UIBlox.App.Loading.LoadableImage
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb

local FFlagFlyoutAlternateEntryPointUseProfileFrameThumbnail = require(FlyoutSidePanel.Flags.FFlagFlyoutAlternateEntryPointUseProfileFrameThumbnail)

local function FlyoutAlternateEntryPoint()
	local tokens = useTokens()
	local result = useSelector(function(p)
		return p.Users[p.LocalUserId]
	end)
	local standardSizeAvatarHeadShotRbxthumb = React.useMemo(function()
		if result and result.id then
			return getStandardSizeAvatarHeadShotRbxthumb(
				result.id,
				FFlagFlyoutAlternateEntryPointUseProfileFrameThumbnail
			)
		end
		return nil
	end, { result })

	return React.createElement(Foundation.Icon, {
		tag = "position-center-center anchor-center-center content-emphasis align-y-center",
		name = BuilderIcons.Icon.ThreeHorizontalBarsWrappingRight,
		size = tokens.Size.Size_800,
	}, {
		UserAvatar = React.createElement(LoadableImage, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, tokens.Size.Size_50, 0.5, 0),
			Size = UDim2.new(0, tokens.Size.Size_400, 0, tokens.Size.Size_400),
			BackgroundColor3 = tokens.Color.Common.Shimmer.Color3,
			BackgroundTransparency = tokens.Color.Common.Shimmer.Transparency,
			Image = standardSizeAvatarHeadShotRbxthumb,
			useShimmerAnimationWhileLoading = true,
			cornerRadius = UDim.new(0.5, 0),
			shouldHandleReloads = true,
		}),
	})
end

return FlyoutAlternateEntryPoint