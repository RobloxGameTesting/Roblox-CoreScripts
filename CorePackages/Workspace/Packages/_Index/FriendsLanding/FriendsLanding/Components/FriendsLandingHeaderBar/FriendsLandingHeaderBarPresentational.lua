local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local dependencies = require(FriendsLanding.dependencies)

local UIBlox = dependencies.UIBlox
local HeaderBar = UIBlox.App.Bar.HeaderBar

local useDesignTokens = require(parent.Style).useDesignTokens

local GetFFlagFixConnectTabSearchBarHeight = dependencies.GetFFlagFixConnectTabSearchBarHeight

local React = require(parent.React)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground
local function FriendsLandingHeaderBarPresentational(props)
	local designTokens = useDesignTokens()
	local size_2400 = designTokens.Size.Size_2400
	local hasThemeBackground = useThemeBackground() ~= nil

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, size_2400),
		LayoutOrder = -1,
		ZIndex = 2,
	}, {
		headerBar = React.createElement(HeaderBar, {
			title = props.title,
			barHeight = size_2400,
			renderLeft = props.renderLeft,
			renderCenter = props.renderCenter,
			renderRight = props.renderRight,
			isSecondary = props.isSecondary,
			shouldHideSecondaryLeftItem = props.shouldHideSecondaryLeftItem,
			paddingTop = if GetFFlagFixConnectTabSearchBarHeight() then UDim.new(0, 0) else nil,
			paddingBottom = if GetFFlagFixConnectTabSearchBarHeight() then UDim.new(0, 0) else nil,
			backgroundTransparency = if hasThemeBackground then 1 else nil,
		}),
	})
end

return FriendsLandingHeaderBarPresentational